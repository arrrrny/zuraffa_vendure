Everything the Zuraffa Vendure SDK sends *outward* — queries, mutations, list queries, header-bearing auth calls, and live subscriptions — passes through a single narrow seam called the **outbound port**. This page dissects that seam: the abstract `VendureDataSource` contract that every repository depends on, and the two adapters that implement it — the production `GraphQLVendureDataSource` that speaks HTTP/WebSocket to a real Vendure shop-api, and the pure-Dart `InMemoryVendureDataSource` that scripts responses for tests and offline development. Understanding this page gives you the mental model for why swapping transports requires zero changes to business logic, and what each adapter guarantees to the layers above it.

## The Shape of the Seam

The architecture follows the **port-and-adapter (hexagonal) pattern** familiar from the broader Zuraffa stack: domain repositories declare what they need as an abstract interface, and infrastructure code supplies the implementation. Here the interface is `VendureDataSource`, defined in the domain layer, and the repositories — `DataOrderRepository`, `DataAuthRepository`, and their four siblings — hold nothing but a reference to that interface. They build GraphQL documents, pass variables and headers, and decode entities through the contract, staying completely oblivious to whether a network socket or an in-memory map ultimately answers the call.

```mermaid
classDiagram
    class VendureDataSource {
        <<abstract>>
        +query~T~()
        +mutate~T~()
        +queryList~T~()
        +mutateWithHeaders~T~()
        +subscribe~T~()
    }
    class VendureRawDataSource {
        <<abstract>>
        +executeRaw()
    }
    class GraphQLVendureDataSource {
        -VendureContext context
        -GraphQLClient _graphqlClient
        +buildDefaultClient()
        +buildSubscriptionClient()
    }
    class InMemoryVendureDataSource {
        +Map script
        +List requests
        +Map responseHeaders
        +List subscriptionEvents
    }
    class VendureDataSourceException
    class VendureResponse~T~

    VendureRawDataSource --|> VendureDataSource
    GraphQLVendureDataSource ..|> VendureDataSource
    InMemoryVendureDataSource ..|> VendureDataSource
    VendureDataSource ..> VendureDataSourceException
    VendureDataSource ..> VendureResponse
```

The port's own documentation states the design intent plainly: it is "one interface between the repositories and whatever executes a GraphQL document against a Vendure shop-api endpoint" — the GraphQL adapter on a device, the in-memory adapter in tests. Both adapter files and the port itself are re-exported from the package barrel, so consumers can name any of the three types.
Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L1-L14), [vendure.dart](lib/vendure.dart#L17-L20)

## The Contract: Five Methods and One Error Path

The port is deliberately small. Five methods cover every outbound interaction the SDK performs, and each one is parameterized identically — a `document` string, `variables`, `headers`, an optional `fromJson` decoder, and a nullable `expectedDataType`. That uniform signature is what lets a single repository method look the same regardless of the adapter behind it, as `DataOrderRepository.addItemToOrder` demonstrates by calling `mutate` with a mutation document and the `'addItemToOrder'` root-field name.
Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L33-L88), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L34-L46)

| Method | Returns | Purpose | Decoder optional? |
|---|---|---|---|
| `query<T>` | `Future<T>` | Execute a query document; extract payload at `expectedDataType` | Yes — omitted returns the raw payload |
| `mutate<T>` | `Future<T>` | Execute a mutation; same envelope and error path as `query` | Yes |
| `queryList<T>` | `Future<List<T>>` | List envelope — the extracted payload *is* the list; decode per element | Yes — omitted casts raw elements |
| `mutateWithHeaders<T>` | `Future<VendureResponse<T>>` | Mutation plus HTTP response headers (the session token rides `vendure-auth-token`) | No — required |
| `subscribe<T>` | `Stream<T>` | GraphQL subscription; the transport owns the WebSocket lifecycle | No — required |

Two design decisions in this surface deserve attention. First, the **`fromJson`-optional contract** creates a deliberate raw escape hatch: when no decoder is supplied, the extracted payload is returned as-is — a scalar, a `Map`, or a `List`. That is exactly what the custom operations group rides, since it executes arbitrary documents the convenience groups do not cover. Second, `expectedDataType` is **nullable by design** (issue #17): because the GraphQL client has already unwrapped the top-level `data` envelope before the SDK sees a result, a fixed `'data'` default named a key that could never exist, and every caller who omitted the parameter threw on responses the backend had *accepted*. Null now means "the document's own root field(s)".
Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L15-L39), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L54-L67)

The second half of the contract is the **single error type**. `VendureDataSourceException` is the only exception that escapes the port: connection failures, timeouts, GraphQL error payloads, `ErrorResult` typename payloads, and malformed responses all resolve to it or a subtype. On transport/parse failures it additionally carries HTTP forensics — `statusCode`, `contentType`, and a length-capped, credential-redacted `responseBodyExcerpt` — so a Cloudflare challenge page, a 502 HTML error, and an empty body remain distinguishable after the fact without regexing the message string (issue #6).
Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L90-L140)

The companion type `VendureResponse<T>` exists solely for the auth seam: it pairs decoded `data` (nullable, because the token rides the header and the body is irrelevant on that path) with the response's `headers` map. Finally, `VendureRawDataSource` extends the port with a single `executeRaw` method for callers who want the untyped extracted payload directly — the formalization of the decode-less path.
Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L142-L172)

## Adapter One: GraphQLVendureDataSource

The production adapter is the **platform driver** for the port: it talks to a Vendure shop-api over HTTP for queries and mutations, and over WebSocket for subscriptions. Its constructor takes an immutable `VendureContext` — the endpoint plus the full Vendure routing vocabulary (language code, channel token, API key and its header name, bearer token, guest-session flag, custom-fields config, timeout, App Check config, default headers) — and lazily builds a `graphql_plus` client from it. Because the context is immutable, the facade's runtime setters simply produce a new context and the client is rebuilt; a client built from a stale context cannot exist.
Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L12-L34), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L104-L133)

Internally, the adapter funnels every call through two private steps. `_executeRaw` sanitizes the document against the custom-fields config, wraps variables and headers into `QueryOptions` or `MutationOptions` with `FetchPolicy.noCache` (every Vendure operation is a network round-trip by contract), enforces the per-operation time budget, and hands the `QueryResult` to `_handleErrors`. `_handleErrors` then performs envelope extraction — dot-path navigation through `_extractExpectedData` for an explicit name, or the root-field heuristic of `_extractDefaultData` when the name is null — and converts every failure shape into the port's one exception. On top of these, `query`/`mutate` add typed decoding via `_execute`, `queryList` asserts the payload is a `List` and maps `fromJson` over its elements, `mutateWithHeaders` keeps the raw result to read HTTP headers, and `subscribe` builds a separate WebSocket client speaking the `graphql-transport-ws` protocol with the auth vocabulary in its `initialPayload`.
Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L447-L529), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L556-L598), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L253-L284), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L357-L429)

Two subtleties in this adapter are worth internalizing because they are load-bearing contracts, not incidental code. The first is the **timeout discipline**: the client's `queryRequestTimeout` is pinned to `null` *always* — even when the context carries a timeout — because arming graphql's `Stream.timeout` let a late real response double-complete an already-settled completer (the `Bad state: Future already completed` storm of issue #8). The budget is instead enforced in `_withinBudget` via `Future.timeout`, which cancels its timer on completion and drops late responses silently. The second is the **null-tolerant default**: `_defaultAnsweredNull` recognizes that a present root field with a JSON `null` value (a guest session's `activeOrder: null`) is an *answer*, not a failure — only an *absent* key is "no data", and an explicit `expectedDataType` that resolves to null keeps the strict failure because there the caller named a key and did not get it.
Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L135-L169), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L531-L554), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L694-L727)

One more nuance distinguishes this adapter from a naive HTTP wrapper: `_failureException` reads HTTP context from **two places** — the response context (present for GraphQL errors on a 200) and the raw `http.Response` attached to gql_http_link parse/server exceptions (present exactly where the context is not, e.g. a non-JSON CDN challenge page). The body excerpt is capped at 512 bytes and scrubbed of JWT-shaped and labeled-secret substrings before it can reach a log span. The full mechanics of the link chain, header vocabulary, and envelope resolution are documented in [Request Assembly: Endpoint Routing, Header Vocabulary, and Link Chain](14-request-assembly-endpoint-routing-header-vocabulary-and-link-chain) and [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution).
Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L600-L661)

## Adapter Two: InMemoryVendureDataSource

The second adapter is the **pure-Dart test double**: same port, no transport at all. It plays the endpoint role the shop-api plays in production through three scripted surfaces. The `script` map keys operation names (the same strings repositories pass as `expectedDataType`, plus a `null` key for the tolerant default) to canned payloads that are *already extracted* — the Vendure envelope minus the `data` wrapper and minus the root-field key; a map for object operations, a bare `List` for list operations, a scalar for raw queries. The optional `error` field makes every operation throw a scripted `VendureDataSourceException` instead, which is the failure-path test seam. And the `requests` list records a `VendureRequestRecord` — document, variables, headers, `isMutation`, `expectedDataType` — for every executed call, in call order, so a test can assert the *exact outbound request* in pure Dart.
Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L4-L54)

Crucially, the in-memory adapter does not take shortcuts around the contract's semantics — it **re-implements them faithfully**. Its `_execute` performs the same response normalization as the GraphQL adapter (`__typename` → `runtimeType` for union discrimination, `convertEnums: false` because the zorphy entities' generated enum maps expect raw GraphQL enum values), returns the raw payload as-is when no decoder is given, and throws the same "expected a JSON object" shape violation when a decoder meets a non-map. `queryList` mirrors the list-envelope rule, and `mutateWithHeaders` honors the auth contract precisely: an *unscripted* key resolves to `VendureResponse(null, responseHeaders)` rather than a decode of the empty-map default, because the body is irrelevant on the header-borne token path. Tests seed `responseHeaders` (e.g. `adapter.responseHeaders['vendure-auth-token'] = token`) and `subscriptionEvents` to script the remaining surfaces.
Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L92-L136), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L138-L182), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L184-L273)

```mermaid
sequenceDiagram
    participant Repo as DataOrderRepository
    participant Port as VendureDataSource (port)
    participant GQL as GraphQLVendureDataSource
    participant Mem as InMemoryVendureDataSource

    Repo->>Port: mutate(doc, vars, headers, fromJson, expectedDataType)
    alt Production wiring
        Port->>GQL: _executeRaw → link chain → HTTP
        GQL-->>Repo: decoded T (or VendureDataSourceException)
    else Test wiring
        Port->>Mem: script lookup by expectedDataType
        Mem-->>Repo: decoded T + recorded VendureRequestRecord
    end
```

The two adapters therefore form a **behavioral contract pair**: any test written against the in-memory adapter exercises the same decode, normalization, and error semantics that production traffic will meet, which is the entire point of the pattern.
Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L22-L31), [datasource_suite_test.dart](test/datasource_suite_test.dart#L1-L39)

## Contract Fidelity: What Both Adapters Guarantee

| Semantic | GraphQLVendureDataSource | InMemoryVendureDataSource |
|---|---|---|
| Envelope model | Unwrapped `data` envelope; explicit name navigates dot-path, null uses single-root-field heuristic | No envelope — script value *is* the extracted payload |
| Normalization | `__typename` → `runtimeType`, `convertEnums: false` | Identical (shared `VendureUtils.normalizeGraphQLData`) |
| Raw escape hatch | `fromJson == null` returns payload as-is | Identical |
| Error path | All failures → `VendureDataSourceException` (+ HTTP diagnostics) | Scripted `error` throws the same type; shape violations throw it too |
| Auth header seam | Reads `HttpLinkResponseContext` headers | Seeded `responseHeaders` map; null data on unscripted key |
| Subscriptions | WebSocket, `graphql-transport-ws`, auto-reconnect | Yields scripted `subscriptionEvents`; empty script = open stream |
| Timeout | `Future.timeout` budget in `_withinBudget` | Not applicable (synchronous script) |

The comparison makes the division of labor visible: the GraphQL adapter owns everything *transport-shaped* — link chains, HTTP status extraction, WebSocket protocols, timeout enforcement — while the in-memory adapter owns everything *observation-shaped* — request recording and scripted responses. Neither owns the contract's semantics alone; both implement them.
Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L447-L482), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L127-L135)

## Choosing and Wiring an Adapter

Because repositories depend only on the port, **selection happens at exactly one place: composition**. The facade's `_initializingStack` defaults to `GraphQLVendureDataSource` over a `VendureContext` built from the caller's endpoint and routing vocabulary, but any `VendureDataSource` can be injected instead — which is precisely what `Vendure.forTesting` does, binding the in-memory adapter with no server and no connection check. The service-location helpers mirror the same fork: `registerVendureDependencies` binds the GraphQL adapter as a lazy singleton, while `registerVendureTestDependencies` binds `InMemoryVendureDataSource` in its place, with all five repositories constructed over `getIt()` either way.
Sources: [vendure.dart](lib/src/vendure/vendure.dart#L375-L406), [vendure.dart](lib/src/vendure/vendure.dart#L346-L369), [vendure.dart](lib/src/vendure/vendure.dart#L672-L719)

| Wiring path | Adapter bound | Use case |
|---|---|---|
| `Vendure.initialize(...)` | `GraphQLVendureDataSource` (default) | Production / device |
| `Vendure.forTesting(dataSource: ...)` | Any injected port — typically `InMemoryVendureDataSource` | Unit tests, offline dev |
| `registerVendureDependencies(getIt, ...)` | `GraphQLVendureDataSource` | Fleet composition root |
| `registerVendureTestDependencies(getIt)` | `InMemoryVendureDataSource` | Test composition root |

One last wiring detail completes the picture: the GraphQL adapter's `innerClient` injection seam and the `buildDefaultClient`/`buildSubscriptionClient` methods expose `GraphQLClient` on the public surface, so the package ships a transport shim (`lib/graphql.dart`) that re-exports the exact GraphQL library vendure resolved — currently the hardened `graphql_plus` fork adopted in issue #13. Two same-named classes from different libraries are different types, so consumers must import the transport from this stable path rather than guessing the package; the barrel test pins that reachability.
Sources: [graphql.dart](lib/graphql.dart#L1-L19), [barrel_transport_surface_test.dart](test/barrel_transport_surface_test.dart#L1-L36)

## Where to Go Next

The port is the spine of the layered structure — see [Layered Structure: Facade, Use Cases, Repositories, Ports, Adapters](10-layered-structure-facade-use-cases-repositories-ports-adapters) for how the seam sits between use cases and infrastructure. For how the facade constructs and rebuilds the context that feeds the GraphQL adapter, read [The Facade Object: Initializers, Runtime Setters, and Teardown](11-the-facade-object-initializers-runtime-setters-and-teardown); for the singleton bindings that ship each adapter, continue to [Service Location and Instance Lifecycle](13-service-location-and-instance-lifecycle). The transport chapters then zoom into each adapter's internals: [Request Assembly: Endpoint Routing, Header Vocabulary, and Link Chain](14-request-assembly-endpoint-routing-header-vocabulary-and-link-chain), [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution), [Unified Failure Surface: Error Mapping and HTTP Diagnostics](16-unified-failure-surface-error-mapping-and-http-diagnostics), and [Timeouts, Transient Retries, and Live Subscription Wiring](17-timeouts-transient-retries-and-live-subscription-wiring). Finally, [Test Suite Map: What Each Suite Pins Down](26-test-suite-map-what-each-suite-pins-down) catalogs the suites that verify both adapters, and [Specification Artifacts: Contract, Manifest, and Research Notes](27-specification-artifacts-contract-manifest-and-research-notes) covers the spec files (notably FR-005/FR-008) behind the scripted-testing contract.