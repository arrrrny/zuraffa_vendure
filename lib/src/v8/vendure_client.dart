import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart'
    show
        GraphqlError,
        GraphqlOperation,
        GraphqlOperationKind,
        GraphqlPort,
        GraphqlResponseEnvelope;

import 'vendure_channel_interceptor.dart';
import 'vendure_config.dart';
import 'vendure_exchange.dart';
import 'vendure_session_interceptor.dart';

/// The instance-scoped Vendure GraphQL client.
///
/// It is the [GraphqlPort] of the `zuraffa_graphql` runtime, implemented over
/// the two interceptors: [VendureChannelInterceptor] stamps the channel/market
/// context of each call's [ZfaContext], [VendureSessionInterceptor] replays and
/// captures the rotating session token. There is no static state: two clients
/// (two channels, two markets, two profiles) never see each other's headers,
/// tokens or signal.
///
/// Every failure crosses the port as a typed [AppFailure] in an [Err] — a
/// transport exception never escapes raw.
final class VendureClient implements GraphqlPort {
  factory VendureClient({
    required VendureConfig config,
    required http.Client httpClient,
    required VendureChannelInterceptor channelInterceptor,
    required VendureSessionInterceptor sessionInterceptor,
    GraphqlPort? subscriptionPort,
    GraphqlPort Function(
      String connectionKey,
      Future<Map<String, Object?>> Function() connectionParamsProvider,
    )?
    subscriptionPortFactory,
  }) => VendureClient._(
    config,
    httpClient,
    channelInterceptor,
    sessionInterceptor,
    subscriptionPort,
    subscriptionPortFactory,
    ZfaPipeline<VendureRequest, VendureResponse>(
      middlewares: <ZfaMiddleware<VendureRequest, VendureResponse>>[
        channelInterceptor,
        sessionInterceptor,
      ],
    ),
  );

  VendureClient._(
    this.config,
    this._httpClient,
    this._channelInterceptor,
    this._sessionInterceptor,
    this._subscriptionPort,
    this._subscriptionPortFactory,
    this._pipeline,
  );

  /// The channel this client talks to.
  final VendureConfig config;

  final http.Client _httpClient;
  final VendureChannelInterceptor _channelInterceptor;
  final VendureSessionInterceptor _sessionInterceptor;
  final GraphqlPort? _subscriptionPort;
  final ZfaPipeline<VendureRequest, VendureResponse> _pipeline;

  /// The key and context of the single fixed-port subscription, if any. A
  /// fixed port serves ONE connection_init, so a second subscription with a
  /// different key (channel OR market) is refused instead of rebinding it.
  String? _singlePortKey;
  ZfaContext? _singlePortContext;

  /// The pooled per-key transports in factory mode: canonical connection key
  /// -> the live isolated transport and its live subscription count.
  final Map<String, _PooledSubscription> _pool =
      <String, _PooledSubscription>{};

  /// The factory that lazily opens one isolated transport per connection key
  /// (factory mode); null selects single-port mode ([_subscriptionPort]).
  final GraphqlPort Function(
    String connectionKey,
    Future<Map<String, Object?>> Function() connectionParamsProvider,
  )?
  _subscriptionPortFactory;

  /// The channel interceptor this client runs.
  VendureChannelInterceptor get channelInterceptor => _channelInterceptor;

  /// The session interceptor this client runs.
  VendureSessionInterceptor get sessionInterceptor => _sessionInterceptor;

  /// The reactive session state (a UI listens; a test reads `.value`).
  ZfaSignal<VendureSessionState> get session => _sessionInterceptor.state;

  /// The current session snapshot.
  VendureSessionState get sessionState => _sessionInterceptor.state.value;

  /// Loads the persisted session token.
  Future<Result<void, AppFailure>> restoreSession() =>
      _sessionInterceptor.restore();

  /// Forgets the persisted session token.
  Future<Result<void, AppFailure>> clearSession() =>
      _sessionInterceptor.clear();

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) async {
    final Map<String, Object?> encoded;
    try {
      encoded = operation.encode(variables);
    } on Exception catch (error, stackTrace) {
      return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
        AppFailure.from(error, stackTrace),
      );
    }
    final request = VendureRequest(
      kind: _kindOf(operation.kind),
      document: operation.document,
      operationName: operation.operationName,
      variables: encoded,
    );
    // Zuraffa core 8.0.0-dev.73 added a final `on Object` catch to
    // ZfaPipeline.run, so a raw transport Error would be converted into a
    // typed Err and never reach the caller. A transport bug is not a typed
    // failure — record the original and rethrow it past the pipeline boundary.
    Object? transportError;
    StackTrace? transportStack;
    final result = await _pipeline.run(
      request,
      context,
      handler: (req, ctx) async {
        try {
          return await _send(req, ctx);
        } on Error catch (error, stackTrace) {
          transportError = error;
          transportStack = stackTrace;
          rethrow;
        }
      },
    );
    if (transportError != null) {
      Error.throwWithStackTrace(transportError!, transportStack!);
    }
    return result.flatMap((response) => _decode(operation, response));
  }

  /// Runs [operation] as a subscription through the WebSocket transport.
  ///
  /// The channel's market variables (`languageCode` / `currencyCode`) are
  /// applied exactly as they are for a query: the operation is re-wrapped with
  /// an encoder that merges them into its variables. The connection's
  /// `connection_init` payload is resolved by
  /// [subscriptionConnectionParams] on every (re)connect, so the current
  /// session token and this call's channel/market headers reach an
  /// authenticated subscription instead of it running as a guest.
  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) {
    final Map<String, Object?> mergedVariables;
    try {
      mergedVariables = _channelInterceptor.variablesFor(
        context,
        operation.document,
        operation.encode(variables),
      );
    } on Exception catch (error, stackTrace) {
      return Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>.value(
        Err<GraphqlResponseEnvelope<TData>, AppFailure>(
          AppFailure.from(error, stackTrace),
        ),
      );
    }
    final enriched = GraphqlOperation<Map<String, Object?>, TData>(
      document: operation.document,
      operationName: operation.operationName,
      kind: operation.kind,
      retryable: operation.retryable,
      decodeData: operation.decodeData,
    );

    final factory = _subscriptionPortFactory;
    if (factory != null) {
      // Factory mode: one isolated transport per canonical
      // (channelToken, market) key, each with its own immutable context and a
      // provider that re-reads the live bearer token on every (re)connect, so
      // two markets never overwrite each other's connection_init.
      final key = _connectionKey(context);
      var entry = _pool[key];
      if (entry == null) {
        Future<Map<String, Object?>> provider() async {
          final headers = await _channelInterceptor.headersFor(context);
          final token = _sessionInterceptor.authToken;
          return <String, Object?>{
            ...headers,
            if (token != null) 'Authorization': 'Bearer $token',
          };
        }

        entry = _PooledSubscription(
          port: factory(key, provider),
          context: context,
        );
        _pool[key] = entry;
      }
      final source = entry.port.subscribe(
        enriched,
        variables: mergedVariables,
        context: context,
      );
      return _decrementing(source, entry);
    }

    // Single fixed port (backwards compat): one shared socket, one
    // connection_init. Refuse ANY key mismatch — channel OR market — instead
    // of silently rebinding the shared context.
    final port = _subscriptionPort;
    if (port == null) {
      return Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>.value(
        Err<GraphqlResponseEnvelope<TData>, AppFailure>(
          AppFailure.unexpected(
            message:
                'Subscriptions need a WebSocket transport: construct '
                'VendureClient with a subscriptionPort or a '
                'subscriptionPortFactory (VendureModule supplies the factory '
                'when wsEndpoint is configured).',
            code: 'subscriptions_unconfigured',
          ),
        ),
      );
    }
    final key = _connectionKey(context);
    final activeKey = _singlePortKey;
    if (activeKey != null && activeKey != key) {
      // One shared WebSocket connection carries ONE connection_init payload,
      // and a reconnect re-subscribes every still-active operation with it:
      // serving two channels or two markets here would silently re-authenticate
      // the older subscription under the newer one. Refuse instead of doing that.
      return Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>.value(
        Err<GraphqlResponseEnvelope<TData>, AppFailure>(
          AppFailure.unexpected(
            message:
                'This VendureClient already runs a subscription on a different '
                'channel or market (key $activeKey) on its shared WebSocket '
                'connection: one connection cannot serve two keys. Refusing '
                'instead of rebinding the shared subscription context.',
            code: 'subscription_channel_conflict',
          ),
        ),
      );
    }
    _singlePortKey = key;
    _singlePortContext = context;
    return port.subscribe(
      enriched,
      variables: mergedVariables,
      context: context,
    );
  }

  /// The `connection_init` payload the subscription transport resolves on
  /// every (re)connect.
  ///
  /// It is the latest subscription's channel/market headers
  /// ([VendureChannelInterceptor.headersFor]) plus the current bearer session
  /// token, so a reconnect after a rotation authenticates with the new token
  /// instead of replaying the one captured at construction. The WebSocket
  /// connection is shared, and an already-acked socket keeps the payload it
  /// opened with: this is re-resolved only on a (re)connect, so the latest
  /// subscription's market wins for the connection as a whole from then on.
  /// [subscribe] refuses a subscription in a different Vendure channel while
  /// one is already registered, because a shared connection cannot serve two.
  Future<Map<String, Object?>> subscriptionConnectionParams() async {
    // Factory mode: the most recent pooled subscription's context (each pooled
    // transport has its own; this reports the latest). Single-port mode: the
    // single active context. Falls back to root when nothing subscribed.
    final context = _pool.isEmpty
        ? (_singlePortContext ?? ZfaContext.root())
        : _pool.values.last.context;
    final headers = await _channelInterceptor.headersFor(context);
    final token = _sessionInterceptor.authToken;
    return <String, Object?>{
      ...headers,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static VendureOperationKind _kindOf(GraphqlOperationKind kind) =>
      switch (kind) {
        GraphqlOperationKind.query => VendureOperationKind.query,
        GraphqlOperationKind.mutation => VendureOperationKind.mutation,
        GraphqlOperationKind.subscription => VendureOperationKind.subscription,
      };

  Result<GraphqlResponseEnvelope<TData>, AppFailure> _decode<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation,
    VendureResponse response,
  ) {
    if (response.data.isEmpty && response.errors.isNotEmpty) {
      // Covered here rather than in the decodeData try below so a _failureFor
      // Error maps to the classified-envelope failure without swallowing a
      // throwing decodeData, which must still propagate (#112 guardrail).
      try {
        return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
          _failureFor(response),
        );
      } on Object catch (error, stackTrace) {
        return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
          AppFailure.from(
            StateError('Vendure envelope could not be classified: $error'),
            stackTrace,
          ),
        );
      }
    }
    try {
      final decoded = operation.decodeData(response.data);
      switch (decoded) {
        case BoundaryOk<TData>(:final value):
          return Ok<GraphqlResponseEnvelope<TData>, AppFailure>(
            GraphqlResponseEnvelope<TData>(
              data: value,
              errors: response.errors.map(_graphqlError).toList(),
              headers: response.headers,
              statusCode: response.statusCode,
            ),
          );
        case BoundaryErr<TData>(:final violations, :final targetType):
          return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
            AppFailure.boundaryViolation(
              message:
                  'Vendure response did not decode to $targetType '
                  '(${violations.length} field violations)',
              violations: violations,
            ),
          );
      }
    } on Exception catch (error) {
      return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
        AppFailure.boundaryViolation(
          message: 'Vendure response did not match the requested shape: $error',
          violations: <FieldViolation>[
            FieldViolation(
              path: '/',
              expected: 'a decodable GraphQL payload',
              actual: error.runtimeType.toString(),
            ),
          ],
        ),
      );
    }
  }

  static GraphqlError _graphqlError(VendureGraphqlError error) => GraphqlError(
    message: error.message,
    path: error.path,
    extensions: error.extensions,
  );

  /// Maps a GraphQL error envelope onto the v8 failure vocabulary.
  AppFailure _failureFor(VendureResponse response) {
    final message = response.errors.map((error) => error.message).join('; ');
    // The first error that carries a code decides the classification: a first
    // error without one must not hide a later UNAUTHENTICATED/FORBIDDEN (#132).
    String? code;
    for (final error in response.errors) {
      final candidate = error.code;
      if (candidate != null) {
        code = candidate;
        break;
      }
    }
    return switch (code) {
      'UNAUTHENTICATED' => AppFailure.unauthenticated(
        message: message,
        code: code,
      ),
      'FORBIDDEN' => AppFailure.policyDenied(message: message, code: code),
      _ => AppFailure.unexpected(message: message, code: code),
    };
  }

  /// The pipeline's terminal step: send one request over HTTP.
  Future<Result<VendureResponse, AppFailure>> _send(
    VendureRequest request,
    ZfaContext context,
  ) async {
    final abort = context.abortFailure;
    if (abort != null) {
      return Err<VendureResponse, AppFailure>(abort);
    }
    final uri = config.endpointFor(context);
    final body = jsonEncode(<String, Object?>{
      'query': request.document,
      if (request.operationName != null) 'operationName': request.operationName,
      'variables': request.variables,
    });
    final http.Response response;
    try {
      final pending = _httpClient
          .post(
            uri,
            headers: <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              ...request.headers,
            },
            body: body,
          )
          .timeout(config.timeout);
      response = await _raceWithCancellation(pending, context);
    } on TimeoutException {
      return Err<VendureResponse, AppFailure>(
        AppFailure.timeout(
          message: 'Vendure did not answer within ${config.timeout.inSeconds}s',
        ),
      );
    } on _VendureAbort catch (aborted) {
      return Err<VendureResponse, AppFailure>(aborted.failure);
    } on http.ClientException catch (error) {
      return Err<VendureResponse, AppFailure>(
        AppFailure.network(message: error.message, requestUri: uri),
      );
    } on Exception catch (error) {
      return Err<VendureResponse, AppFailure>(
        AppFailure.network(message: '$error', requestUri: uri),
      );
    }
    try {
      return _read(response);
    } on Object catch (error, stackTrace) {
      return Err<VendureResponse, AppFailure>(
        AppFailure.from(
          StateError('Vendure response could not be read: $error'),
          stackTrace,
        ),
      );
    }
  }

  /// Races the in-flight request against [context]'s cancellation.
  Future<http.Response> _raceWithCancellation(
    Future<http.Response> pending,
    ZfaContext context,
  ) {
    if (context.cancellation.isCancelled) {
      return Future<http.Response>.error(
        _VendureAbort(
          context.abortFailure ??
              AppFailure.cancelled(message: 'Vendure request cancelled'),
        ),
      );
    }
    // Register a removable listener instead of attaching a .then to the shared
    // onCancel future: a completed request must not leave a closure behind on
    // the token (issue #134). The listener is detached on both the success and
    // the failure path, so a late cancel cannot complete the completer twice
    // (isCompleted guard) and the token stays clean.
    final completer = Completer<http.Response>();
    final detach = context.cancellation.addCancelListener(() {
      if (!completer.isCompleted) {
        completer.completeError(
          _VendureAbort(
            context.abortFailure ??
                AppFailure.cancelled(message: 'Vendure request cancelled'),
          ),
        );
      }
    });
    return Future.any(<Future<http.Response>>[pending, completer.future])
        .whenComplete(detach);
  }

  /// Reads one HTTP answer into the typed response or a typed failure.
  Result<VendureResponse, AppFailure> _read(http.Response response) {
    final status = response.statusCode;
    final headers = <String, String>{
      for (final entry in response.headers.entries)
        entry.key.toLowerCase(): entry.value,
    };
    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      final nonJson =
          'Vendure answered a non-JSON body'
          ' (HTTP $status): ${_excerpt(response.body)}';
      final byStatus = _statusFailure(status, nonJson, response);
      if (byStatus != null) {
        return Err<VendureResponse, AppFailure>(byStatus);
      }
      return Err<VendureResponse, AppFailure>(
        AppFailure.boundaryViolation(
          message: 'Vendure answered a non-JSON body (HTTP $status)',
          violations: <FieldViolation>[
            FieldViolation(
              path: '/',
              expected: 'a GraphQL JSON envelope',
              actual: _excerpt(response.body),
            ),
          ],
          code: '$status',
        ),
      );
    }
    if (decoded is! Map) {
      final nonObject =
          'Vendure answered a non-object JSON body'
          ' (HTTP $status)';
      final byStatus = _statusFailure(status, nonObject, response);
      if (byStatus != null) {
        return Err<VendureResponse, AppFailure>(byStatus);
      }
      return Err<VendureResponse, AppFailure>(
        AppFailure.boundaryViolation(
          message: 'Vendure answered a non-object JSON body (HTTP $status)',
          violations: <FieldViolation>[
            FieldViolation(
              path: '/',
              expected: 'a GraphQL JSON envelope object',
              actual: decoded.runtimeType.toString(),
            ),
          ],
          code: '$status',
        ),
      );
    }
    final envelope = <String, Object?>{
      for (final entry in decoded.entries) entry.key.toString(): entry.value,
    };
    final rawErrors = envelope['errors'];
    if (rawErrors != null && rawErrors is! List) {
      return Err<VendureResponse, AppFailure>(
        AppFailure.boundaryViolation(
          message: 'Vendure answered a non-list errors envelope (HTTP $status)',
          violations: <FieldViolation>[
            FieldViolation(
              path: '/errors',
              expected: 'a JSON array',
              actual: rawErrors.runtimeType.toString(),
            ),
          ],
          code: '$status',
        ),
      );
    }
    final rawErrorList = rawErrors as List? ?? const <Object?>[];
    final errors = <VendureGraphqlError>[];
    for (var index = 0; index < rawErrorList.length; index++) {
      final error = rawErrorList[index];
      if (error is! Map) {
        return Err<VendureResponse, AppFailure>(
          AppFailure.boundaryViolation(
            message:
                'Vendure answered a non-object errors[$index] entry '
                '(HTTP $status)',
            violations: <FieldViolation>[
              FieldViolation(
                path: '/errors[$index]',
                expected: 'a JSON object',
                actual: error.runtimeType.toString(),
              ),
            ],
            code: '$status',
          ),
        );
      }
      errors.add(
        VendureGraphqlError(
          error['message']?.toString() ?? 'unknown GraphQL error',
          path: error['path'] is List
              ? (error['path'] as List).cast<Object?>()
              : const <Object?>[],
          extensions: error['extensions'] is Map
              ? <String, Object?>{
                  for (final entry in (error['extensions'] as Map).entries)
                    entry.key.toString(): entry.value,
                }
              : const <String, Object?>{},
        ),
      );
    }
    final rawData = envelope['data'];
    final data = rawData is Map
        ? <String, Object?>{
            for (final entry in rawData.entries)
              entry.key.toString(): entry.value,
          }
        : const <String, Object?>{};
    final message = errors.isEmpty
        ? 'Vendure answered HTTP $status'
        : errors.map((error) => error.message).join('; ');
    final byStatus = _statusFailure(status, message, response);
    if (byStatus != null) {
      return Err<VendureResponse, AppFailure>(byStatus);
    }
    return Ok<VendureResponse, AppFailure>(
      VendureResponse(
        data: data,
        errors: errors,
        headers: headers,
        statusCode: status,
      ),
    );
  }

  /// The typed failure an HTTP [status] alone decides, or `null` when the
  /// status is not one of the transport/auth statuses.
  ///
  /// It runs before and after JSON decoding on purpose: a 401/403/429/5xx
  /// answer is classified by its status even when its body is empty, HTML or
  /// otherwise undecodable, so retry and re-auth decisions never depend on
  /// the body being a GraphQL envelope.
  static AppFailure? _statusFailure(
    int status,
    String message,
    http.Response response,
  ) {
    if (status == 401) {
      return AppFailure.unauthenticated(message: message, code: '401');
    }
    if (status == 403) {
      return AppFailure.policyDenied(message: message, code: '403');
    }
    if (status == 429) {
      return AppFailure.rateLimit(message: message);
    }
    if (status >= 500) {
      return AppFailure.network(
        message: message,
        statusCode: status,
        requestUri: response.request?.url,
      );
    }
    return null;
  }

  static String _excerpt(String body) =>
      body.length <= 200 ? body : '${body.substring(0, 200)}…';

  /// The canonical connection key for [context]:
  /// `(channelToken ?? '', market.languageTag, market.countryCode,
  /// market.currencyCode)` with empty segments for a null market. Two
  /// subscriptions share one pooled transport iff their keys are equal.
  String _connectionKey(ZfaContext context) {
    final channelToken = _channelInterceptor.channelTokenFor(context) ?? '';
    final market = context.market;
    return <String>[
      channelToken,
      market?.languageTag ?? '',
      market?.countryCode ?? '',
      market?.currencyCode ?? '',
    ].join('\u0001');
  }

  /// Wraps [source] so the pooled entry's active count increments exactly once
  /// when the downstream starts listening and decrements exactly once when the
  /// subscription completes, errors, or the downstream cancels it. A stream
  /// that is never listened holds no count.
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  _decrementing<TData>(
    Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>> source,
    _PooledSubscription entry,
  ) {
    var listened = false;
    var counted = false;
    void listenOnce() {
      if (listened) return;
      listened = true;
      entry.activeCount++;
    }

    void decrement() {
      if (counted) return;
      counted = true;
      if (entry.activeCount > 0) entry.activeCount--;
    }

    late final StreamController<
      Result<GraphqlResponseEnvelope<TData>, AppFailure>
    >
    controller;
    StreamSubscription<Result<GraphqlResponseEnvelope<TData>, AppFailure>>? sub;
    controller =
        StreamController<Result<GraphqlResponseEnvelope<TData>, AppFailure>>(
          onListen: () {
            listenOnce();
            sub = source.listen(
              controller.add,
              onError: (Object error, StackTrace stackTrace) {
                decrement();
                if (!controller.isClosed) {
                  controller.addError(error, stackTrace);
                }
                if (!controller.isClosed) {
                  controller.close();
                }
              },
              onDone: () {
                decrement();
                if (!controller.isClosed) {
                  controller.close();
                }
              },
            );
          },
          onPause: () => sub?.pause(),
          onResume: () => sub?.resume(),
          onCancel: () async {
            await sub?.cancel();
            decrement();
          },
        );
    return controller.stream;
  }

  /// Closes every pooled per-key transport, awaiting each close in isolation so
  /// one failing socket cannot leak the rest. An injected fixed
  /// [subscriptionPort] is caller-owned and left open.
  Future<void> dispose() async {
    final entries = _pool.values.toList();
    _pool.clear();
    _singlePortKey = null;
    _singlePortContext = null;
    Object? firstError;
    for (final entry in entries) {
      try {
        final port = entry.port;
        if (port is PooledSubscriptionPort) await port.close();
      } catch (error) {
        // Teardown is not a decision: keep closing the remaining ports so one
        // failing socket cannot leak the rest, then surface the first Error at
        // the end so close-bugs still propagate (issue #90).
        firstError ??= error;
      }
    }
    if (firstError != null) throw firstError;
  }

  /// The number of live pooled subscriptions (factory mode, counted once a
  /// consumer listens), or 1 while a single-port context is recorded, else 0.
  /// Diagnostic for teardown tests.
  int get activeSubscriptionCount {
    var count = _pool.values.fold<int>(0, (sum, e) => sum + e.activeCount);
    if (_singlePortContext != null) count++;
    return count;
  }
}

/// An internal abort raised when the context's cancellation wins the race.
final class _VendureAbort implements Exception {
  const _VendureAbort(this.failure);

  final AppFailure failure;
}

/// One pooled per-key subscription: the isolated transport, the immutable
/// context it was opened for, and its live subscription count.
class _PooledSubscription {
  _PooledSubscription({required this.port, required this.context});

  final GraphqlPort port;
  final ZfaContext context;
  int activeCount = 0;
}

/// A subscription port the client can close when its pooled connection is
/// torn down. `VendureModule`'s factory returns one per connection key; the
/// client closes it on [VendureClient.dispose].
final class PooledSubscriptionPort implements GraphqlPort {
  PooledSubscriptionPort(this._port, this.close);

  final GraphqlPort _port;

  /// Closes the underlying transport; the pooled entry owns the call.
  final Future<void> Function() close;

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) => _port.execute(operation, variables: variables, context: context);

  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) => _port.subscribe(operation, variables: variables, context: context);
}
