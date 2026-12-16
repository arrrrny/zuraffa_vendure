import 'dart:async';

import 'package:zuraffa_core/durable.dart'
    show ZfaFlightRecorder, ZfaIdempotencyStore, ZfaReplayPolicy;
import 'package:zuraffa_core/runtime.dart';

import '../seller_key.dart';
import '../vendure_context.dart';
import '../vendure_failure.dart';
import '../vendure_intent.dart';
import '../vendure_transport.dart';
import '../vendure_v8_datasource.dart';
import '../vendure_wire.dart' show maxSupportedScraperConfigSchemaVersion;
import 'vendure_auth_session.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';

/// The untyped GraphQL payload a commerce operation decodes from.
typedef VendureCommercePayload = Map<String, Object?>;

/// The commerce layer's one network path.
///
/// Every commerce use case runs its [VendureCommerceIntent] through
/// [dispatch], which composes:
///
///  * a [CircuitBreakerMiddleware] (fail fast instead of hammering a degraded
///    endpoint),
///  * any caller-supplied middlewares (rate limit, bulkhead, telemetry),
///  * idempotency for a mutation that carries an idempotency key, and
///  * the [VendureV8DataSource] dispatch itself (typed intents/results,
///    retry on retryable transport failures, cancellation and deadline races).
///
/// A [ZfaFlightRecorder], when given, captures the redacted intent and every
/// failure at this seam, so an incident bundle replays exactly what the
/// commerce layer sent.
final class VendureCommerceGateway {
  factory VendureCommerceGateway({
    required VendureTransport transport,
    required SellerKey sellerKey,
    required String currency,
    int schemaVersion = maxSupportedScraperConfigSchemaVersion,
    VendureRetryPolicy retry = const VendureRetryPolicy(),
    VendureClock clock = const VendureClock.system(),
    ZfaClock kernelClock = const ZfaSystemClock(),
    List<ZfaMiddleware<VendureCommerceIntent, VendureCommercePayload>>
        middlewares =
        const [],
    CircuitBreakerMiddleware<VendureCommerceIntent, VendureCommercePayload>?
    circuitBreaker,
    ZfaFlightRecorder? flightRecorder,
    ZfaIdempotencyStore? idempotency,
    VendureAuthSession? session,
  }) {
    final breaker =
        circuitBreaker ??
        CircuitBreakerMiddleware<VendureCommerceIntent, VendureCommercePayload>(
          clock: kernelClock,
        );
    return VendureCommerceGateway._(
      VendureV8DataSource(transport: transport, retry: retry, clock: clock),
      ZfaPipeline<VendureCommerceIntent, VendureCommercePayload>(
        middlewares:
            <ZfaMiddleware<VendureCommerceIntent, VendureCommercePayload>>[
              breaker,
              ...middlewares,
            ],
      ),
      sellerKey: sellerKey,
      currency: currency,
      schemaVersion: schemaVersion,
      circuitBreaker: breaker,
      flightRecorder: flightRecorder,
      idempotency: idempotency,
      session: session,
    );
  }

  VendureCommerceGateway._(
    this._dataSource,
    this._pipeline, {
    required this.sellerKey,
    required this.currency,
    required this.schemaVersion,
    required this.circuitBreaker,
    required this.flightRecorder,
    required this.idempotency,
    required this.session,
  });

  /// The seller and channel every answer is scoped to.
  final SellerKey sellerKey;

  /// The ISO 4217 currency every price in an answer is denominated in.
  final String currency;

  /// The schema version the documents are written against.
  final int schemaVersion;

  /// The circuit breaker guarding the endpoint.
  final CircuitBreakerMiddleware<VendureCommerceIntent, VendureCommercePayload>
  circuitBreaker;

  /// Captures the redacted intent/failure timeline, when the app wires one.
  final ZfaFlightRecorder? flightRecorder;

  /// Deduplicates keyed mutations, when the app wires one.
  final ZfaIdempotencyStore? idempotency;

  /// The rotating credential every request carries, when the app wires one.
  final VendureAuthSession? session;

  final VendureV8DataSource _dataSource;
  final ZfaPipeline<VendureCommerceIntent, VendureCommercePayload> _pipeline;

  /// Dispatches [intent] under [context] and decodes the payload with [decode].
  ///
  /// The answer is the kernel's [Result]: a cancellation, deadline, transport
  /// error or boundary violation arrives as a typed [AppFailure], never a raw
  /// exception.
  Future<Result<T, AppFailure>> dispatch<T>(
    VendureCommerceIntent intent,
    ZfaContext context, {
    required T Function(VendureCommercePayload payload) decode,
  }) async {
    final payload = await _run(intent, context);
    return switch (payload) {
      Ok<VendureCommercePayload, AppFailure>(:final value) => _decode(
        value,
        decode,
      ),
      Err<VendureCommercePayload, AppFailure>(:final failure) =>
        Err<T, AppFailure>(failure),
    };
  }

  Result<T, AppFailure> _decode<T>(
    VendureCommercePayload payload,
    T Function(VendureCommercePayload payload) decode,
  ) {
    try {
      return Ok<T, AppFailure>(decode(payload));
    } on AppFailure catch (failure) {
      return Err<T, AppFailure>(failure);
    } on Object catch (error) {
      return Err<T, AppFailure>(
        AppFailure.unexpected(
          message: 'Commerce payload could not be decoded: $error',
          code: 'vendure.decode',
        ),
      );
    }
  }

  Future<Result<VendureCommercePayload, AppFailure>> _run(
    VendureCommerceIntent intent,
    ZfaContext context,
  ) {
    final requestId = intent.idempotencyKey;
    final store = idempotency;
    if (requestId == null || store == null) {
      return _pipeline.run(intent, context, handler: _send);
    }
    return store.executeOnce<VendureCommercePayload>(
      requestId: requestId,
      context: context,
      encode: (value) => value,
      decode: (wire) => wire,
      replayPolicy: ZfaReplayPolicy.safe,
      action: (actionContext) =>
          _pipeline.run(intent, actionContext, handler: _send),
    );
  }

  Future<Result<VendureCommercePayload, AppFailure>> _send(
    VendureCommerceIntent intent,
    ZfaContext context,
  ) async {
    final recorder = flightRecorder;
    recorder?.recordIntent(
      intent,
      traceId: context.traceId,
      spanId: context.spanId,
      name: 'VendureCommerceIntent.${intent.operation.name}',
    );

    final outcome = await _dataSource.execute<VendureCommercePayload>(
      intent: _wireIntent(intent),
      context: _bridge(context),
      sellerKey: sellerKey,
      currency: currency,
      schemaVersion: schemaVersion,
      decode: (wire) => wire,
    );

    final result = outcome.resultOrNull;
    if (result != null) {
      return Ok<VendureCommercePayload, AppFailure>(result.value);
    }
    final failure = _toAppFailure(outcome.failureOrNull!);
    recorder?.recordFailure(
      failure,
      traceId: context.traceId,
      spanId: context.spanId,
      name: 'VendureCommerceFailure.${intent.operation.name}',
    );
    return Err<VendureCommercePayload, AppFailure>(failure);
  }

  VendureIntent _wireIntent(VendureCommerceIntent intent) {
    final operation = intent.operation.name;
    final expected = intent.effectiveRootField.isEmpty
        ? null
        : intent.effectiveRootField;
    final token = session?.token;
    final headers = <String, String>{
      if (token != null) 'authorization': 'Bearer $token',
    };
    return switch (intent.effectiveKind) {
      VendureCommerceKind.query => VendureQueryIntent(
        operation: operation,
        document: intent.document,
        variables: intent.variables,
        headers: headers,
        expectedDataType: expected,
      ),
      VendureCommerceKind.list => VendureListIntent(
        operation: operation,
        document: intent.document,
        variables: intent.variables,
        headers: headers,
        expectedDataType: expected,
      ),
      VendureCommerceKind.mutation => VendureMutationIntent(
        operation: operation,
        document: intent.document,
        variables: intent.variables,
        headers: headers,
        expectedDataType: expected,
      ),
      VendureCommerceKind.subscription => VendureSubscriptionIntent(
        operation: operation,
        document: intent.document,
        variables: intent.variables,
        headers: headers,
        expectedDataType: expected,
      ),
    };
  }

  /// Bridges the kernel context into the v8 dispatch context.
  ///
  /// Cancellation is forwarded both ways: an already-cancelled kernel context
  /// starts cancelled, and a later cancel is relayed through [onCancel] so the
  /// in-flight request races it exactly as a native [VendureCancellationToken]
  /// would.
  VendureExecutionContext _bridge(ZfaContext context) {
    final token = VendureCancellationToken();
    final cancellation = context.cancellation;
    if (cancellation.isCancelled) {
      token.cancel(cancellation.reason?.toString());
    } else {
      unawaited(
        cancellation.onCancel.then(
          (_) => token.cancel(cancellation.reason?.toString()),
        ),
      );
    }
    final deadline = context.deadline;
    return VendureExecutionContext.root(
      cancellation: token,
      deadline: deadline == null ? null : VendureDeadline(deadline),
      baggage: <String, String>{
        for (final entry in context.metadata.entries)
          entry.key: '${entry.value}',
        'traceId': context.traceId,
      },
    );
  }

  /// Maps the v8 failure family onto the kernel's closed failure union.
  AppFailure _toAppFailure(VendureFailure failure) => switch (failure) {
    VendureCancelledFailure(:final message) => AppFailure.cancelled(
      message: message,
      code: 'vendure.cancelled',
    ),
    VendureDeadlineFailure(:final message) => AppFailure.timeout(
      message: message,
      code: 'vendure.deadline',
    ),
    VendureMalformedGraphQLFailure(:final message) => AppFailure.unexpected(
      message: message,
      code: 'vendure.malformed',
    ),
    VendureUnknownTypenameFailure(:final message) => AppFailure.unexpected(
      message: message,
      code: 'vendure.unknown_typename',
    ),
    VendureBoundaryFailure(:final message) => AppFailure.unexpected(
      message: message,
      code: 'vendure.boundary',
    ),
    VendureTransportFailure(
      :final message,
      :final statusCode,
      :final isRetryable,
    ) =>
      _transportFailure(message, statusCode, isRetryable),
  };

  AppFailure _transportFailure(
    String message,
    int? statusCode,
    bool isRetryable,
  ) {
    switch (statusCode) {
      case 401:
        return AppFailure.unauthenticated(
          message: message,
          code: 'vendure.unauthorized',
          provider: 'vendure',
          renewalHint: 'Authenticate again to renew the session.',
        );
      case 403:
        return AppFailure.policyDenied(
          message: message,
          code: 'vendure.forbidden',
        );
      case 404:
        return AppFailure.notFound(message: message, code: 'vendure.not_found');
      case 429:
        return AppFailure.rateLimit(
          message: message,
          code: 'vendure.rate_limited',
        );
    }
    if (statusCode != null && statusCode >= 500) {
      return AppFailure.network(
        message: message,
        code: 'vendure.server_error',
        statusCode: statusCode,
      );
    }
    if (isRetryable) {
      return AppFailure.network(
        message: message,
        code: 'vendure.transport',
        statusCode: statusCode,
      );
    }
    return AppFailure.unexpected(message: message, code: 'vendure.transport');
  }
}
