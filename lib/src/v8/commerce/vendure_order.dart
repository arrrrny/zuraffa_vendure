import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/types/order.dart';
import '../../domain/entities/types/payment_method_quote.dart';
import '../../domain/entities/types/shipping_method_quote.dart';
import 'vendure_commerce_decode.dart';
import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';
import 'vendure_commerce_usecase.dart';
import 'vendure_order_detail_mapping.dart';
import 'vendure_order_mapping.dart';
import 'vendure_order_outbox.dart';
import 'vendure_store_repository.dart';

/// What a queued-capable order mutation ended as.
sealed class VendureOrderOutcome<T> {
  const VendureOrderOutcome();
}

/// The mutation reached the server and answered [value].
final class VendureApplied<T> extends VendureOrderOutcome<T> {
  const VendureApplied(this.value);
  final T value;
}

/// The network was unavailable; the mutation is queued under [requestId].
final class VendureQueued<T> extends VendureOrderOutcome<T> {
  const VendureQueued(this.requestId);
  final String requestId;
}

/// The mutation was refused by the server (or by the client) with [failure].
final class VendureRejected<T> extends VendureOrderOutcome<T> {
  const VendureRejected(this.failure);
  final AppFailure failure;
}

/// The order domain: the active cart, its line/coupon/shipping/payment
/// mutations, and the offline write-behind queue that keeps cart edits alive
/// across a flaky network.
///
/// Every mutation carries an optional idempotency key into the gateway (which
/// deduplicates a keyed mutation when the app wires a
/// [ZfaIdempotencyStore]) and writes the resulting [Order] back into the
/// [ZfaStore], so the cart UI watches one normalized entity.
final class VendureOrder {
  /// Wires the order use cases over [gateway].
  VendureOrder({required this.gateway, required this.orderStore, this.outbox})
    : getActiveOrder = VendureCachedUseCase<Order>(
        gateway: gateway,
        operation: VendureCommerceOperation.activeOrder,
        repository: orderStore,
        keyOf: (_) => activeOrderKey,
        singleton: true,
        decode: (payload) => _decodeNullableOrder(payload, 'activeOrder'),
      ),
      getOrderByCode = VendureCommerceUseCase<Order>(
        gateway: gateway,
        operation: VendureCommerceOperation.orderByCode,
        decode: (payload) => _decodeNullableOrder(payload, 'orderByCode'),
      ),
      getShippingMethods = VendureCommerceUseCase<List<ShippingMethodQuote>>(
        gateway: gateway,
        operation: VendureCommerceOperation.eligibleShippingMethods,
        decode: (payload) => _decodeList<ShippingMethodQuote>(
          payload,
          'eligibleShippingMethods',
          ShippingMethodQuote.fromWire,
        ),
      ),
      getPaymentMethods = VendureCommerceUseCase<List<PaymentMethodQuote>>(
        gateway: gateway,
        operation: VendureCommerceOperation.eligiblePaymentMethods,
        decode: (payload) => _decodeList<PaymentMethodQuote>(
          payload,
          'eligiblePaymentMethods',
          PaymentMethodQuote.fromWire,
        ),
      ),
      getNextOrderStates = VendureCommerceUseCase<List<String>>(
        gateway: gateway,
        operation: VendureCommerceOperation.nextOrderStates,
        decode: (payload) => commerceFieldList(
          payload,
          'nextOrderStates',
        ).map((state) => '$state').toList(growable: false),
      ),
      addItem = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.addItem,
      ),
      adjustOrderLine = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.adjustOrderLine,
      ),
      removeOrderLine = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.removeOrderLine,
      ),
      removeAllOrderLines = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.removeAllOrderLines,
      ),
      applyCoupon = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.applyCoupon,
      ),
      removeCoupon = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.removeCoupon,
      ),
      setShippingMethod = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.setShippingMethod,
      ),
      setShippingAddress = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.setShippingAddress,
      ),
      setBillingAddress = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.setBillingAddress,
      ),
      addPayment = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.addPayment,
      ),
      transitionOrderState = _orderMutation(
        gateway,
        orderStore,
        VendureCommerceOperation.transitionOrderState,
      );

  /// The stable store key the active order is cached under.
  static const String activeOrderKey = 'active-order';

  /// The network path every order use case was built over.
  final VendureCommerceGateway gateway;

  /// The store-backed order cache.
  final VendureStoreRepository<Order> orderStore;

  /// The offline write-behind queue, when the app wires one.
  final VendureOrderOutbox? outbox;

  /// The active cart, read through the store.
  final VendureCachedUseCase<Order> getActiveOrder;

  /// One order by its human code.
  final VendureCommerceUseCase<Order> getOrderByCode;

  /// Eligible shipping methods.
  final VendureCommerceUseCase<List<ShippingMethodQuote>> getShippingMethods;

  /// Eligible payment methods.
  final VendureCommerceUseCase<List<PaymentMethodQuote>> getPaymentMethods;

  /// The states the active order may transition to.
  final VendureCommerceUseCase<List<String>> getNextOrderStates;

  /// Adds a variant to the cart.
  final VendureCommerceUseCase<Order> addItem;

  /// Adjusts a line's quantity (`0` removes it).
  final VendureCommerceUseCase<Order> adjustOrderLine;

  /// Removes one line.
  final VendureCommerceUseCase<Order> removeOrderLine;

  /// Empties the cart.
  final VendureCommerceUseCase<Order> removeAllOrderLines;

  /// Applies a coupon code.
  final VendureCommerceUseCase<Order> applyCoupon;

  /// Removes a coupon code.
  final VendureCommerceUseCase<Order> removeCoupon;

  /// Selects a shipping method.
  final VendureCommerceUseCase<Order> setShippingMethod;

  /// Sets the shipping address.
  final VendureCommerceUseCase<Order> setShippingAddress;

  /// Sets the billing address.
  final VendureCommerceUseCase<Order> setBillingAddress;

  /// Attaches a payment to the order.
  final VendureCommerceUseCase<Order> addPayment;

  /// Transitions the order to a new state.
  final VendureCommerceUseCase<Order> transitionOrderState;

  /// Reads the active order (cache-first).
  Future<Result<Order?, AppFailure>> activeOrder({
    bool refresh = false,
    ZfaContext? context,
  }) async => emptyAsNull(
    await getActiveOrder(
      vendureIntent(VendureCommerceOperation.activeOrder, refresh: refresh),
      context ?? ZfaContext.root(),
    ),
  );

  /// Adds [quantity] of [variantId], queueing the edit when offline.
  Future<VendureOrderOutcome<Order>> addVariant(
    String variantId,
    int quantity, {
    required ZfaContext context,
    String? idempotencyKey,
    bool queueWhenOffline = true,
  }) {
    final intent = vendureIntent(
      VendureCommerceOperation.addItem,
      variables: <String, Object?>{
        'productVariantId': variantId,
        'quantity': quantity,
      },
      idempotencyKey: idempotencyKey,
    );
    return _settle(
      addItem(intent, context),
      intent: intent,
      context: context,
      queueWhenOffline: queueWhenOffline,
    );
  }

  /// Applies [couponCode], queueing the edit when offline.
  Future<VendureOrderOutcome<Order>> applyCouponCode(
    String couponCode, {
    required ZfaContext context,
    String? idempotencyKey,
    bool queueWhenOffline = true,
  }) {
    final intent = vendureIntent(
      VendureCommerceOperation.applyCoupon,
      variables: <String, Object?>{'couponCode': couponCode},
      idempotencyKey: idempotencyKey,
    );
    return _settle(
      applyCoupon(intent, context),
      intent: intent,
      context: context,
      queueWhenOffline: queueWhenOffline,
    );
  }

  /// Sets the shipping method, queueing the edit when offline.
  Future<VendureOrderOutcome<Order>> selectShippingMethod(
    String shippingMethodId, {
    required ZfaContext context,
    String? idempotencyKey,
    bool queueWhenOffline = true,
  }) {
    final intent = vendureIntent(
      VendureCommerceOperation.setShippingMethod,
      variables: <String, Object?>{
        'shippingMethodId': <String>[shippingMethodId],
      },
      idempotencyKey: idempotencyKey,
    );
    return _settle(
      setShippingMethod(intent, context),
      intent: intent,
      context: context,
      queueWhenOffline: queueWhenOffline,
    );
  }

  /// Replays the offline queue through the gateway.
  ///
  /// [onRejected] fires for every queued mutation the server answered with an
  /// error-union branch: that entry is retired (the server decided) but never
  /// counted as pushed.
  Future<Result<int, AppFailure>> drainOutbox({
    required ZfaContext context,
    Duration retryBackoff = const Duration(seconds: 30),
    void Function(VendureCommerceIntent intent, AppFailure failure)? onRejected,
  }) {
    final queue = outbox;
    if (queue == null) {
      return Future<Result<int, AppFailure>>.value(Ok<int, AppFailure>(0));
    }
    return queue.drain(
      context: context,
      retryBackoff: retryBackoff,
      push: (intent) async {
        final outcome = await gateway.dispatch<VendureCommercePayload>(
          intent,
          context,
          decode: (payload) => payload,
        );
        final rootField = intent.effectiveRootField;
        final Object? field = rootField == null
            ? null
            : switch (outcome) {
                Ok<VendureCommercePayload, AppFailure>(:final value) =>
                  value[rootField],
                Err<VendureCommercePayload, AppFailure>() => null,
              };
        if (field is Map &&
            isVendureErrorPayload(<String, Object?>{
              for (final e in field.entries) e.key.toString(): e.value,
            })) {
          AppFailure rejected;
          try {
            commerceUnionError(<String, Object?>{
              for (final e in field.entries) e.key.toString(): e.value,
            }, operation: intent.effectiveOperationName);
          } on AppFailure catch (failure) {
            rejected = failure;
          }
          onRejected?.call(intent, rejected);
          return const Ok<VendureDrainPush, AppFailure>(
            VendureDrainPush.rejected,
          );
        }
        return outcome.map((_) => VendureDrainPush.pushed);
      },
    );
  }

  Future<VendureOrderOutcome<Order>> _settle(
    Future<Result<Order, AppFailure>> pending, {
    required VendureCommerceIntent intent,
    required ZfaContext context,
    required bool queueWhenOffline,
  }) async {
    final result = await pending;
    switch (result) {
      case Ok<Order, AppFailure>(:final value):
        return VendureApplied<Order>(value);
      case Err<Order, AppFailure>(:final failure):
        final queue = outbox;
        // A connection-level failure, a timeout or a rate limit is worth replaying
        // later. A NetworkFailure that carries an HTTP status is a server ANSWER
        // (5xx is mapped to `network` by the transport on purpose, so it is
        // classified without a body): re-sending a deterministic server error on
        // every drain is not a retry, it is an infinite loop with a backoff.
        final offline =
            failure is TimeoutFailure ||
            failure is RateLimitFailure ||
            (failure is NetworkFailure && failure.statusCode == null);
        if (queueWhenOffline && queue != null && offline) {
          final requestId = await queue.enqueue(intent, context: context);
          return VendureQueued<Order>(requestId);
        }
        return VendureRejected<Order>(failure);
    }
  }
}

VendureCommerceUseCase<Order> _orderMutation(
  VendureCommerceGateway gateway,
  VendureStoreRepository<Order> store,
  VendureCommerceOperation operation,
) => VendureCommerceUseCase<Order>(
  gateway: gateway,
  operation: operation,
  onValue: (order, ctx) => store.put(order, ctx),
  decode: (payload) => commerceUnion(
    commerceField(payload, operation.rootField),
    operation: operation.name,
    decode: (success) =>
        cartOrderFromWire(success, path: '/${operation.rootField}'),
  ),
);

Order _decodeNullableOrder(VendureCommercePayload payload, String field) {
  if (!payload.containsKey(field)) {
    throw AppFailure.unexpected(
      message: 'The response carries no $field envelope key',
      code: 'vendure.boundary',
    );
  }
  final raw = payload[field];
  if (raw == null) {
    throw AppFailure.notFound(
      message: 'The server answered no $field',
      code: 'vendure.empty',
    );
  }
  return orderDetailFromWire(
    commerceObject(raw, path: '/$field'),
    path: '/$field',
  );
}

List<T> _decodeList<T>(
  VendureCommercePayload payload,
  String field,
  ZorphyBoundaryResult<T> Function(Map<String, Object?> wire) decode,
) {
  final raw = commerceFieldList(payload, field);
  return <T>[
    for (var index = 0; index < raw.length; index++)
      commerceEntity(
        decode(commerceObject(raw[index], path: '/$field[$index]')),
        path: '/$field[$index]',
      ),
  ];
}
