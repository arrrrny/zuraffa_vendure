import 'dart:async';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';
import 'vendure_store_repository.dart';

/// Unwraps a kernel [Result] or rethrows its typed failure.
///
/// The rethrow is what makes a use case's `execute` body able to speak plain
/// values: [ZfaUseCase.call] catches the [AppFailure] and returns it as `Err`.
T unwrapCommerceResult<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw failure,
};

/// Maps an `empty` answer (a legitimate null resource) to a nullable success.
///
/// The use case stays non-nullable so it can read through a typed store
/// repository; the domain method is where "signed out" becomes `null` instead
/// of an error.
Result<T?, AppFailure> emptyAsNull<T>(Result<T, AppFailure> result) =>
    switch (result) {
      Err<T, AppFailure>(:final failure) when failure.code == 'vendure.empty' =>
        Ok<T?, AppFailure>(null),
      Ok<T, AppFailure>(:final value) => Ok<T?, AppFailure>(value),
      Err<T, AppFailure>(:final failure) => Err<T?, AppFailure>(failure),
    };

/// Refuses an intent that does not name the operation this use case owns.
void checkCommerceOperation(
  VendureCommerceIntent intent,
  VendureCommerceOperation expected,
) {
  if (intent.operation != expected) {
    throw AppFailure.unexpected(
      message:
          'This use case runs ${expected.name}, '
          'but the intent names ${intent.operation.name}',
      code: 'vendure.operation_mismatch',
    );
  }
}

/// The gateway-backed [ZfaUseCase]: one commerce operation, one decoded type.
///
/// The decode function runs at the wire boundary, so a malformed payload is a
/// typed [AppFailure] on the returned `Err` rather than a cast error.
final class VendureCommerceUseCase<O>
    extends ZfaUseCase<VendureCommerceIntent, O> {
  /// Creates a use case for [operation] decoding with [decode].
  VendureCommerceUseCase({
    required this.gateway,
    required this.operation,
    required this.decode,
    this.onValue,
  });

  /// The network path this use case dispatches through.
  final VendureCommerceGateway gateway;

  /// The operation this use case owns.
  final VendureCommerceOperation operation;

  /// The wire-boundary decoder.
  final O Function(VendureCommercePayload payload) decode;

  /// Side effect for a decoded value, run with the executing context.
  ///
  /// It is how a mutation result reaches the store: the use case is the layer
  /// that holds the [ZfaContext], so a store write happens here instead of
  /// inside the context-free decoder.
  final void Function(O value, ZfaContext context)? onValue;

  @override
  Future<O> execute(VendureCommerceIntent intent, ZfaContext ctx) async {
    checkCommerceOperation(intent, operation);
    final value = unwrapCommerceResult(
      await gateway.dispatch(intent, ctx, decode: decode),
    );
    onValue?.call(value, ctx);
    return value;
  }
}

/// A [ZfaUseCase] whose successful answer is written through a [ZfaStore].
///
/// A cache hit answers without touching the network; [refresh] forces the
/// fetch and replaces the cached entity.
final class VendureCachedUseCase<T extends ZorphyEntityBase<Object?>>
    extends ZfaUseCase<VendureCommerceIntent, T> {
  /// Creates a cached use case for [operation].
  VendureCachedUseCase({
    required this.gateway,
    required this.operation,
    required this.decode,
    required this.repository,
    required this.keyOf,
    this.refresh = false,
    this.singleton = false,
  });

  /// The network path this use case dispatches through.
  final VendureCommerceGateway gateway;

  /// The operation this use case owns.
  final VendureCommerceOperation operation;

  /// The wire-boundary decoder.
  final T Function(VendureCommercePayload payload) decode;

  /// The store-backed cache.
  final VendureStoreRepository<T> repository;

  /// Resolves the entity's principal key from the intent.
  final Object Function(VendureCommerceIntent intent) keyOf;

  /// Whether to bypass the cache and replace it with a fresh answer.
  final bool refresh;

  /// Whether [keyOf] names a singleton slot (the active cart, the signed-in
  /// customer) rather than a principal key.
  final bool singleton;

  @override
  Future<T> execute(VendureCommerceIntent intent, ZfaContext ctx) async {
    checkCommerceOperation(intent, operation);
    final key = keyOf(intent);
    Future<Result<T, AppFailure>> fetch() =>
        gateway.dispatch(intent, ctx, decode: decode);
    final refreshed = refresh || intent.refresh;
    final result = await switch ((refreshed, singleton)) {
      (true, true) => repository.refreshThroughSingleton(key, fetch, ctx),
      (true, false) => repository.refreshThrough(key, fetch, ctx),
      (false, true) => repository.readThroughSingleton(key, fetch, ctx),
      (false, false) => repository.readThrough(key, fetch, ctx),
    };
    return unwrapCommerceResult(result);
  }
}

/// The gateway-backed [ZfaStreamUseCase]: a stream of decoded commerce
/// values.
///
/// It validates the intent's operation and forwards the source; the base
/// class's cooperative checkpoint (before the source is produced and again
/// before every emission) is what re-checks the context.
final class VendureCommerceStreamUseCase<O>
    extends ZfaStreamUseCase<VendureCommerceIntent, O> {
  /// Creates a stream use case for [operation] fed by [source].
  VendureCommerceStreamUseCase({required this.operation, required this.source});

  /// The operation this use case owns.
  final VendureCommerceOperation operation;

  /// Produces the stream for a validated intent and context.
  final Stream<O> Function(VendureCommerceIntent intent, ZfaContext ctx) source;

  @override
  Stream<O> execute(VendureCommerceIntent intent, ZfaContext ctx) async* {
    checkCommerceOperation(intent, operation);
    yield* source(intent, ctx);
  }
}

/// Turns a [ZfaWatch] into a broadcast-free stream: the current value first,
/// then one emission per store change, until the subscription is cancelled.
///
/// The watch is disposed with the subscription, so a screen that stops
/// listening stops recomputing.
Stream<T> watchAsStream<T>(ZfaWatch<T> watch, ZfaStore store) {
  late final StreamController<T> controller;
  void Function()? detach;
  T? last;
  var hasLast = false;

  controller = StreamController<T>(
    onListen: () {
      void emit() {
        if (controller.isClosed) return;
        final next = watch.value;
        if (hasLast && next == last) return;
        last = next;
        hasLast = true;
        controller.add(next);
      }

      emit();
      detach = store.onChange(emit);
    },
    onCancel: () {
      detach?.call();
      detach = null;
      watch.dispose();
      return controller.close();
    },
  );
  return controller.stream;
}
