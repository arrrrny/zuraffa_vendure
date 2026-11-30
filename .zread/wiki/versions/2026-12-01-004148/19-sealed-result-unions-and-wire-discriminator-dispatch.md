Vendure's shop API expresses a large family of mutations as **GraphQL unions** rather than single object types: a call like `transitionOrderToState` may resolve to an `Order` on success or to one of several typed error objects on failure. This page documents how the generated Dart domain model mirrors that GraphQL union as a **sealed class hierarchy**, and how the transport layer bridges the gap between the wire's `__typename` discriminator and the sealed hierarchy's `runtimeType` dispatch key. The scope is the union *shape*, the *normalization* that feeds it, and the *exhaustive* consumption it enables — not the individual entity fields (covered in [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest)) nor the enum coercion that runs alongside it (covered in [Enum Wire Fidelity and Value Normalization](20-enum-wire-fidelity-and-value-normalization)).

## The Sealed Union as a Closed Result Algebra

Every mutation result union is declared as a Dart `sealed class` with a **private redirecting constructor** and a single abstract `fromJson` factory that reads a discriminator key. The `sealed` modifier plus the private constructor `._()` makes the hierarchy *closed*: no type outside the declaring library can extend the base, so the compiler can prove the set of variants is finite and known. The base class carries no fields of its own — it is a pure algebraic tag — and declares `Map<String, dynamic> toJson();` as an abstract contract that each concrete variant must satisfy. `ActiveOrderResult` is the canonical two-variant example, pairing the success payload `Order` with the failure payload `NoActiveOrderError`.

```dart
sealed class ActiveOrderResult {
  const ActiveOrderResult._();
  factory ActiveOrderResult.fromJson(Map<String, dynamic> json) {
    final runtimeType = json['runtimeType'] as String?;
    switch (runtimeType) {
      case 'noActiveOrderError': return NoActiveOrderError.fromJson(json);
      case 'order':              return Order.fromJson(json);
      default: throw ArgumentError('Unknown ActiveOrderResult variant: $runtimeType');
    }
  }
  Map<String, dynamic> toJson();
}
```

Sources: [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L19-L35)

The barrel file counts exactly this population: **eighteen** mutation result unions plus the standalone `SearchResultPrice` value union, each exported with a `show` clause that re-exports only the base type. The count is a structural invariant of the port, not an approximation — the header comment enumerates them explicitly and the export list at the foot of the barrel pins each one.

Sources: [exports.dart](lib/src/domain/entities/exports.dart#L1-L11), [exports.dart](lib/src/domain/entities/exports.dart#L203-L238)

The following table contrasts the union cardinalities across representative result types, illustrating that the sealed pattern scales from a two-variant value union to a five-variant order-mutation union without any change in mechanism.

| Union | Variants | Discriminator values | Source |
|-------|----------|----------------------|--------|
| `SearchResultPrice` | 2 | `priceRange`, `singlePrice` | [search_result_price.dart](lib/src/domain/entities/search_result_price/search_result_price.dart#L9-L25) |
| `ActiveOrderResult` | 2 | `order`, `noActiveOrderError` | [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L22-L32) |
| `AuthenticationResult` | 3 | `currentUser`, `invalidCredentialsError`, `notVerifiedError` | [authentication_result.dart](lib/src/domain/entities/authentication_result/authentication_result.dart#L11-L25) |
| `TransitionOrderToStateResult` | 2 | `order`, `orderStateTransitionError` | [transition_order_to_state_result.dart](lib/src/domain/entities/transition_order_to_state_result/transition_order_to_state_result.dart#L22-L34) |
| `SetOrderShippingMethodResult` | 4 | `ineligibleShippingMethodError`, `noActiveOrderError`, `order`, `orderModificationError` | [set_order_shipping_method_result.dart](lib/src/domain/entities/set_order_shipping_method_result/set_order_shipping_method_result.dart#L22-L38) |
| `UpdateOrderItemsResult` | 5 | `insufficientStockError`, `negativeQuantityError`, `order`, `orderLimitError`, `orderModificationError` | [update_order_items_result.dart](lib/src/domain/entities/update_order_items_result/update_order_items_result.dart#L22-L40) |

## Anatomy of a Variant

Each concrete variant is a `@JsonSerializable(explicitToJson: true)` class that `extends` the sealed base and forwards its generated `fromJson`/`toJson` to the `part`-file helpers. The variant constructor chains to the base's private constructor via `super._()`, which is what keeps the hierarchy closed while still allowing the concrete type to hold real fields. The `Order` variant is the richest, aggregating nested entities such as `OrderAddress`, `OrderLine`, `Payment`, and `HistoryEntryList`, all decoded by the generated `_$OrderFromJson` helper. Error variants are deliberately narrow: `NoActiveOrderError` carries only `errorCode` and `message`, while `OrderStateTransitionError` widens to include `fromState`, `toState`, and `transitionError` to describe the rejected transition.

```dart
@JsonSerializable(explicitToJson: true)
class NoActiveOrderError extends ActiveOrderResult {
  ErrorCode? errorCode;
  String? message;
  NoActiveOrderError({this.errorCode, this.message}) : super._();
  factory NoActiveOrderError.fromJson(Map<String, dynamic> json) => _$NoActiveOrderErrorFromJson(json);
  @override Map<String, dynamic> toJson() => _$NoActiveOrderErrorToJson(this);
}
```

Sources: [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L37-L48), [transition_order_to_state_result.dart](lib/src/domain/entities/transition_order_to_state_result/transition_order_to_state_result.dart#L108-L128)

A subtle but consequential property of this generation strategy is that the **same logical entity is re-declared inside every union that references it**. `Order` exists as a distinct class in `active_order_result.dart`, again in `transition_order_to_state_result.dart`, again in `set_order_shipping_method_result.dart`, and again in `update_order_items_result.dart`. These are separate, structurally identical classes scoped to their own libraries — a design inherited verbatim from the source SDK, where each union file declared its own variant set. The consequence for the barrel is addressed in a dedicated section below.

Sources: [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L50-L117), [update_order_items_result.dart](lib/src/domain/entities/update_order_items_result/update_order_items_result.dart#L78-L145)

## The Wire Discriminator: `__typename` → `runtimeType`

The sealed `fromJson` factories dispatch on a key named `runtimeType`, but GraphQL does not emit such a field — it emits `__typename`. The bridge between the two is `VendureUtils.normalizeGraphQLData`, which walks the response tree and, whenever it encounters a `__typename` key, **rewrites it to `runtimeType` with the first character lower-cased**. Thus the wire value `"Order"` becomes `runtimeType: "order"` and `"NoActiveOrderError"` becomes `runtimeType: "noActiveOrderError"`, matching the lower-camel case labels in the `switch`. This single normalization pass is the linchpin of the entire dispatch mechanism; without it, every union decode would fall through to the `default` arm and throw.

```dart
if (key == '__typename') {
  normalizedData['runtimeType'] =
      value.toString()[0].toLowerCase() + value.toString().substring(1);
  continue;
}
```

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L143-L147)

The normalization is recursive: nested objects and lists are walked so that a `__typename` at any depth — an `Order` nested inside an `InsufficientStockError.order`, for instance — is converted to `runtimeType` before the generated decoders run. The same function optionally coerces enum strings, but the datasource always invokes it with `convertEnums: false` on the response path, because the generated `.g.dart` enum maps already expect raw GraphQL enum values; the `__typename` rewrite runs unconditionally regardless of that flag.

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L127-L194), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L473-L481)

The diagram below situates the discriminator rewrite within the response pipeline shared by both the GraphQL and in-memory datasources.

```mermaid
flowchart LR
    A["GraphQL / scripted response"] --> B["Envelope extraction<br/>data[expectedDataType]"]
    B --> C["normalizeGraphQLData<br/>__typename → runtimeType"]
    C --> D["fromJson(json)<br/>sealed factory switch"]
    D --> E{"runtimeType"}
    E -->|order| F["Order.fromJson"]
    E -->|error variant| G["ErrorX.fromJson"]
    E -->|unknown| H["throw ArgumentError"]
```

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L322-L354), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L127-L135)

## Dispatch: The `fromJson` Switch and Its Default Arm

The dispatch itself is a plain `switch` over the nullable `runtimeType` string. Each `case` names a lower-camel discriminator and returns the corresponding variant's generated `fromJson`; the `default` arm throws an `ArgumentError` that names the union and the offending discriminator value. This default is not dead code — it is the fail-fast guard that converts an unrecognized or missing `__typename` (for example, a schema drift where the server renames a variant) into an immediate, diagnosable exception rather than a silent null. Because the switch is over a `String?`, a payload that never carried a `__typename` (so `runtimeType` is `null`) also lands in `default` and throws with `Unknown ... variant: null`.

Sources: [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L22-L32), [set_order_shipping_method_result.dart](lib/src/domain/entities/set_order_shipping_method_result/set_order_shipping_method_result.dart#L22-L38)

The repository layer is what wires a specific union's `fromJson` to a specific operation. Each data-repository method calls `mutate<T>` (or `query<T>`), passing the union's static `fromJson` as the `fromJson:` argument and the root field name as `expectedDataType:`. The generic parameter `T` is the sealed base, so the call site is statically typed to the union even though the concrete variant is only known at runtime. `transitionOrderToState`, for example, binds `TransitionOrderToStateResult.fromJson` to the `transitionOrderToState` root field.

Sources: [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L215-L224), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L39-L45)

## End-to-End Flow

The union's correctness depends on the query document requesting `__typename` for every variant, the transport normalizing it, and the sealed factory consuming it. The mutation document uses GraphQL **inline fragments** (`... on Order`, `... on OrderStateTransitionError`) so the server returns only the fields relevant to whichever variant actually resolved, and each fragment's selection set includes `__typename` (directly or via a shared fragment). The sequence diagram traces one `transitionOrderToState` call from document to typed variant.

```mermaid
sequenceDiagram
    participant App
    participant Repo as DataOrderRepository
    participant DS as GraphQLVendureDataSource
    participant Utils as VendureUtils
    participant Union as TransitionOrderToStateResult

    App->>Repo: transitionOrderToState(state)
    Repo->>DS: mutate<T>(doc, fromJson, expectedDataType)
    DS->>DS: execute + extract data[transitionOrderToState]
    DS->>Utils: normalizeGraphQLData(__typename→runtimeType)
    Utils-->>DS: map with runtimeType
    DS->>Union: fromJson(normalized)
    Union->>Union: switch(runtimeType)
    Union-->>DS: Order or OrderStateTransitionError
    DS-->>Repo: T (sealed base)
    Repo-->>App: TransitionOrderToStateResult
```

Sources: [transition_order_to_state_mutation.dart](lib/src/mutations/transition_order_to_state_mutation.dart#L3-L21), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L447-L482), [order_operations.dart](lib/src/domain/operations/order_operations.dart#L91-L95)

The operation-group and use-case layers are deliberately transparent to the union: `OrderOperations.transitionOrderToState` and `TransitionOrderToStateUseCase.execute` both simply forward the sealed base returned by the repository without inspecting the variant. This keeps the discriminated-union decision at the edges — the transport decodes it, and the application code that ultimately consumes the result performs the exhaustive `switch`.

Sources: [order_operations.dart](lib/src/domain/operations/order_operations.dart#L91-L95), [transition_order_to_state_usecase.dart](lib/src/domain/usecases/order/transition_order_to_state_usecase.dart#L12-L26)

## Naming Collisions and the Barrel Strategy

Because `Order`, `NoActiveOrderError`, and other variant names are re-declared per union, a naive barrel export would produce dozens of ambiguous re-exports of the same identifier. The barrel resolves this with a two-part policy: the **standalone** entity files (e.g. `order/order.dart`) are exported normally and win the bare name, while each **union file** is exported with a `show` clause that re-exports *only the sealed base type*, hiding its duplicate variant classes. The header comment states the intent directly — the barrel exposes each name once, from the standalone entity, and the union base type from the union file.

```dart
export 'order/order.dart';                                             // bare Order wins
export 'active_order_result/active_order_result.dart' show ActiveOrderResult;      // variants hidden
export 'transition_order_to_state_result/transition_order_to_state_result.dart'
    show TransitionOrderToStateResult;
```

Sources: [exports.dart](lib/src/domain/entities/exports.dart#L5-L11), [exports.dart](lib/src/domain/entities/exports.dart#L105-L105), [exports.dart](lib/src/domain/entities/exports.dart#L204-L230)

The practical effect is that application code referring to `Order` gets the standalone entity, while the sealed unions remain usable as types (`ActiveOrderResult`, `TransitionOrderToStateResult`) for `switch` matching. The variant classes are still reachable *within* their defining library and through the union's own `fromJson`, but they do not pollute the global namespace.

Sources: [exports.dart](lib/src/domain/entities/exports.dart#L203-L238)

## Consuming the Union: Exhaustive Pattern Matching

The payoff of `sealed` is compile-time exhaustiveness. When application code switches over a sealed union's variants, the Dart analyzer verifies that every case is handled, so adding a new variant to the union (and regenerating) surfaces as a compile error at each consumer rather than a runtime gap. A consumer distinguishes success from failure by matching the concrete variant type — `Order` for the happy path, the error variants for each documented failure — and can then read variant-specific fields such as `OrderStateTransitionError.fromState` and `toState` without casting. This is the direct benefit of the closed hierarchy established by the private constructor.

Sources: [transition_order_to_state_result.dart](lib/src/domain/entities/transition_order_to_state_result/transition_order_to_state_result.dart#L19-L37), [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L19-L35)

## Verification

The wire-dispatch linchpin is pinned by a dedicated datasource test, **G9**, which feeds a scripted mutation response whose `addItemToOrder` carries `__typename: "Order"` and asserts that `mutate<UpdateOrderItemsResult>` returns an `UpdateOrderItemsResult` whose `id` is decoded — proving that `__typename` was normalized to `runtimeType` and the sealed factory dispatched to the `Order` variant before the union decode. The test's own comment names the mechanism: the server sends `__typename`, the hand-written sealed unions dispatch on `runtimeType`, and the adapter's normalization bridges the two.

Sources: [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L545-L567)

A companion test, **G10**, locks the related edge case where the server answers with only `__typename` and no `authenticate` key: `mutateWithHeaders<AuthenticationResult>` must return null data plus headers rather than throwing, ensuring the auth seam's header-borne token flow is not broken by the union machinery.

Sources: [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L569-L590)

## Where to Go Next

Having established how sealed unions and the `__typename → runtimeType` discriminator work, continue to [Enum Wire Fidelity and Value Normalization](20-enum-wire-fidelity-and-value-normalization) for the parallel normalization that coerces GraphQL enum tokens into Dart enum constants, then to [Custom Fields, Filter/Sort Options, and Paginated Shapes](21-custom-fields-filter-sort-options-and-paginated-shapes) for the remaining structural patterns of the generated model. To see these unions exercised through concrete flows, read [Order Group: Mutations, State Transitions, and Typed Results](22-order-group-mutations-state-transitions-and-typed-results) and [Auth Group: Header-Borne Tokens, Refresh, and Credential Classification](23-auth-group-header-borne-tokens-refresh-and-credential-classification). For the transport-side context that produces the normalized map, see [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution).