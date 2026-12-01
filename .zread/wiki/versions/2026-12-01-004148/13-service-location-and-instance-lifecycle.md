This page documents how the `vendure` package is *located* at runtime and how a `Vendure` instance is *born, lives, and dies*. The SDK exposes two coexisting service-location styles — a process-wide **facade singleton** reached through `Vendure.instance`, and an optional **GetIt composition root** — and funnels every construction path through a single private builder so that the real GraphQL stack and the pure-Dart test stack differ only in the datasource they bind. Understanding this lifecycle is the prerequisite for the runtime setters, the token refresh seam, and the teardown contract that the operation groups silently depend on.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L35-L44)

## Two Service-Location Styles

The package deliberately ships **two ways to obtain the stack**, and they are not mutually exclusive. The first is the facade singleton: a static `_instance` field that the initializers populate and that `Vendure.instance` returns, throwing a `StateError` when nothing has been initialized. The second is a set of free functions — `registerVendureDependencies` and `registerVendureTestDependencies` — that register the datasource and the five repositories onto an injected `GetIt` container as lazy singletons, the fleet's composition-root pattern for apps that prefer constructor injection over a global locator.

```mermaid
graph TD
    subgraph Facade["Facade Singleton (service locator)"]
        I["Vendure.instance / _instance"]
        F["Vendure._internal()"]
        I --> F
        F --> G["6 operation groups"]
    end
    subgraph GetIt["GetIt Composition Root (optional DI)"]
        R["registerVendureDependencies(getIt)"]
        DS["VendureDataSource (lazy)"]
        RP["5 repositories (lazy)"]
        R --> DS
        R --> RP
    end
    DS -. "same port contract" .-> F
```

The two styles share the same `VendureDataSource` port and the same repository implementations; they differ only in *who owns the lifetime*. The singleton owns it process-wide and is torn down with `Vendure.destroy()`, while the GetIt registrations defer construction until first resolution and are disposed by the container. The table below contrasts the two along the axes that matter when choosing between them.

| Axis | Facade Singleton | GetIt Composition Root |
|------|------------------|------------------------|
| Access | `Vendure.instance` (throws if uninitialized) | `getIt<AuthRepository>()` etc. |
| Construction trigger | Eager, inside an initializer | Lazy, on first resolve |
| Registered types | The `Vendure` facade + its groups | Datasource + 5 repositories |
| Production binding | `GraphQLVendureDataSource` | `GraphQLVendureDataSource` |
| Test binding | `Vendure.forTesting` | `registerVendureTestDependencies` |
| Teardown | `Vendure.destroy()` | `getIt.reset()` |

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L84-L98), [vendure.dart](lib/src/vendure/vendure.dart#L672-L735)

## Birth: The Initializer Funnel

Every construction path — all five async initializers plus the synchronous `forTesting` — funnels through one private builder, `_initializingStack`, so the real and test stacks are structurally identical and differ only in the datasource. The five async initializers (`initialize`, `initializeWithNativeAuth`, `initializeWithFirebaseAuth`, `initializeWithCustomAuth`, `initializeWithApiKey`) each guard against reentrancy with a static `_initializing` flag, build the stack, then run `_finalizeInitialization` inside a `try/finally` that always clears the flag. This flag is the first lifecycle invariant: a second initializer cannot start while one is in flight, and a thrown initializer still resets the guard.

```mermaid
flowchart TD
    A["initializer() called"] --> B{"_initializing?"}
    B -- yes --> X["throw StateError"]
    B -- no --> C["_initializing = true"]
    C --> D["_initializingStack(...)"]
    D --> E["_finalizeInitialization(instance)"]
    E --> F["_instance = instance"]
    F --> G{"authenticated / guest / apiKey / tokenManager?"}
    G -- no --> H["throw 'Failed to set token'"]
    G -- yes --> I{"checkConnection?"}
    I -- yes --> J["__typename ping"]
    J -- fail --> K["_instance = null; throw"]
    I -- no --> L["resolve instance"]
    J -- ok --> L
    C -. "finally" .-> M["_initializing = false"]
```

The native and Firebase initializers add a pre-flight step: they build a **throwaway auth-only stack** via `_initializingStack`, call `auth.getToken` / `auth.getTokenFirebase` to capture the session token from the `authenticate` mutation's response header, and then build the *real* stack with that token plus a `fetchToken` closure wired for later refresh. `forTesting` is the outlier: it is synchronous, accepts a pre-built `VendureDataSource`, assigns `_instance` directly, and never runs a connection check — the pure-Dart seam the suite asserts against.

| Initializer | Auth style | Connection check | Token source |
|-------------|-----------|------------------|--------------|
| `initialize` | token / fetcher / guest / apiKey | yes | caller-supplied or fetcher |
| `initializeWithNativeAuth` | username + password | no | throwaway stack `getToken` |
| `initializeWithFirebaseAuth` | uid + JWT | no | throwaway stack `getTokenFirebase` |
| `initializeWithCustomAuth` | caller's `TokenFetcher` | no | `fetchToken(tokenParams)` |
| `initializeWithApiKey` | API key header | yes | the key itself |
| `forTesting` | none (scripted) | no | none |

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L103-L144), [vendure.dart](lib/src/vendure/vendure.dart#L443-L493), [vendure.dart](lib/src/vendure/vendure.dart#L642-L669)

## The Composition Root and Eager Group Wiring

`_initializingStack` is the single composition root. It resolves the datasource (the injected one, or a fresh `GraphQLVendureDataSource` over a `VendureContext`), constructs a `TokenManager` **only** when both a `fetchToken` and `tokenParams` are present, always wraps a `TokenLocalDataSource` around a manager, builds the five repositories over the shared datasource, and hands the whole bundle to the private constructor `Vendure._internal`. That constructor assigns the private runtime fields and then **eagerly** instantiates the six `late final` operation groups, so the groups are ready the instant the instance resolves.

The wiring is asymmetric by design: five groups take a repository, but `custom` takes the **raw datasource** directly (it is the escape hatch for untyped GraphQL), and `customer` additionally receives the `_activeCustomerStreamProvider` closure so its live stream reuses the facade's subscription method. The `late final` fields mean the groups are created once per instance and never rebuilt — a key lifecycle fact for anyone holding a reference across a `destroy()`.

| Group | Field type | Bound dependency |
|-------|-----------|------------------|
| `auth` | `AuthOperations` | `AuthRepository` |
| `order` | `OrderOperations` | `OrderRepository` |
| `catalog` | `CatalogOperations` | `CatalogRepository` |
| `customer` | `CustomerOperations` | `CustomerRepository` + stream provider |
| `system` | `SystemOperations` | `SystemRepository` |
| `custom` | `CustomOperations` | the raw `VendureDataSource` |

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L375-L441), [vendure.dart](lib/src/vendure/vendure.dart#L45-L78), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L61-L62)

## Runtime State: Mutable Fields Behind Static Setters

An instance carries a small set of **mutable runtime fields** — `_token`, `_languageCode`, `_channelToken`, `_apiKey`, `_apiKeyHeaderKey` — exposed through read-only getters (`token`, `languageCode`, `channelToken`, `apiKey`, `apiKeyHeaderKey`). The mutators are **static**: `setAuthToken`, `setLanguageCode`, `setChannelToken`, and `setApiKey` each call `_requireInstance()` and mutate the singleton's fields. Because they route through the singleton, they are process-wide — there is exactly one current token, channel, or language for the whole app, and `setApiKey` optionally updates the header name in the same call.

The `_requireInstance()` gate is the shared precondition: it returns the singleton or throws the same `StateError` as the `instance` getter, so every setter fails loudly and identically before an instance exists. This is why the setters are safe to call from anywhere but dangerous to call *before* an initializer has resolved.

| Setter | Field mutated | Notes |
|--------|---------------|-------|
| `setAuthToken(token)` | `_token` | the bearer token |
| `setLanguageCode(code)` | `_languageCode` | nullable; drives the `languageCode` query param |
| `setChannelToken(token)` | `_channelToken` | the `vendure-token` header |
| `setApiKey(key, headerKey?)` | `_apiKey`, `_apiKeyHeaderKey` | header name defaults to `vendure-api-key` |

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L499-L569), [vendure.dart](lib/src/vendure/vendure.dart#L629-L637)

## The Token Sub-Lifecycle

Nested inside the instance is a **token lifecycle** that outlives any single request. `TokenManager` holds the current token, its expiry (`now + sessionDuration`), and the optional `TokenFetcher` closure with its `params`; `getValidToken()` returns the token if fresh, otherwise re-invokes the fetcher and re-stamps the expiry, and `refreshToken(params)` forces a fetch. `TokenLocalDataSource` is a thin wrapper over the manager (the seam where an app can substitute a durable adapter), and it is the type `DataAuthRepository` depends on. The facade always constructs a `TokenLocalDataSource` — even wrapping a default `TokenManager()` when no fetcher exists — but only exposes a non-null `_tokenManager` when a fetcher and params were supplied, which is why `Vendure.refreshToken` throws a `StateError` on stacks built without one.

```mermaid
classDiagram
    class Vendure { -TokenManager _tokenManager }
    class TokenLocalDataSource { -TokenManager _tokenManager }
    class TokenManager { +String token +DateTime expiry +TokenFetcher fetchToken +getValidToken() +refreshToken() }
    class DataAuthRepository
    Vendure --> TokenLocalDataSource
    TokenLocalDataSource --> TokenManager
    DataAuthRepository --> TokenLocalDataSource
```

Sources: [token_manager.dart](lib/src/vendure/token_manager.dart#L1-L59), [token_local_datasource.dart](lib/src/data/datasources/local/token_local_datasource.dart#L1-L40), [vendure.dart](lib/src/vendure/vendure.dart#L577-L584)

## Teardown and Re-initialization

`destroy()` is the terminal lifecycle operation: it sets `_instance = null` and clears `_initializing`, releasing the singleton so a subsequent `instance` access throws and a fresh initializer can run. It does not close the underlying GraphQL client explicitly — the client is a `late final` field on the datasource that becomes unreachable once the instance is dropped. The test suite leans on exactly this contract: `facade_suite_test.dart` registers a global `tearDown` that calls `Vendure.destroy()`, and test **F2** asserts that after `destroy()` `isInitialized` is false and `Vendure.instance` throws a `StateError`, proving re-initialization is always possible.

The lifecycle is therefore a clean cycle: `destroy()` → `isInitialized == false` → initializer → `_instance` repopulated. Because the operation groups are `late final` and rebuilt with each new instance, a destroyed-and-reinitialized facade never leaks stale group state into the next session.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L571-L575), [facade_suite_test.dart](test/facade_suite_test.dart#L42-L76)

## VendureContext: The Immutable Per-Instance Runtime

Distinct from the facade's mutable fields, the `VendureContext` handed to the GraphQL datasource is **immutable**: a `const` constructor with all-`final` fields and a `copyWith` that produces a new instance. It is built once inside `_initializingStack` and captured by `GraphQLVendureDataSource`, whose `late final` GraphQL client is assembled from it exactly once (the link chain `HttpLink → AuthLink(apiKey) → AuthLink(channelToken) → …`). The practical consequence for the lifecycle is that the transport configuration is fixed at construction time; the facade's runtime setters mutate the facade's own fields and are read through its getters, while the context and its client remain bound to the values captured when the stack was built.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L21-L102), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L119-L169)

## What the Test Suite Pins Down

The facade lifecycle is verified in pure Dart by `facade_suite_test.dart`, whose **US1** group fixes the four load-bearing guarantees: **F1** that `forTesting` binds the in-memory stack and exposes all six groups with `Vendure.instance` returning the same object; **F2** that `destroy()` releases the singleton and `instance` then throws; **F3** that the static runtime setters are reflected on the instance's getters; and **F4** that a failing datasource surfaces only as an initialization failure, never as a raw exception escaping the facade. Together these tests make the lifecycle a contract rather than an implementation detail.

Sources: [facade_suite_test.dart](test/facade_suite_test.dart#L47-L108)

## Where to Go Next

Having established how an instance is located and how it lives, continue into the composition and transport layers: read [The Facade Object: Initializers, Runtime Setters, and Teardown](11-the-facade-object-initializers-runtime-setters-and-teardown) for the full initializer surface, then [The Outbound Port: One Contract, Two Adapters](12-the-outbound-port-one-contract-two-adapters) to see how the datasource this page locates is actually implemented, and [Layered Structure: Facade, Use Cases, Repositories, Ports, Adapters](10-layered-structure-facade-use-cases-repositories-ports-adapters) for how the repositories and use cases sit on top of the instance. For the scripted test seam that this lifecycle enables, see [Scripted Testing with the In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource).