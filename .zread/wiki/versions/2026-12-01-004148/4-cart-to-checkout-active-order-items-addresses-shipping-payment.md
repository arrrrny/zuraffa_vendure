This page is a beginner-friendly, end-to-end walkthrough of the **cart-to-checkout journey** in this Dart package: reading the **active order**, changing its **items**, attaching **shipping and billing addresses**, choosing **shipping and payment methods**, and finally **transitioning the order state**. The central idea to understand first is that the cart is not a local Dart object you mutate; it is the server-side `Order` returned by the `activeOrder` query, and every change is a GraphQL mutation whose result is decoded into a typed value. The public entry point for all of these operations is `vendure.order`, an `OrderOperations` instance that forwards each call through a repository and the outbound datasource port.

A second idea to internalize early is that many checkout mutations do not return an `Order` directly. They return a **sealed result union** such as `UpdateOrderItemsResult`, `ActiveOrderResult`, `SetOrderShippingMethodResult`, or `AddPaymentToOrderResult`. A successful mutation therefore produces an `Order` variant, while a business failure produces a typed error variant such as `OrderModificationError`, `IneligibleShippingMethodError`, or `PaymentDeclinedError`. Learning to switch over those sealed types is the core skill this page teaches.

Sources: [order_operations.dart](lib/src/domain/operations/order_operations.dart#L1-L112), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L29-L96), [update_order_items_result.dart](lib/src/domain/entities/update_order_items_result/update_order_items_result.dart#L19-L43)

## The Mental Model: One Active Order, Many Typed Results
Before writing any code, picture the checkout flow as a loop around one shared server-side cart. The diagram below shows the relationship between the facade group, the repository, the datasource port, and the sealed result types you will handle in your UI. Read it as “my app calls `vendure.order`, the repository assembles a GraphQL document, and the response becomes either an `Order` or a typed error.”

```mermaid
flowchart TD
    App["Your app"] --> Ops["vendure.order (OrderOperations)"]
    Ops --> Repo["DataOrderRepository"]
    Repo --> Port["VendureDataSource port"]
    Port --> GQL["GraphQL / in-memory adapter"]
    GQL --> Union["Sealed result union"]
    Union -->|success| Order["Order variant"]
    Union -->|failure| Err["Typed error variant"]
```

The `OrderOperations` class is deliberately thin: each method simply forwards to the repository with the same arguments, which means the API you learn here is stable across real and in-memory adapters. The repository is where the GraphQL document, variables, decoder, and `expectedDataType` are chosen for each operation. Because the same port contract is used everywhere, the code you write against `vendure.order` behaves the same in tests and production.

Sources: [order_operations.dart](lib/src/domain/operations/order_operations.dart#L4-L51), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L29-L46), [order_repository.dart](lib/src/domain/repositories/order_repository.dart#L6-L61)

## Step 1 — Read the Active Order
The journey begins with `getActiveOrder()`, which sends the `activeOrder` query and decodes the response into an `Order?`. The nullable return type is meaningful: `null` means there is no active cart for the current session yet, which is normal for a new guest. This is different from the `NoActiveOrderError` variant you may receive from mutations, so keep the two concepts separate: a query returns `Order?`, while a mutation returns a sealed union that can contain `NoActiveOrderError`.

The `Order` entity exposes the fields a checkout screen needs: `id`, `code`, `state`, `lines`, `totalQuantity`, `subTotal`, `total`, `shipping`, `shippingWithTax`, `totalWithTax`, `shippingAddress`, `billingAddress`, `payments`, and `couponCodes`. In the test suite, a scripted `activeOrder` response is decoded into a real `Order` with `id` and `code`, proving that the document is sent and the entity is reconstructed from the wire payload.

```dart
final order = await vendure.order.getActiveOrder();
if (order == null) {
  // No cart yet: show an empty cart state.
} else {
  print('Cart ${order.code} has ${order.totalQuantity} items');
}
```

Sources: [order_operations.dart](lib/src/domain/operations/order_operations.dart#L31-L33), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L74-L83), [order.zorphy.dart](lib/src/domain/entities/order/order.zorphy.dart#L12-L104), [facade_suite_test.dart](test/facade_suite_test.dart#L111-L132)

## Step 2 — Add, Adjust, and Remove Items
Items are changed with three mutations that all return `UpdateOrderItemsResult` or `RemoveOrderItemsResult`. `addItemToOrder` takes a `productVariantId` and `quantity`; `adjustOrderLine` takes an `orderLineId` and a new `quantity`; `removeOrderLine` and `removeAllOrderLines` take no item data beyond the line id. The result is always a union, so you must switch on the runtime variant rather than assuming success.

The table below summarizes the item operations and the arguments each one expects.

| Operation | Required arguments | Success variant | Typical failure variants |
| --- | --- | --- | --- |
| `addItemToOrder` | `productVariantId`, `quantity` | `Order` | `InsufficientStockError`, `NegativeQuantityError`, `OrderLimitError`, `OrderModificationError` |
| `adjustOrderLine` | `orderLineId`, `quantity` | `Order` | same union as above |
| `removeOrderLine` | `orderLineId` | `Order` | `OrderModificationError` |
| `removeAllOrderLines` | none | `Order` | `OrderModificationError` |

The canonical pattern is to switch over the sealed union and extract the `Order` only in the success branch. The test suite confirms that `addItemToOrder` sends both variables and decodes the `Order` variant, carrying the returned order id through the union.

```dart
final result = await vendure.order.addItemToOrder(
  productVariantId: 'v-1',
  quantity: 2,
);

switch (result) {
  case Order(:final id):
    // Success: refresh the cart with this order.
  case InsufficientStockError(:final quantityAvailable):
    // Show how many units are actually available.
  case NegativeQuantityError():
    // Reject negative quantities in your UI.
  case OrderLimitError(:final maxItems):
    // Explain the cart limit.
  case OrderModificationError(:final message):
    // Surface the modification failure.
}
```

Sources: [order_operations.dart](lib/src/domain/operations/order_operations.dart#L9-L17), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L34-L46), [update_order_items_result.dart](lib/src/domain/entities/update_order_items_result/update_order_items_result.dart#L19-L172), [facade_suite_test.dart](test/facade_suite_test.dart#L134-L167)

## Step 3 — Set Shipping and Billing Addresses
Addresses are attached with `setOrderShippingAddress` and `setOrderBillingAddress`, both of which accept a `CreateAddressInput` and return `ActiveOrderResult`. That union has only two variants: `Order` on success and `NoActiveOrderError` when the session has no cart. This is the first place where the “no active order” concept appears as a typed error rather than a null query result.

A practical checkout sequence is to set the shipping address first, then the billing address, and to re-read the active order if you need the updated totals. Because both calls return the same union, you can write one helper that handles the success and error branches for either call.

```dart
Future<void> setAddresses(CreateAddressInput address) async {
  final shipping = await vendure.order.setOrderShippingAddress(input: address);
  if (shipping is NoActiveOrderError) {
    // The cart expired or was never created.
    return;
  }
  final billing = await vendure.order.setOrderBillingAddress(input: address);
  if (billing is NoActiveOrderError) {
    return;
  }
}
```

Sources: [order_operations.dart](lib/src/domain/operations/order_operations.dart#L19-L29), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L48-L72), [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L19-L48), [create_address_input.zorphy.dart](lib/src/domain/entities/create_address_input/create_address_input.zorphy.dart#L12-L20)

## Step 4 — Choose Shipping and Payment Methods
Before committing to a method, you can query the eligible options with `getShippingMethods()` and `getPaymentMethods()`. These return plain lists of quote objects (`ShippingMethodQuote` and `PaymentMethodQuote`) rather than unions, so they are straightforward to render as selectable rows. The selected shipping method is then applied with `setOrderShippingMethod`, which returns `SetOrderShippingMethodResult`.

That union includes `Order`, `IneligibleShippingMethodError`, `NoActiveOrderError`, and `OrderModificationError`. The presence of `IneligibleShippingMethodError` is the reason to re-check eligibility after the address is set: a method that was valid before the shipping address may no longer be valid. The repository shows that the shipping method id is sent as a list, with optional additional method ids.

| Method | Returns | Notes |
| --- | --- | --- |
| `getShippingMethods` | `List<ShippingMethodQuote>` | Eligible options for the current cart |
| `getPaymentMethods` | `List<PaymentMethodQuote>` | Eligible options for the current cart |
| `setOrderShippingMethod` | `SetOrderShippingMethodResult` | Success is an `Order`; failures are typed |

Sources: [order_operations.dart](lib/src/domain/operations/order_operations.dart#L45-L57), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L109-L129), [set_order_shipping_method_result.dart](lib/src/domain/entities/set_order_shipping_method_result/set_order_shipping_method_result.dart#L19-L67), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L241-L256)

## Step 5 — Add Payment and Transition to Completion
Payment is attached with `addPaymentToOrder`, which takes a `PaymentInput` and returns `AddPaymentToOrderResult`. This is the richest union on the page: it can succeed with an `Order`, or fail with `IneligiblePaymentMethodError`, `NoActiveOrderError`, `OrderPaymentStateError`, `OrderStateTransitionError`, `PaymentDeclinedError`, or `PaymentFailedError`. The final step is `transitionOrderToState`, which takes a target state string and returns `TransitionOrderToStateResult`, containing either `Order` or `OrderStateTransitionError`.

To know which states are legal right now, call `getNextOrderStates()`. It returns a `List<String>` and is the recommended way to drive a “Continue to payment” or “Place order” button without hardcoding state names. The test suite explicitly covers this list decoding, using `AddingPayment` and `ArrangingPayment` as sample next states.

```dart
final states = await vendure.order.getNextOrderStates();
final payment = await vendure.order.addPaymentToOrder(
  input: PaymentInput(methodId: 'pm-1', metadata: {'token': 'tok'}),
);

if (payment is Order) {
  final transitioned = await vendure.order.transitionOrderToState(
    state: states.last,
  );
  if (transitioned is OrderStateTransitionError) {
    // Show the transition error message.
  }
}
```

Sources: [order_operations.dart](lib/src/domain/operations/order_operations.dart#L35-L39), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L85-L96), [add_payment_to_order_result.dart](lib/src/domain/entities/add_payment_to_order_result/add_payment_to_order_result.dart#L19-L47), [transition_order_to_state_result.dart](lib/src/domain/entities/transition_order_to_state_result/transition_order_to_state_result.dart#L19-L37), [facade_suite_test.dart](test/facade_suite_test.dart#L169-L189)

## Checkout Sequence at a Glance
The following flowchart is the recommended order of operations for a beginner. It is a guide, not a hard requirement: the server enforces the real state machine, and `getNextOrderStates()` is the source of truth for what is allowed next.

```mermaid
flowchart LR
    A["getActiveOrder"] --> B["addItemToOrder / adjustOrderLine"]
    B --> C["setOrderShippingAddress"]
    C --> D["setOrderBillingAddress"]
    D --> E["getShippingMethods"]
    E --> F["setOrderShippingMethod"]
    F --> G["getPaymentMethods"]
    G --> H["addPaymentToOrder"]
    H --> I["getNextOrderStates"]
    I --> J["transitionOrderToState"]
```

## Reading and Handling Results Correctly
The single most important habit is to treat every mutation result as a sealed union and to switch on it exhaustively. The generated `fromJson` factories read a `runtimeType` key and dispatch to the matching variant; if the key is missing or unknown, they throw an `ArgumentError`. That means your UI should never assume an `Order` came back just because the call returned without throwing.

The table below maps each operation to its result union and the success variant to look for.

| Operation | Result union | Success variant |
| --- | --- | --- |
| `getActiveOrder` | `Order?` | non-null `Order` |
| `addItemToOrder` / `adjustOrderLine` | `UpdateOrderItemsResult` | `Order` |
| `removeOrderLine` / `removeAllOrderLines` | `RemoveOrderItemsResult` | `Order` |
| `setOrderShippingAddress` / `setOrderBillingAddress` | `ActiveOrderResult` | `Order` |
| `setOrderShippingMethod` | `SetOrderShippingMethodResult` | `Order` |
| `addPaymentToOrder` | `AddPaymentToOrderResult` | `Order` |
| `transitionOrderToState` | `TransitionOrderToStateResult` | `Order` |

Sources: [update_order_items_result.dart](lib/src/domain/entities/update_order_items_result/update_order_items_result.dart#L22-L40), [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L22-L31), [set_order_shipping_method_result.dart](lib/src/domain/entities/set_order_shipping_method_result/set_order_shipping_method_result.dart#L22-L37), [add_payment_to_order_result.dart](lib/src/domain/entities/add_payment_to_order_result/add_payment_to_order_result.dart#L22-L43), [transition_order_to_state_result.dart](lib/src/domain/entities/transition_order_to_state_result/transition_order_to_state_result.dart#L22-L33)

## Troubleshooting Common Cart and Checkout Failures
Use the table below to translate the most common typed errors into a concrete UI response. Each error variant carries a `message` field you can display, and some carry extra context such as `quantityAvailable`, `maxItems`, or `paymentErrorMessage`.

| Symptom | Variant to check | What it means | Suggested action |
| --- | --- | --- | --- |
| Cart is empty after a mutation | `NoActiveOrderError` | No active order for the session | Re-open a session or create a cart |
| Item cannot be added | `InsufficientStockError` | Not enough stock | Show `quantityAvailable` |
| Quantity rejected | `NegativeQuantityError` | Quantity must be positive | Validate input |
| Cart limit reached | `OrderLimitError` | Too many items | Show `maxItems` |
| Shipping method rejected | `IneligibleShippingMethodError` | Method not eligible | Re-query shipping methods |
| Payment method rejected | `IneligiblePaymentMethodError` | Method not eligible | Re-query payment methods |
| Payment declined | `PaymentDeclinedError` | Provider declined | Show `paymentErrorMessage` |
| State change rejected | `OrderStateTransitionError` | Illegal transition | Re-check `getNextOrderStates` |

Sources: [update_order_items_result.dart](lib/src/domain/entities/update_order_items_result/update_order_items_result.dart#L45-L76), [set_order_shipping_method_result.dart](lib/src/domain/entities/set_order_shipping_method_result/set_order_shipping_method_result.dart#L43-L67), [add_payment_to_order_result.dart](lib/src/domain/entities/add_payment_to_order_result/add_payment_to_order_result.dart#L49-L78), [transition_order_to_state_result.dart](lib/src/domain/entities/transition_order_to_state_result/transition_order_to_state_result.dart#L108-L128)

## Where to Go Next
Now that you can move a cart from empty to placed, continue with the catalog flow to learn how products, collections, facets, and search feed the product variant ids you pass to `addItemToOrder`: [Browsing the Catalog: Products, Collections, Facets, and Search](5-browsing-the-catalog-products-collections-facets-and-search). If you want to open the customer session that owns this cart, read [Opening a Customer Session: Native, Firebase, Custom, and API-Key Entry Points](3-opening-a-customer-session-native-firebase-custom-and-api-key-entry-points). To exercise this entire flow offline with scripted responses, see [Scripted Testing with the In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource). For the full mutation and state-transition detail behind the order group, continue to [Order Group: Mutations, State Transitions, and Typed Results](22-order-group-mutations-state-transitions-and-typed-results).