import 'dart:async';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart'
    show ZfaFlightRecorder, ZfaIdempotencyStore, ZfaReplayPolicy;
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart' as gql;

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
///  * the [gql.GraphqlPort] call itself (the v8 runtime's typed
///    `Result<T, AppFailure>` contract: cancellation, deadline and transport
///    failures all cross the port as failures, never raw exceptions).
///
/// A [ZfaFlightRecorder], when given, captures the redacted intent and every
/// failure at this seam, so an incident bundle replays exactly what the
/// commerce layer sent.
final class VendureCommerceGateway {
  factory VendureCommerceGateway({
    required gql.GraphqlPort port,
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

  final gql.GraphqlPort _port;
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
    if (requestId == null || store == null || !intent.isReplaySafe) {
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
    final operation = _operationFor(intent);
    switch (intent.effectiveKind) {
      case VendureCommerceKind.mutation:
      case VendureCommerceKind.query:
      case VendureCommerceKind.list:
        result = await _execute(operation, intent.variables, context);
      case VendureCommerceKind.subscription:
        result = await _firstEvent(operation, intent.variables, context);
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

  /// The runtime operation for [intent]: its document, kind and operation name,
  /// with an identity decode (the commerce layer decodes the envelope itself).
  gql.GraphqlOperation<Map<String, Object?>, VendureCommercePayload>
  _operationFor(VendureCommerceIntent intent) =>
      gql.GraphqlOperation<Map<String, Object?>, VendureCommercePayload>(
        document: intent.document,
        // The enum name is a log label, not the document's operation name:
        // a built-in document declares its own (e.g. `GetProducts`), and
        // sending `products` makes Vendure answer HTTP 500
        // "Invalid AST Node: undefined." Only a custom document, whose
        // caller supplied the name, carries one on the wire.
        operationName: intent.operationName,
        kind: switch (intent.effectiveKind) {
          VendureCommerceKind.mutation => gql.GraphqlOperationKind.mutation,
          VendureCommerceKind.subscription =>
            gql.GraphqlOperationKind.subscription,
          VendureCommerceKind.query ||
          VendureCommerceKind.list => gql.GraphqlOperationKind.query,
        },
        decodeData: (data) => BoundaryOk<VendureCommercePayload>(data),
      );

  Future<Result<VendureCommercePayload, AppFailure>> _execute(
    gql.GraphqlOperation<Map<String, Object?>, VendureCommercePayload>
    operation,
    Map<String, Object?> variables,
    ZfaContext context,
  ) async {
    final answer = await _port.execute(
      operation,
      variables: variables,
      context: context,
    );
    return answer.map((envelope) => envelope.data ?? const <String, Object?>{});
  }

  /// The first event of a subscription, or a typed failure when it ends empty.
  Future<Result<VendureCommercePayload, AppFailure>> _firstEvent(
    gql.GraphqlOperation<Map<String, Object?>, VendureCommercePayload>
    operation,
    Map<String, Object?> variables,
    ZfaContext context,
  ) async {
    if (context.cancellation.isCancelled) {
      return Err<VendureCommercePayload, AppFailure>(
        context.abortFailure ??
            AppFailure.cancelled(message: 'Vendure subscription cancelled'),
      );
    }
    // One subscription, one buffered event: the stream is listened to once and
    // cancelled as soon as the first event arrives, so a long-lived transport
    // is not held open by a single-shot read. The context's cancellation wins
    // the race exactly as it does for a query in VendureClient._send.
    final first =
        Completer<
          Result<
            gql.GraphqlResponseEnvelope<VendureCommercePayload>,
            AppFailure
          >
        >();
    final stream = _port.subscribe(
      operation,
      variables: variables,
      context: context,
    );
    late final StreamSubscription<
      Result<gql.GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>
    >
    subscription;
    subscription = stream.listen(
      (event) {
        if (first.isCompleted) return;
        first.complete(event);
        subscription.cancel();
      },
      onError: (Object error, StackTrace stackTrace) {
        if (first.isCompleted) return;
        first.complete(
          Err<gql.GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>(
            error is AppFailure ? error : AppFailure.from(error, stackTrace),
          ),
        );
      },
      onDone: () {
        if (first.isCompleted) return;
        first.complete(
          Err<gql.GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>(
            AppFailure.unexpected(
              message: 'The subscription ended without an event',
              code: 'vendure.subscription_empty',
            ),
          ),
        );
      },
    );
    final cancelled = context.cancellation.onCancel
        .then<
          Result<
            gql.GraphqlResponseEnvelope<VendureCommercePayload>,
            AppFailure
          >
        >(
          (_) =>
              Err<
                gql.GraphqlResponseEnvelope<VendureCommercePayload>,
                AppFailure
              >(
                context.abortFailure ??
                    AppFailure.cancelled(
                      message: 'Vendure subscription cancelled',
                    ),
              ),
        );
    final envelope =
        await Future.any<
          Result<
            gql.GraphqlResponseEnvelope<VendureCommercePayload>,
            AppFailure
          >
        >([first.future, cancelled]);
    await subscription.cancel();
    return envelope.map((env) => env.data ?? const <String, Object?>{});
  }
}
