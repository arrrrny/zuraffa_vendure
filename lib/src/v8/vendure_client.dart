import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:zorphy_annotation/zorphy_annotation.dart';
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
  }) => VendureClient._(
    config,
    httpClient,
    channelInterceptor,
    sessionInterceptor,
    subscriptionPort,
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
    this._pipeline,
  );

  /// The channel this client talks to.
  final VendureConfig config;

  final http.Client _httpClient;
  final VendureChannelInterceptor _channelInterceptor;
  final VendureSessionInterceptor _sessionInterceptor;
  final GraphqlPort? _subscriptionPort;
  final ZfaPipeline<VendureRequest, VendureResponse> _pipeline;

  /// The context of the latest subscription, read by
  /// [subscriptionConnectionParams] when the WebSocket transport (re)connects.
  ZfaContext? _subscriptionContext;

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
    } catch (error, stackTrace) {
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
    final result = await _pipeline.run(request, context, handler: _send);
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
    final port = _subscriptionPort;
    if (port == null) {
      return Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>.value(
        Err<GraphqlResponseEnvelope<TData>, AppFailure>(
          AppFailure.unexpected(
            message:
                'Subscriptions need a WebSocket transport: construct '
                'VendureClient with a subscriptionPort (VendureModule does '
                'when wsEndpoint is configured).',
            code: 'subscriptions_unconfigured',
          ),
        ),
      );
    }
    final Map<String, Object?> mergedVariables;
    try {
      mergedVariables = _channelInterceptor.variablesFor(
        context,
        operation.document,
        operation.encode(variables),
      );
    } catch (error, stackTrace) {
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
    final active = _subscriptionContext;
    if (active != null &&
        _channelInterceptor.channelTokenFor(active) !=
            _channelInterceptor.channelTokenFor(context)) {
      // One shared WebSocket connection carries ONE connection_init payload,
      // and a reconnect re-subscribes every still-active operation with it:
      // serving two channels here would silently re-authenticate the older
      // subscription under the newer channel. Refuse instead of doing that.
      return Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>.value(
        Err<GraphqlResponseEnvelope<TData>, AppFailure>(
          AppFailure.unexpected(
            message:
                'This VendureClient already runs a subscription in another '
                'channel: one shared WebSocket connection cannot serve two '
                'channels. Use one client per channel.',
            code: 'subscription_channel_conflict',
          ),
        ),
      );
    }
    _subscriptionContext = context;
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
    final context = _subscriptionContext ?? ZfaContext.root();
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
      return Err<GraphqlResponseEnvelope<TData>, AppFailure>(
        _failureFor(response),
      );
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
    } catch (error) {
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
    final first = response.errors.first;
    final message = response.errors.map((error) => error.message).join('; ');
    return switch (first.code) {
      'UNAUTHENTICATED' => AppFailure.unauthenticated(
        message: message,
        code: first.code,
      ),
      'FORBIDDEN' => AppFailure.policyDenied(
        message: message,
        code: first.code,
      ),
      _ => AppFailure.unexpected(message: message, code: first.code),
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
    } catch (error) {
      return Err<VendureResponse, AppFailure>(
        AppFailure.network(message: '$error', requestUri: uri),
      );
    }
    return _read(response);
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
    final cancelled = context.cancellation.onCancel.then<http.Response>((_) {
      throw _VendureAbort(
        context.abortFailure ??
            AppFailure.cancelled(message: 'Vendure request cancelled'),
      );
    });
    return Future.any(<Future<http.Response>>[pending, cancelled]);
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
    final errors = <VendureGraphqlError>[
      for (final error in (envelope['errors'] as List?) ?? const <Object?>[])
        if (error is Map)
          VendureGraphqlError(
            error['message']?.toString() ?? 'unknown GraphQL error',
            path:
                (error['path'] as List?)?.cast<Object?>() ?? const <Object?>[],
            extensions: error['extensions'] is Map
                ? <String, Object?>{
                    for (final entry in (error['extensions'] as Map).entries)
                      entry.key.toString(): entry.value,
                  }
                : const <String, Object?>{},
          ),
    ];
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
}

/// An internal abort raised when the context's cancellation wins the race.
final class _VendureAbort implements Exception {
  const _VendureAbort(this.failure);

  final AppFailure failure;
}
