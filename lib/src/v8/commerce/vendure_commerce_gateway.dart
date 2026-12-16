import 'dart:async';

import 'package:zuraffa_core/durable.dart'
    show ZfaFlightRecorder, ZfaIdempotencyStore, ZfaReplayPolicy;
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart' show GraphqlPort;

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
///  * idempotency for a replay-safe intent that carries an idempotency key,
///  * the [GraphqlPort] call itself (the v8 runtime's typed
///    `Result<T, AppFailure>` contract: cancellation, deadline and transport
///    failures all cross the port as failures, never raw exceptions).
///
/// A [ZfaFlightRecorder], when given, captures the redacted intent and every
/// failure at this seam, so an incident bundle replays exactly what the
/// commerce layer sent.
final class VendureCommerceGateway {
  factory VendureCommerceGateway({
    required GraphqlPort port,
    ZfaClock kernelClock = const ZfaSystemClock(),
    List<ZfaMiddleware<VendureCommerceIntent, VendureCommercePayload>>
        middlewares =
        const [],
    CircuitBreakerMiddleware<VendureCommerceIntent, VendureCommercePayload>?
    circuitBreaker,
    ZfaFlightRecorder? flightRecorder,
    ZfaIdempotencyStore? idempotency,
  }) {
    final breaker =
        circuitBreaker ??
        CircuitBreakerMiddleware<VendureCommerceIntent, VendureCommercePayload>(
          clock: kernelClock,
        );
    return VendureCommerceGateway._(
      port,
      ZfaPipeline<VendureCommerceIntent, VendureCommercePayload>(
        middlewares:
            <ZfaMiddleware<VendureCommerceIntent, VendureCommercePayload>>[
              breaker,
              ...middlewares,
            ],
      ),
      circuitBreaker: breaker,
      flightRecorder: flightRecorder,
      idempotency: idempotency,
    );
  }

  VendureCommerceGateway._(
    this._port,
    this._pipeline, {
    required this.circuitBreaker,
    required this.flightRecorder,
    required this.idempotency,
  });

  /// The circuit breaker guarding the endpoint.
  final CircuitBreakerMiddleware<VendureCommerceIntent, VendureCommercePayload>
  circuitBreaker;

  /// Captures the redacted intent/failure timeline, when the app wires one.
  final ZfaFlightRecorder? flightRecorder;

  /// Deduplicates keyed mutations, when the app wires one.
  final ZfaIdempotencyStore? idempotency;

  final GraphqlPort _port;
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
    } on Object catch (error, stackTrace) {
      // AppFailure.from logs the throw site with the original stack; the
      // message keeps the decode context.
      return Err<T, AppFailure>(
        AppFailure.from(
          StateError('Commerce payload could not be decoded: $error'),
          stackTrace,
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
    if (requestId == null || store == null || !intent.replaySafe) {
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
    final name = intent.effectiveOperationName;
    recorder?.recordIntent(
      intent,
      traceId: context.traceId,
      spanId: context.spanId,
      name: 'VendureCommerceIntent.$name',
    );

    final Result<VendureCommercePayload, AppFailure> result;
    switch (intent.effectiveKind) {
      case VendureCommerceKind.mutation:
        result = await _port.mutate<VendureCommercePayload>(
          intent.document,
          variables: intent.variables,
          context: context,
          parse: (data) => data,
        );
      case VendureCommerceKind.subscription:
        result = await _firstEvent(intent, context);
      case VendureCommerceKind.query:
      case VendureCommerceKind.list:
        result = await _port.query<VendureCommercePayload>(
          intent.document,
          variables: intent.variables,
          context: context,
          parse: (data) => data,
        );
    }

    final failure = result.errorOrNull;
    if (failure != null) {
      recorder?.recordFailure(
        failure,
        traceId: context.traceId,
        spanId: context.spanId,
        name: 'VendureCommerceFailure.$name',
      );
    }
    return result;
  }

  /// The first event of a subscription, or a typed failure when it ends empty.
  Future<Result<VendureCommercePayload, AppFailure>> _firstEvent(
    VendureCommerceIntent intent,
    ZfaContext context,
  ) async {
    final events = await _port
        .subscribe<VendureCommercePayload>(
          intent.document,
          variables: intent.variables,
          context: context,
          parse: (data) => data,
        )
        .take(1)
        .toList();
    if (events.isEmpty) {
      return Err<VendureCommercePayload, AppFailure>(
        AppFailure.unexpected(
          message: 'The subscription ended without an event',
          code: 'vendure.subscription_empty',
        ),
      );
    }
    return events.first;
  }
}
