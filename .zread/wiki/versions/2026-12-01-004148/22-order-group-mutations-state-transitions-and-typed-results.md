The **Order Group** (`OrderOperations`, exposed as `vendure.order`) is the transactional core of the Vendure SDK, orchestrating the entire lifecycle of a shopper's cart—from initial line-item creation and quantity adjustments to customer assignment, address and shipping configuration, coupon application, payment submission, and explicit state-machine transitions. Unlike simple query endpoints that return a single nullable entity or list, order mutations in Vendure return GraphQL union types that can resolve either to a mutated `Order` or to a domain-specific `ErrorResult` variant. The Order Group channels every operation through the `OrderRepository` port and `VendureDataSource` transport seam, decoding GraphQL `__typename` discriminators into strongly-typed Dart `sealed` classes so that callers can exhaustively pattern-match on success and failure states without exception handling.

## Architectural Position and End-to-End Call Flow
At the facade level, `Vendure._internal` instantiates `OrderOperations` with the injected `OrderRepository`. In production initializers, this repository is `DataOrderRepository`, backed by `GraphQLVendureDataSource`; in offline tests, `Vendure.forTesting` binds `DataOrderRepository` to `InMemoryVendureDataSource`. While `lib/src/domain/usecases/order/` defines standalone `UseCase` wrappers (`AddItemToOrderUseCase`, `GetActiveOrderUseCase`, `GetOrderByCodeUseCase`, and `TransitionOrderToStateUseCase`), `OrderOperations` invokes `OrderRepository` methods directly to assemble GraphQL documents, pass serialized input variables, and decode union or entity responses through the outbound port.

```mermaid
graph TD
    Caller["Client Code (vendure.order.*)"] --> Ops["OrderOperations"]
    Ops --> Repo["OrderRepository (Port)"]
    Repo --> DataRepo["DataOrderRepository"]
    DataRepo --> DS["VendureDataSource (Port)"]
    DS -->|Production| GQL["GraphQLVendureDataSource"]
    DS -->|Test / Offline| Mem["InMemoryVendureDataSource"]
    GQL -->|HTTP / WS| API["Vendure Shop-API"]
    DataRepo --> Docs["Order Mutations & Queries + orderFragment"]
    DataRepo --> Unions["Sealed Result Unions & Order Entity"]
    GQL --> Norm["VendureUtils.normalizeGraphQLData (__typename -> runtimeType)"]
    Norm --> Unions
```

The table below summarizes the 19 public methods exposed by `OrderOperations`, mapping each method to its GraphQL operation, input parameters, return type, and `expectedDataType` envelope key.

| Method | Kind | Input Parameters | Return Type | `expectedDataType` |
|---|---|---|---|---|
| `getActiveOrder` | Query | None | `Future<Order?>` | `'activeOrder'` |
| `getOrderByCode` | Query | `code: String` | `Future<Order>` | `'orderByCode'` |
| `getNextOrderStates` | List Query | None | `Future<List<String>>` | `'nextOrderStates'` |
| `getShippingMethods` | List Query | None | `Future<List<ShippingMethodQuote>>` | `'eligibleShippingMethods'` |
| `getPaymentMethods` | List Query | None | `Future<List<PaymentMethodQuote>>` | `'eligiblePaymentMethods'` |
| `addItemToOrder` | Mutation | `productVariantId: String`, `quantity: int` | `Future<UpdateOrderItemsResult>` | `'addItemToOrder'` |
| `adjustOrderLine` | Mutation | `orderLineId: String`, `quantity: int` | `Future<UpdateOrderItemsResult>` | `'adjustOrderLine'` |
| `removeOrderLine` | Mutation | `orderLineId: String` | `Future<RemoveOrderItemsResult>` | `'removeOrderLine'` |
| `removeAllOrderLines` | Mutation | None | `Future<RemoveOrderItemsResult>` | `'removeAllOrderLines'` |
| `setCustomerForOrder` | Mutation | `input: CreateCustomerInput` | `Future<SetCustomerForOrderResult>` | `'setCustomerForOrder'` |
| `setOrderShippingAddress` | Mutation | `input: CreateAddressInput` | `Future<ActiveOrderResult>` | `'setOrderShippingAddress'` |
| `setOrderBillingAddress` | Mutation | `input: CreateAddressInput` | `Future<ActiveOrderResult>` | `'setOrderBillingAddress'` |
| `setOrderShippingMethod` | Mutation | `shippingMethodId: String`, `additionalMethodIds: List<String>` | `Future<SetOrderShippingMethodResult>` | `'setOrderShippingMethod'` |
| `applyCouponCode` | Mutation | `couponCode: String` | `Future<ApplyCouponCodeResult>` | `'applyCouponCode'` |
| `removeCouponCode` | Mutation | `couponCode: String` | `Future<Order>` | `'removeCouponCode'` |
| `setOrderCustomFields` | Mutation | `input: UpdateOrderInput` | `Future<ActiveOrderResult>` | `'setOrderCustomFields'` |
| `addPaymentToOrder` | Mutation | `input: PaymentInput` | `Future<AddPaymentToOrderResult>` | `'addPaymentToOrder'` |
| `transitionOrderToState` | Mutation | `state: String` | `Future<TransitionOrderToStateResult>` | `'transitionOrderToState'` |

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L44-L78), [order_operations.dart](lib/src/domain/operations/order_operations.dart#L4-L112), [order_repository.dart](lib/src/domain/repositories/order_repository.dart#L8-L65), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L29-L257), [facade.md](specs/001-vendure-zuraffa-rewrite/contracts/facade.md#L27-L37)

## Reading Orders and Eligible Quotes
Order retrieval relies on two distinct query mechanisms: nullable active order resolution and direct lookup by order code. When `getActiveOrder()` executes `getActiveOrderQuery`, it queries `activeOrder` and decodes into `Order.fromJson`. Because a guest session without an active cart is a valid state in Vendure, the GraphQL datasource explicitly checks whether the server answered `activeOrder` with JSON `null` via `_defaultAnsweredNull` rather than throwing a missing-data exception, allowing `getActiveOrder()` to return `Order?` (`null`). By contrast, `getOrderByCode({required String code})` executes `getOrderByCodeQuery` with `{'code': code}` and expects a non-null `Order`. Supporting checkout configuration, `getNextOrderStates()` uses `queryList<String>` without a `fromJson` decoder on scalar string arrays, while `getShippingMethods()` and `getPaymentMethods()` use `queryList` with `ShippingMethodQuote.fromJson` and `PaymentMethodQuote.fromJson` to decode `eligibleShippingMethods` and `eligiblePaymentMethods`.

Sources: [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L74-L129), [get_active_order_query.dart](lib/src/queries/get_active_order_query.dart#L3-L11), [get_order_by_code_query.dart](lib/src/queries/get_order_by_code_query.dart#L3-L11), [get_next_order_states_query.dart](lib/src/queries/get_next_order_states_query.dart#L1-L6), [get_shipping_methods_query.dart](lib/src/queries/get_shipping_methods_query.dart#L1-L14), [get_payment_methods_query.dart](lib/src/queries/get_payment_methods_query.dart#L1-L14), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L576-L598), [facade_suite_test.dart](test/facade_suite_test.dart#L110-L190)

## Cart Mutations and `UpdateOrderItemsResult` / `RemoveOrderItemsResult`
Line-item mutations represent the first class of order union results. Adding or adjusting items (`addItemToOrder` and `adjustOrderLine`) sends `productVariantId` or `orderLineId` alongside `quantity` and decodes the response into **`UpdateOrderItemsResult`**, a `sealed` class with five variants:
- **`Order`**: The updated order containing recalculated totals, taxes, and line adjustments.
- **`InsufficientStockError`**: Carries `quantityAvailable` and the current `order` alongside `errorCode` and `message`, enabling the UI to display available inventory without a second round-trip.
- **`NegativeQuantityError`**: Returned when `quantity <= 0` is supplied to `addItemToOrder` or `adjustOrderLine`.
- **`OrderLimitError`**: Returned when adding items exceeds the channel's `maxItems` limit.
- **`OrderModificationError`**: Returned when a line modification violates order state or configuration rules.

Removing one line (`removeOrderLine`) or clearing the cart (`removeAllOrderLines`) decodes into **`RemoveOrderItemsResult`**, a `sealed` class restricted to two variants: **`Order`** on success and **`OrderModificationError`** on failure.

Sources: [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L34-L46), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L154-L190), [update_order_items_result.dart](lib/src/domain/entities/update_order_items_result/update_order_items_result.dart#L19-L173), [remove_order_items_result.dart](lib/src/domain/entities/remove_order_items_result/remove_order_items_result.dart#L19-L120), [add_item_to_order_mutation.dart](lib/src/mutations/add_item_to_order_mutation.dart#L3-L38), [adjust_order_line_mutation.dart](lib/src/mutations/adjust_order_line_mutation.dart#L3-L18), [remove_order_line_mutation.dart](lib/src/mutations/remove_order_line_mutation.dart#L3-L18), [remove_all_order_lines_mutation.dart](lib/src/mutations/remove_all_order_lines_mutation.dart#L3-L18)

## Customer, Address, Shipping, and Custom Field Assignments
Transitioning a guest cart into a registered or guest-checkout order—and configuring how it ships—relies on four specialized union result types:

1. **Customer Assignment (`SetCustomerForOrderResult`)**: `setCustomerForOrder(input: CreateCustomerInput)` attaches customer details (`emailAddress`, `firstName`, `lastName`, `phoneNumber?`, `title?`, `customFields?`) to the active order. It returns a `sealed` **`SetCustomerForOrderResult`** with five variants: **`Order`** (which includes the attached `Customer? customer` field), **`AlreadyLoggedInError`**, **`EmailAddressConflictError`**, **`GuestCheckoutError`** (carrying `errorDetail`), and **`NoActiveOrderError`**.
2. **Address & Custom Fields (`ActiveOrderResult`)**: Setting `shippingAddress` or `billingAddress` via `CreateAddressInput` (`setOrderShippingAddress`, `setOrderBillingAddress`) and updating custom fields via `UpdateOrderInput` (`setOrderCustomFields`) both return **`ActiveOrderResult`**, a `sealed` class with two variants: **`Order`** and **`NoActiveOrderError`**.
3. **Shipping Method Selection (`SetOrderShippingMethodResult`)**: `setOrderShippingMethod` accepts a primary `shippingMethodId` and optional `additionalMethodIds` (defaulting to `const []`), merges them into a single `List<String>` passed as the GraphQL `[ID!]!` variable `shippingMethodId`, and decodes **`SetOrderShippingMethodResult`**. This `sealed` union has four variants: **`Order`**, **`OrderModificationError`**, **`IneligibleShippingMethodError`**, and **`NoActiveOrderError`**.

Sources: [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L48-L72), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L131-L142), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L227-L255), [set_customer_for_order_result.dart](lib/src/domain/entities/set_customer_for_order_result/set_customer_for_order_result.dart#L20-L169), [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L19-L117), [set_order_shipping_method_result.dart](lib/src/domain/entities/set_order_shipping_method_result/set_order_shipping_method_result.dart#L19-L150), [set_customer_for_order_mutation.dart](lib/src/mutations/set_customer_for_order_mutation.dart#L3-L42), [set_order_shipping_method_mutation.dart](lib/src/mutations/set_order_shipping_method_mutation.dart#L3-L26)

## Coupon Lifecycle: `ApplyCouponCodeResult` vs. Direct `Order`
Promotion codes exhibit an asymmetric return contract in the Order Group. Applying a coupon via `applyCouponCode({required String couponCode})` returns **`ApplyCouponCodeResult`**, a `sealed` union covering both successful application (**`Order`**) and three specific rejection variants:
- **`CouponCodeExpiredError`**: Includes `couponCode`, `errorCode`, and `message`.
- **`CouponCodeInvalidError`**: Includes `couponCode`, `errorCode`, and `message`.
- **`CouponCodeLimitError`**: Includes `couponCode`, `limit`, `errorCode`, and `message`.

Removing a coupon via `removeCouponCode({required String couponCode})` returns a direct **`Order`** rather than a union type, reflecting the GraphQL schema's non-union return type for `removeCouponCode`.

Sources: [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L192-L212), [apply_coupon_code_result.dart](lib/src/domain/entities/apply_coupon_code_result/apply_coupon_code_result.dart#L19-L161), [apply_coupon_code_mutation.dart](lib/src/mutations/apply_coupon_code_mutation.dart#L3-L36), [remove_coupon_code_mutation.dart](lib/src/mutations/remove_coupon_code_mutation.dart#L3-L12)

## Payment Submission (`AddPaymentToOrderResult`) and State Transitions (`TransitionOrderToStateResult`)
The final stage of the order lifecycle combines payment processing and explicit state-machine transitions, producing the richest error unions in the Order Group.

When `addPaymentToOrder(input: PaymentInput)` is called with `method` and `metadata`, it decodes **`AddPaymentToOrderResult`**, a `sealed` class with seven variants:
- **`Order`**: The order after payment state updates.
- **`OrderPaymentStateError`**: Raised when the order's current payment state does not permit adding a payment.
- **`IneligiblePaymentMethodError`**: Carries `eligibilityCheckerMessage` from the payment eligibility checker.
- **`PaymentDeclinedError`** & **`PaymentFailedError`**: Both carry `paymentErrorMessage` alongside `errorCode` and `message` to distinguish gateway declines from processing failures.
- **`OrderStateTransitionError`**: Carries `fromState`, `toState`, and `transitionError`.
- **`NoActiveOrderError`**: Raised if no active order exists in the session.

When `transitionOrderToState({required String state})` is invoked (for example, moving from `AddingPayment` to `ArrangingPayment`), it decodes **`TransitionOrderToStateResult`**, a `sealed` class with two variants: **`Order`** (reflecting the new `state` string) and **`OrderStateTransitionError`** (detailing `fromState`, `toState`, and `transitionError`).

```mermaid
stateDiagram-v2
    [*] --> ActiveCart: addItemToOrder (Order)
    ActiveCart --> ActiveCart: adjustOrderLine / removeOrderLine / applyCouponCode / setOrderShippingAddress / setOrderShippingMethod
    ActiveCart --> CheckoutCustomer: setCustomerForOrder (Order)
    CheckoutCustomer --> PaymentStage: addPaymentToOrder (Order)
    PaymentStage --> TransitionResult: transitionOrderToState(state)
    TransitionResult --> OrderPlaced: Success (Order)
    TransitionResult --> TransitionResult: OrderStateTransitionError (fromState, toState, transitionError)
```

Sources: [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L85-L96), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L214-L225), [add_payment_to_order_result.dart](lib/src/domain/entities/add_payment_to_order_result/add_payment_to_order_result.dart#L19-L213), [transition_order_to_state_result.dart](lib/src/domain/entities/transition_order_to_state_result/transition_order_to_state_result.dart#L19-L129), [add_payment_to_order_mutation.dart](lib/src/mutations/add_payment_to_order_mutation.dart#L3-L48), [transition_order_to_state_mutation.dart](lib/src/mutations/transition_order_to_state_mutation.dart#L3-L22)

## Wire Discriminator Mechanics and Shared `Order` Fragment
Every Order mutation and object query composes `orderFragment` (`lib/src/fragments/order_fragment.dart`), which requests `__typename` alongside scalar fields (`id`, `code`, `state`, `active`, `total`, `totalWithTax`, etc.) and nested fragments (`OrderLine`, `OrderAddress`, `Payment`, `Fulfillment`, `ShippingLine`, `Promotion`, `Surcharge`, `HistoryEntryList`). During response extraction in both `GraphQLVendureDataSource` and `InMemoryVendureDataSource`, `VendureUtils.normalizeGraphQLData(..., convertEnums: false)` recursively transforms the GraphQL `__typename` key (e.g., `'Order'`, `'InsufficientStockError'`) into a lower-camelCase `runtimeType` key (e.g., `'order'`, `'insufficientStockError'`). Each `sealed` result class's factory `fromJson` reads `json['runtimeType']` in a `switch` statement and dispatches to the matching variant's generated `_$<Variant>FromJson` decoder. Furthermore, `lib/src/domain/entities/exports.dart` exports each union file with `show <UnionType>` (such as `show UpdateOrderItemsResult`), intentionally hiding duplicate internal variant class declarations so that consumers reference `Order` and error types from their standalone entity exports while pattern-matching against the sealed union base types.

Sources: [order_fragment.dart](lib/src/fragments/order_fragment.dart#L4-L73), [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L127-L175), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L127-L136), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L347-L355), [exports.dart](lib/src/domain/entities/exports.dart#L1-L11), [exports.dart](lib/src/domain/entities/exports.dart#L203-L238), [error_fragment.dart](lib/src/fragments/error_fragment.dart#L1-L17)

## Practical Implementation and Offline Verification
In application code, callers pattern-match on the sealed result using Dart 3 `switch` expressions or `if-case` statements to extract the `Order` or inspect specific error fields. To verify order flows offline without a live server, `Vendure.forTesting` with `InMemoryVendureDataSource` records every outbound `VendureRequestRecord` (`document`, `variables`, `headers`, `isMutation`, `expectedDataType`) and returns scripted payloads keyed by `expectedDataType` (matching raw `__typename` or normalized `runtimeType`).

```dart
// Production checkout transition with exhaustive sealed union matching
final result = await vendure.order.transitionOrderToState(
  state: 'ArrangingPayment',
);

switch (result) {
  case Order(:final state, :final code):
    print('Order $code transitioned to $state');
  case OrderStateTransitionError(:final fromState, :final toState, :final transitionError):
    print('Transition failed from $fromState to $toState: $transitionError');
}
```

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L88), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L6-L55), [facade_suite_test.dart](test/facade_suite_test.dart#L8-L40), [facade_suite_test.dart](test/facade_suite_test.dart#L134-L189), [add_item_to_order_usecase.dart](lib/src/domain/usecases/order/add_item_to_order_usecase.dart#L7-L32), [transition_order_to_state_usecase.dart](lib/src/domain/usecases/order/transition_order_to_state_usecase.dart#L7-L26)

## Next Steps in the Catalog
Having explored how the Order Group manages cart mutations, state transitions, and typed union results, continue with the remaining operation groups and architectural references:
- [Auth Group: Header-Borne Tokens, Refresh, and Credential Classification](23-auth-group-header-borne-tokens-refresh-and-credential-classification)
- [Catalog, Customer, and System Groups](24-catalog-customer-and-system-groups)
- [Custom Group: Raw Documents, Pagination, and Header Extraction](25-custom-group-raw-documents-pagination-and-header-extraction)
- [Sealed Result Unions and Wire Discriminator Dispatch](19-sealed-result-unions-and-wire-discriminator-dispatch)
- [Cart to Checkout: Active Order, Items, Addresses, Shipping, Payment](4-cart-to-checkout-active-order-items-addresses-shipping-payment)