This page dissects the vertical architecture of `vendure` — how a single typed call such as `vendure.order.addItemToOrder(...)` descends through six cooperating layers before a single byte reaches the network. The package is a textbook **ports-and-adapters** (hexagonal) build wrapped in a **facade**: one public object, `Vendure`, fronts a stack whose inner layers know nothing about HTTP, and whose outer layer knows nothing about GraphQL documents. Understanding this seam is the prerequisite for every other Deep Dive page, because each subsequent page zooms into exactly one band of the diagram introduced here.

The architectural intent is stated in the specification's *Layer Contracts*: `domain/entities` holds generated types with no logic, `domain/ports` holds the send/decode contract, `data` holds the swappable adapters, and the facade re-exports the whole surface. The paragraphs below trace that contract into concrete files.

Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L228-L254), [vendure.dart](lib/vendure.dart#L17-L38)

## The Dependency Rule

The organizing principle is the **dependency rule**: source-code dependencies point *inward*, from the volatile transport toward the stable domain contracts. The `Vendure` facade sits at the outermost ring and depends on everything; the domain repositories and use cases sit at the center and depend on nothing concrete; the `VendureDataSource` port is the boundary the inner layers call across; and the GraphQL and in-memory adapters live outside that boundary, plugged in at construction time. Because the inner layers reference only the abstract port, the transport can be swapped — HTTP on a device, pure Dart in a test — without touching a single repository.

```mermaid
graph TD
    subgraph OUTER["Outer ring — composition + public surface"]
        FACADE["Vendure facade<br/>lib/src/vendure/vendure.dart"]
        OPS["Operation groups<br/>auth · order · catalog · customer · system · custom"]
    end
    subgraph INNER["Inner ring — stable domain (no I/O)"]
        UC["Use cases<br/>UseCase&lt;Result, Params&gt;"]
        REPO["Repository contracts<br/>abstract OrderRepository, AuthRepository, …"]
        ENT["Entities + sealed result unions"]
    end
    subgraph EDGE["Boundary"]
        PORT["VendureDataSource port<br/>+ TokenLocalDataSource"]
    end
    subgraph ADAPTERS["Pluggable adapters (data layer)"]
        GQL["GraphQLVendureDataSource<br/>real HTTP transport"]
        MEM["InMemoryVendureDataSource<br/>test / dev"]
        TOK["TokenLocalDataSource<br/>wraps TokenManager"]
    end

    FACADE --> OPS
    OPS --> UC
    UC --> REPO
    OPS --> REPO
    REPO --> PORT
    REPO -.uses.-> ENT
    GQL -.implements.-> PORT
    MEM -.implements.-> PORT
    TOK -.adapts.-> REPO
    FACADE -.wires at init.-> GQL
    FACADE -.wires at init.-> MEM
```

The dependency direction is the whole point: the arrows of *control flow* run outward (facade → operations → use case → repository → port → adapter), but the arrows of *source dependency* run inward (adapter → port ← repository). This inversion is what makes the domain testable in isolation, and it is why the test suite never opens a socket. The table below fixes the vocabulary each layer owns.

| Layer | Lives in | Owns | Depends on |
|-------|----------|------|------------|
| Facade | `src/vendure/` | Singleton lifecycle, initializers, runtime setters | All inner layers |
| Operation groups | `src/domain/operations/` | The typed commerce vocabulary (methods) | Use cases + repositories |
| Use cases | `src/domain/usecases/` | `UseCase<Result, Params>` orchestration | Repository contracts |
| Repository contracts | `src/domain/repositories/` | Abstract method signatures | Entities + the port |
| Repository impls | `src/data/repositories/` | Document build + port call | The port + mutation/query docs |
| Port | `src/domain/datasources/` | `send(document,…) → decoded T` | — (pure contract) |
| Adapters | `src/data/datasources/` | HTTP transport / in-memory script | The port |

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L88), [order_repository.dart](lib/src/domain/repositories/order_repository.dart#L8-L65)

## The Facade: Composition Root and Public Surface

`Vendure` is simultaneously the package's **public façade** and its **composition root** — the one place that is allowed to know every concrete class. Its private constructor, `Vendure._internal`, receives the fully built stack (a `VendureDataSource` plus the five repository contracts) and immediately materializes the six operation groups as `late final` fields, so the groups are constructed once and bound to their repositories for the life of the singleton. No other file in the package imports the GraphQL adapter, the in-memory adapter, and all five data repositories together; that fan-in is deliberately concentrated here.

The facade's static `_instance` and the `instance` getter enforce a single initialized object, and the `destroy()` setter pair tears it down by nulling `_instance`. The runtime fields (`_token`, `_languageCode`, `_channelToken`, `_apiKey`) are private and mutated only through the static setters, which is why the file suppresses `prefer_initializing_formals` — an initializing formal would rename the public API. The facade is the outer ring made concrete; everything below it is replaceable.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L44-L98), [vendure.dart](lib/src/vendure/vendure.dart#L499-L575)

## Operation Groups: The Use-Case Surface

The six operation groups are the **methods** the caller actually invokes — `auth`, `order`, `catalog`, `customer`, `system`, and `custom`. They are thin, typed seams: each public method mirrors a repository method one-for-one, and the group's constructor takes exactly one repository. `OrderOperations`, for instance, holds a single `OrderRepository` and forwards `addItemToOrder` straight through, argument for argument. This one-to-one mirroring is a contract, not an accident — the domain repository's doc comment states that "each method mirrors a public method on `OrderOperations`."

Two groups deviate from the pure passthrough in instructive ways. `AuthOperations` is the only group that routes through the **use-case layer**: each method instantiates a `UseCase`, invokes it, and `fold`s the returned zuraffa `Result` — success yields the value, failure rethrows the underlying cause, preserving the facade's single `Future<T>` error surface. `CustomOperations` is the escape hatch that bypasses repositories entirely and rides the port directly, exposing `mutate`/`query`/`queryList` over raw documents plus the header-extraction helper. `CustomerOperations` accepts an optional stream-provider callback so the live `activeCustomerStream` can be injected by the facade rather than constructed by the group.

Sources: [order_operations.dart](lib/src/domain/operations/order_operations.dart#L4-L17), [auth_operations.dart](lib/src/domain/operations/auth_operations.dart#L30-L46), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L61-L91), [customer_operations.dart](lib/src/domain/operations/customer_operations.dart#L11-L63)

## Use Cases: The Clean-Architecture Core

The use-case layer is the smallest and most disciplined ring: a directory of `UseCase<Result, Params>` classes, one per operation that needs orchestration, each extending zuraffa's base and overriding `execute(params, cancelToken)`. `AddItemToOrderUseCase` takes an `OrderRepository`, wraps its inputs in an `AddItemToOrderParams` value object, and delegates — the use case adds a cancellation token and a `Result` envelope around a call the repository already knows how to make. `GetTokenUseCase` follows the identical shape for the auth seam.

In practice the use-case layer is **densely populated for auth** (fourteen use cases covering authenticate, login, logout, token extraction, and account lifecycle) and **lightly populated elsewhere** (order has four, catalog three, customer two, system two). The non-auth groups call their repositories directly rather than through a use case, so the layer is present as a first-class architectural tier but is exercised most heavily where orchestration and the `Result` type add value. This asymmetry is intentional: the use case is the seam that would host cross-repository coordination, and auth is where that need is greatest.

Sources: [add_item_to_order_usecase.dart](lib/src/domain/usecases/order/add_item_to_order_usecase.dart#L16-L32), [get_token_usecase.dart](lib/src/domain/usecases/auth/get_token_usecase.dart#L18-L31)

## Repositories: Domain Contracts and Data Implementations

The repository tier is split across the dependency boundary by design. On the inner side, **abstract contracts** (`OrderRepository`, `AuthRepository`, `CatalogRepository`, `CustomerRepository`, `SystemRepository`) declare the method signatures in terms of entities and inputs — no I/O, no transport vocabulary. `AuthRepository` even documents its two Vendure-specific quirks (credential-error classification and header-borne token extraction) as part of the contract, so an alternate implementation would have to honor them.

On the outer side, **data implementations** (`DataOrderRepository`, `DataAuthRepository`, …) satisfy those contracts by doing the concrete work: importing the generated mutation/query document constants, assembling the `variables` map, selecting a `fromJson` decoder, naming the `expectedDataType` root field, and calling the port. `DataOrderRepository.addItemToOrder` is the canonical shape — it hands `addItemToOrderMutation` plus `{'productVariantId', 'quantity'}` to `_dataSource.mutate`, decoding into `UpdateOrderItemsResult`. `DataAuthRepository` layers two behaviors on top: it wraps the port call in a `try/catch` that rethrows classified credential errors, and its `getToken` uses `mutateWithHeaders` to read the session token out of the `vendure-auth-token` response header and persist it through the token local datasource. The repository is where "build a document, send it, decode the entity" becomes literal code.

Sources: [auth_repository.dart](lib/src/domain/repositories/auth_repository.dart#L9-L110), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L29-L46), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L30-L56), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L221-L239)

## Ports and Adapters: The Hexagonal Seam

The **port** is `VendureDataSource`, an abstract interface with a deliberately narrow surface: `query`, `mutate`, `queryList`, `mutateWithHeaders`, and `subscribe`, each taking a document, variables, headers, an optional `fromJson`, and a nullable `expectedDataType`, and each returning a decoded `T`. Its single error type, `VendureDataSourceException`, collapses every transport failure, GraphQL error, and malformed payload into one path, optionally carrying HTTP status, content-type, and a capped body excerpt. A secondary port, `VendureRawDataSource`, adds `executeRaw` for callers that want the untyped payload; `TokenLocalDataSource` is the local-persistence port that wraps a `TokenManager`.

The **adapters** are the swappable implementations of that port. `GraphQLVendureDataSource` is the real driver: it builds the `graphql_plus` link chain from an immutable `VendureContext` (HttpLink → AuthLink(apiKey) → AuthLink(channelToken) → App Check), enforces no-cache policies, and funnels every outcome into `VendureDataSourceException`. `InMemoryVendureDataSource` is the pure-Dart double: a `script` map keyed by operation name returns canned payloads, an optional `error` forces the failure path, and a `requests` list records every outbound document so tests assert the exact request without a server. Because both implement the same port, the repositories are provably transport-agnostic.

| Adapter | File | Role | Selected by |
|---------|------|--------------|-------------|
| `GraphQLVendureDataSource` | `data/datasources/graphql/` | Real HTTP transport over the shop-api | All production initializers |
| `InMemoryVendureDataSource` | `data/datasources/in_memory/` | Scripted pure-Dart double | `Vendure.forTesting` / test DI |
| `TokenLocalDataSource` | `data/datasources/local/` | Token persistence seam | Auth stack construction |

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L88), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L100-L172), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L119-L169), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L31-L54), [token_local_datasource.dart](lib/src/data/datasources/local/token_local_datasource.dart#L5-L40)

## Assembling the Stack: Two Composition Roots

Every initializer funnels into one private helper, `_initializingStack`, which is the **single wiring point** for the whole object graph. It builds (or accepts) the datasource, wraps a `TokenManager` in a `TokenLocalDataSource`, constructs the five data repositories over that one datasource, and passes them to `Vendure._internal`. The five production initializers (`initialize`, `initializeWithNativeAuth`, `initializeWithFirebaseAuth`, `initializeWithCustomAuth`, `initializeWithApiKey`) differ only in how they obtain a token before calling this helper; the assembly is identical. `Vendure.forTesting` calls the same helper but supplies an `InMemoryVendureDataSource`, yielding a complete stack with no network.

```mermaid
graph LR
    INIT["Five initializers<br/>+ forTesting"] --> STACK["_initializingStack<br/>(single wiring point)"]
    STACK --> DS["VendureDataSource<br/>(GraphQL or InMemory)"]
    STACK --> TM["TokenLocalDataSource<br/>(wraps TokenManager)"]
    STACK --> R1["DataAuthRepository"]
    STACK --> R2["DataOrderRepository"]
    STACK --> R3["DataCatalogRepository"]
    STACK --> R4["DataCustomerRepository"]
    STACK --> R5["DataSystemRepository"]
    R1 --> TM
    R1 --> DS
    R2 --> DS
    R3 --> DS
    R4 --> DS
    R5 --> DS
    STACK --> INTERNAL["Vendure._internal<br/>builds 6 operation groups"]
```

A parallel composition path exists for service-location consumers: `registerVendureDependencies(getIt, …)` binds the GraphQL datasource and the five repositories as lazy singletons, while `registerVendureTestDependencies(getIt)` binds the in-memory datasource instead. Both register the *same* repository contracts against a swappable port, which is the DI expression of the dependency rule. The service-location lifecycle itself is the subject of a later page; here it matters only as a second, equivalent way to reach the same object graph.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L375-L441), [vendure.dart](lib/src/vendure/vendure.dart#L676-L735)

## A Request's Journey Through the Layers

The following sequence traces one representative mutation — `addItemToOrder` — from the caller to the wire and back, naming the layer at each hop. The path is identical for every non-auth operation; auth inserts the use-case tier between the operation group and the repository, and `custom` skips the repository tier entirely.

```mermaid
sequenceDiagram
    participant Caller
    participant Facade as Vendure (facade)
    participant Ops as OrderOperations
    participant Repo as DataOrderRepository
    participant Port as VendureDataSource (port)
    participant Adapter as GraphQLVendureDataSource
    participant Server as Vendure shop-api

    Caller->>Facade: vendure.order.addItemToOrder(...)
    Facade->>Ops: order.addItemToOrder(...)
    Ops->>Repo: addItemToOrder(productVariantId, quantity)
    Repo->>Repo: build mutation + variables + fromJson
    Repo->>Port: mutate(addItemToOrderMutation, …)
    Port->>Adapter: (concrete impl) mutate(...)
    Adapter->>Adapter: link chain + no-cache + timeout
    Adapter->>Server: HTTP POST GraphQL
    Server-->>Adapter: {data: {addItemToOrder: …}}
    Adapter->>Adapter: extract envelope + decode / map errors
    Adapter-->>Port: UpdateOrderItemsResult (or exception)
    Port-->>Repo: typed result
    Repo-->>Ops: typed result
    Ops-->>Facade: typed result
    Facade-->>Caller: UpdateOrderItemsResult
```

Read the diagram against the dependency rule: control flows down the right-hand side and back up, but every compile-time dependency the repository holds is against the abstract `Port`, never the concrete `Adapter`. That single fact is what lets `InMemoryVendureDataSource` stand in for `GraphQLVendureDataSource` in the test suite and lets the transport be reasoned about in isolation. The mechanics of what the adapter does inside its box — endpoint routing, header vocabulary, envelope extraction, retries — are each expanded in the Transport Mechanics pages that follow.

Sources: [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L34-L46), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L104-L169)

## Reading Next

With the vertical structure established, each subsequent Deep Dive page magnifies one band of this diagram. Continue with **[The Facade Object: Initializers, Runtime Setters, and Teardown](11-the-facade-object-initializers-runtime-setters-and-teardown)** to see how the outer ring's five initializers and static setters actually behave, then **[The Outbound Port: One Contract, Two Adapters](12-the-outbound-port-one-contract-two-adapters)** for the full port contract and both adapters side by side. **[Service Location and Instance Lifecycle](13-service-location-and-instance-lifecycle)** covers the `getIt` composition path and singleton lifetime. From there the **Transport Mechanics** pages descend into the adapter's internals, and the **Domain Model** pages open up the generated entity and sealed-union vocabulary the repositories decode into.