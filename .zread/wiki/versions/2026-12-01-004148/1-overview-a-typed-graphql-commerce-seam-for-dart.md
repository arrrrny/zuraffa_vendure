This page is your map of the `vendure` package — what it is, the shape it takes, and the order in which to read the rest of this wiki. It is written for developers who are new to the package, so it stays at the level of *orientation*: one facade, one outbound port, two interchangeable adapters, and six operation groups that turn a Vendure shop-api into typed Dart calls. Everything here is verified against the source; deeper mechanics live on their own pages, linked at the end.

Sources: [README.md](README.md#L14-L26), [pubspec.yaml](pubspec.yaml#L1-L23)

## What This Package Is

`vendure` is a **typed Dart and Flutter SDK for Vendure GraphQL APIs** — a headless commerce backend. Instead of hand-writing GraphQL documents and parsing raw JSON for every shop operation, you call methods like `vendure.order.getActiveOrder()` and receive a real Dart object (`Order?`). The package describes itself as "the GraphQL commerce seam for the Zuraffa ecosystem": it authenticates, manages orders, browses the catalog, manages customers, inspects the system, and runs custom operations against a Vendure `shop-api` endpoint. It is a **pure-Dart package** with no Flutter dependency, so it runs on servers, in tests, and in Flutter apps alike.

Sources: [pubspec.yaml](pubspec.yaml#L1-L14), [README.md](README.md#L14-L19), [README.md](README.md#L232-L233)

This is a **reimplementation** of a published `vendure` Flutter SDK onto the Zuraffa clean-architecture stack. The public name stays `vendure` (the name consumers already depend on) while the internals are rebuilt around a port/adapter idiom: one outbound seam, a pure-Dart in-memory adapter for tests, a GraphQL adapter for the device, 179 schema entities generated as `zorphy` types, and 18 GraphQL mutation unions written as sealed classes dispatched on the wire's `runtimeType` key.

Sources: [README.md](README.md#L16-L26), [specs/001-vendure-zuraffa-rewrite/spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L9-L22)

## The Big Picture: One Facade, One Port, Two Adapters

The whole package is organized around a single idea: **every commerce call flows through one typed seam**. To read the diagram below, first hold three roles in mind. The **facade** (`Vendure`) is the only object you touch — it holds your endpoint and session context and exposes six operation groups. The **port** (`VendureDataSource`) is a single interface that says "send this GraphQL document, decode this typed result" — it knows nothing about HTTP. The two **adapters** implement that port: `GraphQLVendureDataSource` speaks real HTTP to a shop-api, and `InMemoryVendureDataSource` returns scripted payloads with no network at all. Because the repositories depend on the *port*, swapping the real adapter for the in-memory one is the only change needed to test offline.

```mermaid
flowchart TD
    App["Your Dart / Flutter app"] --> Facade["Vendure (facade)\nendpoint · languageCode · channelToken · token"]
    Facade --> Groups["Six operation groups\norder · auth · catalog · customer · system · custom"]
    Groups --> Repos["Repositories\nData{Order,Catalog,Customer,System,Auth}Repository"]
    Repos --> Port["VendureDataSource (port)\none error path: VendureDataSourceException"]
    Port --> GraphQL["GraphQLVendureDataSource\nHttpLink → AuthLink chain · noCache · retry"]
    Port --> InMemory["InMemoryVendureDataSource\nscripted payloads · request recording"]
    GraphQL --> ShopApi[("Vendure shop-api")]
    Facade --> Token["TokenManager\nsession token + refresh closure"]
```

The facade wires this stack together **once** at initialization: it builds the datasource, the five repositories, and the six operation groups, then holds them behind static runtime setters so you can re-route the session mid-flight. The construction is a fleet composition-root pattern — the same stack is also registerable onto `get_it` as lazy singletons for apps that prefer service location.

Sources: [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L35-L78), [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L375-L441), [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L672-L712)

## The Six Operation Groups

The facade exposes exactly six groups, and each is a **thin, typed seam**: it builds a GraphQL document, sends it through the port, and decodes the resulting entity. The table below summarizes what each group is for and the flavor of calls it carries. The `custom` group is deliberately different — it is the raw escape hatch that shares the same datasource, error path, and retry policy as everything else.

| Group | Responsibility | Example calls |
|-------|----------------|---------------|
| `order` | Cart, checkout, and order state | `getActiveOrder`, `addItemToOrder`, `applyCouponCode`, `transitionOrderToState` |
| `auth` | Session and credentials | `authenticate`, `getToken`, `logout`, `registerCustomerAccount` |
| `catalog` | Browsing and search | `getCollections`, `getCollectionBySlug`, `getProducts`, `searchCatalog` |
| `customer` | Active customer and profile | `getActiveCustomer`, `getCurrentUser`, `getActiveChannel`, `updateCustomer` |
| `system` | Reference data | `getAvailableCountries`, `getFacets` |
| `custom` | Raw GraphQL documents | `query`, `mutate`, `queryListPaginated`, `extractResponseHeaders` |

Sources: [README.md](README.md#L98-L157), [lib/src/domain/operations/order_operations.dart](lib/src/domain/operations/order_operations.dart#L4-L112), [lib/src/domain/operations/custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L54-L143)

The `order` group is representative of how the layering works end to end. Its methods are one-line delegations to a repository, and the repository is where the GraphQL document, the variables, the decoder, and the `expectedDataType` key are all specified together. That `expectedDataType` names the field inside Vendure's response envelope (`{data: {<expectedDataType>: …}}`) that the adapter extracts and decodes.

Sources: [lib/src/domain/operations/order_operations.dart](lib/src/domain/operations/order_operations.dart#L9-L17), [lib/src/data/repositories/data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L34-L83)

## How a Single Call Flows

Following one call from top to bottom makes the layering concrete. When you call `vendure.order.addItemToOrder(...)`, the operation group forwards to `DataOrderRepository`, which invokes `dataSource.mutate<UpdateOrderItemsResult>(...)` with the mutation document, the variables, `UpdateOrderItemsResult.fromJson`, and `expectedDataType: 'addItemToOrder'`. The adapter performs the HTTP round-trip, unwraps the response envelope, normalizes the wire data, and hands the JSON to the decoder — returning a typed result union. Nothing raw ever escapes the port.

Sources: [lib/src/data/repositories/data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L34-L46), [lib/src/domain/datasources/vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L39)

The `auth` group carries one extra wrinkle worth knowing early: the Vendure **session token rides an HTTP response header** (`vendure-auth-token`), not the response body. So `getToken` and `getTokenFirebase` go through the port's `mutateWithHeaders` method, which returns both the decoded data and the response headers, and the auth repository persists the captured token. This is why the port has a dedicated header-aware method rather than only `query`/`mutate`.

Sources: [lib/src/domain/datasources/vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L67-L76), [lib/src/data/repositories/data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L21-L56)

## Project Structure at a Glance

The repository is a textbook layered layout. The `lib/src` tree separates the **domain** (contracts and generated entities) from the **data** layer (adapter implementations), with the operation documents, fragments, and subscriptions each in their own top-level folder. The annotated tree below shows where each concern lives — use it as a physical index to the concepts above.

```
lib/
├── vendure.dart                     # public barrel — the entire export surface
├── graphql.dart                     # transport entrypoint (re-exports graphql_plus)
└── src/
    ├── vendure/                     # facade, TokenManager, context utils
    │   └── vendure.dart             # Vendure facade + get_it registration
    ├── domain/                      # contracts + generated vocabulary
    │   ├── datasources/             # VendureDataSource (the port) + exception
    │   ├── repositories/            # repository interfaces
    │   ├── operations/              # the six operation groups
    │   ├── usecases/                # auth/catalog/customer/order/system use cases
    │   └── entities/                # 179 zorphy entities + enums + sealed unions
    ├── data/                        # adapter + repository implementations
    │   ├── datasources/
    │   │   ├── graphql/             # GraphQLVendureDataSource (device)
    │   │   ├── in_memory/           # InMemoryVendureDataSource (tests/dev)
    │   │   └── local/               # token local datasource
    │   └── repositories/            # Data*Repository (anchored-port impls)
    ├── fragments/                   # reusable GraphQL fragment documents
    ├── mutations/                   # 29 mutation documents
    ├── queries/                     # 17 query documents
    └── subscriptions/               # activeCustomerStream subscription
```

Sources: [lib/vendure.dart](lib/vendure.dart#L17-L38), [lib/graphql.dart](lib/graphql.dart#L1-L19), [get_dir_structure](lib/src)

## Four Design Principles to Carry Forward

A handful of invariants recur across the codebase, and knowing them up front prevents most confusion later. First, **one error path**: transport failures, GraphQL errors, and malformed payloads all resolve to a single `VendureDataSourceException` (or a subtype), so callers own one error type. Second, **the entities are generated, not written** — the 179 schema entities are `zorphy` types under `domain/entities/`, and the generator output is never hand-edited.

Sources: [lib/src/domain/datasources/vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L90-L140), [specs/001-vendure-zuraffa-rewrite/spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L100-L106)

Third, **wire dispatch is normalized**: the server's `__typename` is rewritten to `runtimeType` before the sealed result unions decode, so a mutation result like `ActiveOrderResult` resolves to the correct variant (`Order` or `NoActiveOrderError`) on both adapters. Fourth, **offline testability is a first-class goal**: the in-memory adapter records every request (document, variables, headers) and returns scripted payloads, so the entire suite asserts in pure Dart with no server and no network.

Sources: [lib/src/domain/entities/active_order_result/active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L19-L35), [lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L22-L54)

The entity layer illustrates the generated-not-written principle. A concrete entity like `Order` is declared as an abstract `@Zorphy(generateJson: true)` class with typed getters, and the generator produces the `.zorphy.dart` and `.g.dart` files that implement JSON round-tripping. A result union like `ActiveOrderResult` is a `sealed class` whose `fromJson` switches on `runtimeType` to construct the matching variant.

Sources: [lib/src/domain/entities/order/order.dart](lib/src/domain/entities/order/order.dart#L20-L54), [lib/src/domain/entities/active_order_result/active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L19-L35)

## Where to Go Next

The catalog is sequenced so each page builds on the last. Start by getting the package installed and making your first call, then follow the commerce flows in the order a real shopper would, and only then descend into the architecture and transport internals.

1. [Quick Start: Install, Initialize, and Make Your First Call](2-quick-start-install-initialize-and-make-your-first-call) — install the package, pick an initializer, and run one operation.
2. [Opening a Customer Session: Native, Firebase, Custom, and API-Key Entry Points](3-opening-a-customer-session-native-firebase-custom-and-api-key-entry-points) — the five initializers in depth.
3. [Cart to Checkout: Active Order, Items, Addresses, Shipping, Payment](4-cart-to-checkout-active-order-items-addresses-shipping-payment) — the `order` group end to end.
4. [Browsing the Catalog: Products, Collections, Facets, and Search](5-browsing-the-catalog-products-collections-facets-and-search) — the `catalog` and `system` groups.
5. [Scripted Testing with the In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource) — write offline tests against the in-memory adapter.
6. [Layered Structure: Facade, Use Cases, Repositories, Ports, Adapters](10-layered-structure-facade-use-cases-repositories-ports-adapters) — the architecture behind the diagram above.

When you are ready to go deeper, the **Deep Dive** section covers the facade object, the outbound port and its two adapters, transport mechanics (request assembly, response extraction, the unified failure surface), the generated domain model, and each operation group in depth.