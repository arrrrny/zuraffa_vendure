Every outbound call in this package crosses one of three resilience boundaries: a **per-operation time budget** enforced by the datasource, a **transient-failure posture** that differs sharply between the request/response path and the socket path, and a **live subscription channel** whose wiring is a study in protocol fidelity. This page documents the concrete mechanisms behind all three — where the budget actually lives, why the client's own request timeout is deliberately pinned to `null`, what "transient retry" resolves to in verifiable code, and how the `activeCustomerStream` subscription is assembled from the port down to the WebSocket frame. The treatment is deliberately narrow: request assembly, envelope extraction, and error mapping are covered on their own pages and only referenced here where the resilience machinery touches them.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L104-L133)

## The Per-Operation Time Budget

The transport carries an optional `Duration? timeout` on the immutable `VendureContext`, documented as the source SDK's `queryRequestTimeout` contract. The critical architectural decision is that this budget is **never** handed to the GraphQL client's own `queryRequestTimeout` — that field is pinned to an explicit `null` on every client the datasource builds. Instead the budget is enforced in the datasource itself, wrapping the in-flight `Future` in a cancellable `Future.timeout`. When the timer wins, the `TimeoutException` is translated into the port's single error type, `VendureDataSourceException`, with the elapsed budget in the message and the original exception preserved as `cause`. A `null` context timeout means no budget at all, and the request future is returned untouched.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L48-L52), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L531-L554)

The following diagram traces the decision the datasource makes on every `query`, `mutate`, `queryList`, and `mutateWithHeaders` call. The budget wrapper is the single choke point — `_executeRaw` and the auth seam both route their `client.query`/`client.mutate` future through `_withinBudget` before any envelope handling runs.

```mermaid
flowchart TD
    A[query / mutate / queryList / mutateWithHeaders] --> B[_executeRaw builds Query/MutationOptions]
    B --> C{context.timeout == null?}
    C -- yes --> D[await request directly<br/>no budget]
    C -- no --> E[request.timeout budget]
    E --> F{settled in time?}
    F -- yes --> G[pass QueryResult to _handleErrors]
    F -- no --> H[TimeoutException caught]
    H --> I[throw VendureDataSourceException<br/>cause = TimeoutException]
    D --> G
```

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L488-L529), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L541-L554)

### Why the Client Timeout Is Pinned to Null

The `queryRequestTimeout: null` pin is not incidental — it is the fix for a production crash (issue #8). When a non-null value is passed, the underlying `graphql` client arms a `Stream.timeout` on the response stream; if the stream goes quiet past the budget, a synthetic `TimeoutException` fires while the late real response can still arrive and complete the query manager's already-settled completer a second time. In stock `graphql` 5.2.4 that second completion happened inside the stream callback, beyond the reach of the operation's `try/catch`, producing an unhandled `Bad state: Future already completed` storm. The datasource therefore keeps `queryRequestTimeout` explicitly `null` and owns the budget via `Future.timeout`, whose timer cancels on completion and drops any late response silently.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L140-L169), [CHANGELOG.md](CHANGELOG.md#L50-L65)

### The Budget Survives Context Rebuilds

Because the context is immutable and the facade's runtime setters mint new contexts via `copyWith`, the transport vocabulary must ride the rebuild. `copyWith` explicitly carries `timeout`, `appCheckConfig`, and `customFieldsConfig` forward; a `copyWith` that silently dropped the timeout would revert an explicit multi-minute budget to the client's silent 5-second default. The regression suite pins this round-trip directly (test T2b), asserting that a context rebuilt to change only the channel token still reports its original two-minute timeout.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L60-L88), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L113-L128)

## Dependency Hardening: The Double-Completion Guard

The timeout story has a second layer beneath vendure's own wiring: the transport dependency itself was hardened. The unhandled double-completion had a root cause in stock `graphql` 5.2.4, whose `QueryManager` passed `completer.complete` straight into `Stream.listen`. The package now depends on the `graphql_plus` fork (`^5.2.5`), which guards `onData`/`onError` with an `isCompleted` check, cancels the subscription once the completer settles, and surfaces an empty response stream as a `StateError` instead of hanging. Test T8 reproduces the quiet-stream shape against a client that *does* carry its own request timeout and asserts the late response is dropped with zero unhandled async errors — red on 5.2.4, green on the fork.

Sources: [CHANGELOG.md](CHANGELOG.md#L66-L79), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L259-L307)

## Transient Network Resilience and the Retry Question

The class documentation and the port-fidelity notes both state that the datasource ports the source SDK's "transient-network retry." Precision matters here, so it is worth stating exactly what that resolves to in verifiable code. On the **request/response path there is no application-level retry loop**: a transient failure such as a `NetworkException` (no response ever arrived) is surfaced immediately as a `VendureDataSourceException`, carrying the original `OperationException` as its `cause` while the HTTP diagnostic fields — status code, content-type, body excerpt — stay `null` because no response existed to read them from. Test H5 pins precisely this contract. The concrete, code-level automatic-retry mechanism in the package lives on the **socket path**, where the subscription `WebSocketLink` is configured with `autoReconnect: true`.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L112-L118), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L730-L763), [CHANGELOG.md](CHANGELOG.md#L176-L182)

| Path | Transient-failure behavior | Evidence |
|------|----------------------------|----------|
| HTTP `query` / `mutate` / `mutateWithHeaders` | No retry loop; `NetworkException` surfaces at once as `VendureDataSourceException` with HTTP fields `null` and `cause` preserved | [H5 test](test/graphql_datasource_suite_test.dart#L730-L763) |
| WebSocket `subscribe` | `autoReconnect: true` re-establishes a dropped socket automatically; `inactivityTimeout` of 30s tears down a silent one | [buildSubscriptionClient](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L411-L428) |
| Timeout expiry | Cancellable `Future.timeout`; late response dropped, never double-completes | [_withinBudget](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L541-L554) |

A subtlety on the socket path: `autoReconnect` is only safe because the correct subprotocol is spoken. When the reimplementation had dropped `subProtocol: GraphQLProtocol.graphqlTransportWs`, Vendure servers closed the socket right after `connection_init`, and `autoReconnect` turned that into an endless five-second connect/initialise/disconnect loop. The protocol pin and the reconnect flag are therefore a matched pair — one without the other is a churn bug.

Sources: [CHANGELOG.md](CHANGELOG.md#L27-L34), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L419-L426)

## Live Subscription Wiring

The subscription transport is a separate `GraphQLClient` built lazily over a `WebSocketLink`, distinct from the request/response client. The port exposes a single `subscribe<T>` method that owns the entire WebSocket lifecycle; the datasource lazily constructs the socket client on first subscription, sanitizes the document against the custom-fields config, and maps each incoming `QueryResult` through the same error handling and typed decode the request path uses.

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L78-L87), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L357-L395)

The sequence below follows one `activeCustomerStream` call from the facade to the wire. Note that the socket client is memoized (`_subscriptionClient ??= …`), so the WebSocket link is assembled once and reused across the stream's lifetime; the auth vocabulary is not on the link chain here but rides the socket's `initialPayload`.

```mermaid
sequenceDiagram
    participant F as Vendure facade
    participant CO as CustomerOperations provider
    participant DS as GraphQLVendureDataSource
    participant WS as WebSocketLink (memoized)
    participant S as Vendure shop-api

    F->>F: activeCustomerStream(includeInitialValue?)
    opt includeInitialValue
        F->>DS: getActiveCustomer() (best-effort)
        DS-->>F: initial Customer? (errors swallowed)
    end
    F->>DS: subscribe<Customer>(activeCustomerStreamSubscription)
    DS->>WS: _subscriptionClient ??= buildSubscriptionClient()
    WS->>S: connection_init + initialPayload(apiKey, Bearer, vendure-token)
    S-->>WS: connection_ack (graphql-transport-ws)
    WS-->>DS: stream of QueryResult
    DS->>DS: _handleErrors + Customer.fromJson
    DS-->>F: Stream<Customer> (live events)
```

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L590-L623), [customer_operations.dart](lib/src/domain/operations/customer_operations.dart#L48-L63), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L402-L445)

### Endpoint Scheme Swap and Language Routing

`buildSubscriptionClient` reuses `endpointWithLanguageCode` — the same multi-language query-parameter convention the HTTP link uses — then swaps the scheme: `https → wss` and `http → ws`, leaving any other scheme untouched. The language code therefore survives onto the socket URL exactly as it rides the HTTP endpoint, which test T4 pins as `wss://shop.example.com/shop-api?languageCode=tr`.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L90-L101), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L402-L410), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L142-L151)

### The initialPayload Auth Vocabulary

The socket authenticates through `_buildWebsocketPayload`, which assembles a payload map from the context rather than a link chain: the API key under its configured header key, a `Bearer` token under `Authorization` (suppressed when the guest-session flag is set), and the channel token under `vendure-token`. This mirrors the HTTP `AuthLink` chain but delivers the credentials in the connection handshake instead of per-request headers.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L431-L445), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L171-L215)

### Socket Configuration at a Glance

| Setting | Value | Purpose |
|---------|-------|---------|
| `subProtocol` | `GraphQLProtocol.graphqlTransportWs` | Matches the `graphql-ws` protocol Vendure speaks; the legacy default gets the socket closed after `connection_init` |
| `autoReconnect` | `true` | Re-establishes a dropped socket (safe only with the correct subprotocol) |
| `inactivityTimeout` | `30s` | Tears down a socket that has gone silent |
| `initialPayload` | `_buildWebsocketPayload` | Delivers apiKey / Bearer / vendure-token in the handshake |
| Scheme | `https→wss`, `http→ws` | WebSocket form of the HTTP endpoint, languageCode preserved |
| Client reuse | memoized `_subscriptionClient` | One link assembly per datasource, reused across the stream |

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L411-L428)

### The Facade's Stream Contract

At the top of the stack, `Vendure.activeCustomerStream` is an `async*` generator: when `includeInitialValue` is set it first attempts a best-effort `getActiveCustomer` and yields the result if present, swallowing any error because the live stream is the real contract. It then `yield*`s the datasource subscription for the `activeCustomerStream` root field. The provider indirection (`_activeCustomerStreamProvider`) exists so the `CustomerOperations` group can surface a clear "not available — ensure Vendure is properly initialized" error when the facade has not wired it, rather than a null-dereference deep in the transport.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L590-L623), [customer_operations.dart](lib/src/domain/operations/customer_operations.dart#L48-L63), [active_customer_stream_subscription.dart](lib/src/subscriptions/active_customer_stream_subscription.dart#L1-L12)

## What the Transport Suite Pins Down

The T-suite is the executable specification for everything on this page. It runs loopback-only (no external network), using a delayed local server to reproduce the quiet-stream shape and a scripted link to isolate the client from the wire.

| Test | Assertion | Concern |
|------|-----------|---------|
| T1 | `queryRequestTimeout` stays `null` even with a 42s context timeout | Budget rides `Future.timeout`, not `Stream.timeout` |
| T2 | A `null` context timeout leaves the client request timeout `null` | No-budget configuration is honored |
| T2b | `copyWith` round-trips `timeout` and `customFieldsConfig` | Rebuild preserves the budget |
| T3 | Subscription link is a `WebSocketLink` speaking `graphql-transport-ws` | Protocol fidelity |
| T4 | Subscription URL is `wss://…?...languageCode=tr` | Scheme swap + language routing |
| T5 | Quiet stream past budget → clean `VendureDataSourceException`, zero unhandled errors | Issue #8 regression |
| T6 | Response within budget returns normally | Budget passes success through |
| T7 | `mutateWithHeaders` enforces the same budget cleanly | Auth seam parity |
| T8 | Late response after the client's own request timeout is dropped | `graphql_plus` hardening |

Sources: [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L90-L308)

## Where to Go Next

The resilience layer sits between request assembly and the failure surface. To see how the endpoint, headers, and link chain feeding this budget are constructed, read [Request Assembly: Endpoint Routing, Header Vocabulary, and Link Chain](14-request-assembly-endpoint-routing-header-vocabulary-and-link-chain). For the full anatomy of the `VendureDataSourceException` that timeout and network failures resolve into — status code, content-type, and the redacted body excerpt — continue to [Unified Failure Surface: Error Mapping and HTTP Diagnostics](16-unified-failure-surface-error-mapping-and-http-diagnostics). The port contract that declares `subscribe` alongside `query`/`mutate` is dissected in [The Outbound Port: One Contract, Two Adapters](12-the-outbound-port-one-contract-two-adapters), and the memoized socket client's place in the facade lifecycle is covered in [The Facade Object: Initializers, Runtime Setters, and Teardown](11-the-facade-object-initializers-runtime-setters-and-teardown). For the complete inventory of which suite verifies what, see [Test Suite Map: What Each Suite Pins Down](26-test-suite-map-what-each-suite-pins-down).