Every outbound call this SDK makes — a catalog query, a checkout mutation, a live customer stream — is assembled from a single immutable value object and a deterministic chain of transport links. This page dissects that assembly: how the **endpoint** is routed (multi-language query parameters and WebSocket scheme swaps), how the **header vocabulary** is layered (API key, channel token, session bearer, App Check, and the response-borne auth token), and how the **link chain** orders those headers before the terminal `HttpLink` performs the request. It is the transport-mechanics counterpart to [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution) and [Timeouts, Transient Retries, and Live Subscription Wiring](17-timeouts-transient-retries-and-live-subscription-wiring): here we build the request; there we unpack the reply.

## The Immutable Context: One Value Object Carries the Whole Request

The unit of request state is `VendureContext`, a `const`-constructible value object that bundles the endpoint together with the entire Vendure routing vocabulary — language code, channel token, API key (and its header name), session token, guest-session flag, custom-fields config, per-operation timeout, App Check config, and a `defaultHeaders` map. Because the object is immutable, "changing" the routing mid-session cannot corrupt an in-flight request: `copyWith` returns a **new** instance, leaving the original intact, and every transport-carrying field (`timeout`, `appCheckConfig`, `customFieldsConfig`) is explicitly round-tripped so a rebuild never silently drops a consumer's budget or configuration. The `defaultHeaders` field is defined and preserved across `copyWith` but is not yet consumed by the link chain or the per-call assembler — treat it as a reserved slot rather than an active header source.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L21-L102)

The context is deliberately transport-agnostic in shape but transport-aware in content: it knows nothing about `graphql`'s client types, yet it carries exactly the fields the link builder needs. This is what lets the same context drive the real HTTP client in production and a scripted `innerClient` in tests without any branching in the assembly code.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L119-L133)

## Endpoint Routing: Language as a Query Parameter, Scheme as a Transport Switch

Vendure's multi-language convention rides a single query parameter, and the context exposes it as a pure, testable getter. `endpointWithLanguageCode` parses the endpoint, copies its existing query parameters, sets `languageCode`, and re-serializes — so a language set on the context surfaces as `…/shop-api?languageCode=de` on the wire without mutating the base endpoint. When no language is configured, the getter returns the endpoint verbatim, which keeps single-tenant deployments on a clean URL.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L90-L101)

The same getter feeds both transports, but the WebSocket path applies a second transform on top: `buildSubscriptionClient` parses the language-bearing endpoint and swaps the scheme (`https → wss`, `http → ws`, anything else passes through), preserving the `languageCode` query parameter across the swap. The result is a single routing rule — *language is always a query parameter* — that holds identically for HTTP and WebSocket traffic.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L401-L410)

```mermaid
flowchart LR
    A["VendureContext.endpoint<br/>https://shop.example.com/shop-api"] --> B{"languageCode<br/>set?"}
    B -- "no" --> C["endpoint unchanged"]
    B -- "yes (de)" --> D["endpointWithLanguageCode<br/>…/shop-api?languageCode=de"]
    D --> E{"transport?"}
    C --> E
    E -- "HTTP" --> F["HttpLink(endpoint)"]
    E -- "WebSocket" --> G["scheme swap<br/>https→wss / http→ws<br/>(languageCode preserved)"]
```

## The Link Chain: Prepend-by-Concat Builds an Outermost-to-Innermost Stack

The heart of request assembly is `_buildLink`, which composes the header vocabulary as a chain of `AuthLink`s terminating in one `HttpLink`. The construction starts from the terminal link — `HttpLink(context.endpointWithLanguageCode)` — and each configured credential is **prepended** with `.concat(link)`. Because `concat` places the receiver *ahead* of its argument, the last credential added becomes the **outermost** link (the first to touch the request), and the `HttpLink` is always the innermost link that actually performs the network call.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L171-L215)

The assembly order in code is: base `HttpLink` → (if `apiKey`) API-key `AuthLink` → (if `channelToken`) `vendure-token` `AuthLink` → (if `appCheckConfig`) App Check `AuthLink` → (if `token` and not guest) `Bearer` `AuthLink`. Inverting that for **execution** on an outgoing request yields the effective header order shown below — the bearer token is injected first, the API key last, and the `HttpLink` sends.

```mermaid
flowchart LR
    subgraph OUTER["Outermost — executes first"]
        T["AuthLink<br/>Authorization: Bearer &lt;token&gt;<br/>(skipped in guest mode)"]
    end
    subgraph MID["Middle links"]
        AC["AuthLink<br/>App Check header<br/>(default X-Firebase-AppCheck)"]
        CT["AuthLink<br/>vendure-token: &lt;channelToken&gt;"]
        AK["AuthLink<br/>apiKeyHeaderKey: &lt;apiKey&gt;<br/>(default vendure-api-key)"]
    end
    subgraph INNER["Innermost — performs the request"]
        H["HttpLink<br/>POST endpointWithLanguageCode"]
    end
    T --> AC --> CT --> AK --> H
```

Two conditional rules govern whether a link exists at all. The API-key, channel-token, and App Check links are each gated on their field being non-null; the bearer link is gated on `!useVendureGuestSession && token != null`, so a guest-session stack deliberately omits the `Authorization` header. The App Check link additionally enforces its own `required` contract inside `getToken`: if the provider returns null and `required` is true it throws, otherwise it returns null and the header is simply absent.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L188-L212)

The client that wraps this chain is built once, lazily, by `buildDefaultClient`, and its policy is fixed for every operation: `queryRequestTimeout` is **always** `null` (the per-operation budget is enforced elsewhere via `Future.timeout`, never through graphql's stream timeout), and both query and mutate use `FetchPolicy.noCache` with `CacheRereadPolicy.ignoreAll`. The `noCache` posture is a contract, not a default — every Vendure operation is a network round-trip by design.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L130-L169)

## Header Vocabulary: Request-Side Injection and Response-Side Capture

The header vocabulary splits cleanly into what the SDK **sends** and what it **reads back**. The table below enumerates every header the transport touches, its origin, and its direction; the two response-side entries are the ones the auth seam depends on.

| Header | Value source | Direction | Conditional | Origin |
|---|---|---|---|---|
| `Authorization: Bearer <token>` | `context.token` | Request | `!useVendureGuestSession && token != null` | Bearer `AuthLink` |
| App Check (default `X-Firebase-AppCheck`) | `appCheckConfig.tokenProvider()` | Request | `appCheckConfig != null` | App Check `AuthLink` |
| `vendure-token` | `context.channelToken` | Request | `channelToken != null` | Channel `AuthLink` |
| `vendure-api-key` (or custom `apiKeyHeaderKey`) | `context.apiKey` | Request | `apiKey != null` | API-key `AuthLink` |
| Per-call headers | `headers` map argument | Request | always (may be empty) | `HttpLinkHeaders` context entry |
| `vendure-auth-token` | Server session token | **Response** | auth mutations | `mutateWithHeaders` capture |
| `content-type` | Failing response | **Response** (diagnostic) | transport failure | `_failureException` |

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L171-L215)

The response-side capture is what makes native and Firebase authentication work: the Vendure session token rides the `vendure-auth-token` **response header**, not the body, so `mutateWithHeaders` keeps the raw `QueryResult`, reads `HttpLinkResponseContext` from the result context, and returns the decoded data paired with the response headers as a `VendureResponse<T>`. The auth repository then pulls `response.headers['vendure-auth-token']` and persists it through the local token datasource. This is the one path where the body is irrelevant and an absent `expectedDataType` key resolves to null data rather than throwing.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L286-L355)

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L142-L157)

Sources: [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L221-L259)

## Per-Call Assembly: Sanitization, Header Context, and the No-Cache Option

Below the link chain, each operation is assembled by `_executeRaw`, the single choke point every query, mutation, list, and raw call funnels through. It performs three assembly steps in order. First, if a `customFieldsConfig` is present, the document is rewritten by `sanitizeGraphQLQuery`, which injects the configured `customFields` selection into each matching fragment so callers never hand-write custom-field selections. Second, the per-call `headers` map is attached as an `HttpLinkHeaders` context entry, which the innermost `HttpLink` merges onto the request alongside the link-injected auth headers. Third, the document and variables are wrapped in `QueryOptions` or `MutationOptions` with `fetchPolicy: FetchPolicy.noCache`, matching the client-wide policy.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L484-L529)

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L557-L604)

The sanitizer is a fragment-level rewriter: it matches `fragment <name> on <Entity>` for each entity named in the config and, when the fragment does not already select `customFields`, appends a generated `customFields { … }` block (or a bare `customFields` for the `SCALAR_CUSTOM_FIELDS` sentinel). This keeps the request document the caller wrote intact while guaranteeing the custom-field selections the config promises are actually present on the wire.

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L557-L604)

The `query`, `mutate`, and `queryList` surface methods are thin wrappers over `_execute`/`_executeRaw` that differ only in the `isMutation` flag and the decode strategy — `queryList` skips the typed map decode and casts the extracted list elements directly, which is how scalar lists such as `nextOrderStates` ride the same assembly path.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L217-L284)

## The Subscription Payload: The Same Vocabulary, Re-expressed as initialPayload

WebSocket transport does not use `AuthLink`s; instead the auth vocabulary is re-expressed as the socket's `initialPayload`, built by `_buildWebsocketPayload`. The mapping is one-to-one with the HTTP header vocabulary but keyed for the gateway: the API key rides under `context.apiKeyHeaderKey`, the session token rides `Authorization: Bearer …` (again skipped in guest mode), and the channel token rides `vendure-token`. The `SocketClientConfig` also pins `autoReconnect: true`, a 30-second inactivity timeout, and — critically — the `graphqlTransportWs` subprotocol, because Vendure servers close the legacy `graphqlWs` protocol immediately after `connection_init`.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L411-L445)

```mermaid
flowchart TD
    subgraph HTTP["HTTP request headers (AuthLink chain)"]
        H1["Authorization: Bearer"]
        H2["X-Firebase-AppCheck"]
        H3["vendure-token"]
        H4["vendure-api-key"]
    end
    subgraph WS["WebSocket initialPayload (same vocabulary)"]
        W1["Authorization: Bearer"]
        W2["apiKeyHeaderKey: apiKey"]
        W3["vendure-token"]
    end
    H1 -. "same token" .-> W1
    H3 -. "same channel" .-> W3
    H4 -. "same key" .-> W2
```

## Runtime Re-routing: Facade Setters and the Token Lifecycle

The facade exposes static setters — `setAuthToken`, `setLanguageCode`, `setChannelToken`, and `setApiKey` — that mutate the instance's private runtime fields (`_token`, `_languageCode`, `_channelToken`, `_apiKey`, `_apiKeyHeaderKey`). These are the same fields the initializers seed into the `VendureContext` at stack construction, so the facade tracks the current routing state as a session evolves. The context object itself remains immutable; `copyWith` is the mechanism by which a new context (and therefore a new client) is produced from a prior one without disturbing it.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L499-L569)

Token refresh is a separate lifecycle owned by `TokenManager`, which pairs the current token with an expiry and an optional `fetchToken` closure plus its `params`. `getValidToken` returns the cached token while it is fresh and re-invokes the fetcher once the session duration elapses; `refreshToken` forces an immediate fetch. The facade wires this manager only when both a `fetchToken` and `tokenParams` are supplied, and `Vendure.refreshToken` delegates to it — which is how native, Firebase, and custom initializers keep the bearer header current without re-authorizing the whole stack.

Sources: [token_manager.dart](lib/src/vendure/token_manager.dart#L1-L60)

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L577-L584)

## Where the Assembled Request Goes Next

Once assembled, the request leaves through the `VendureDataSource` port — the one contract repositories ride, oblivious to whether the `GraphQLVendureDataSource` adapter or the in-memory adapter fulfills it. The transport library itself (`graphql_plus`) is an implementation detail surfaced only through the `lib/graphql.dart` barrel, so a consumer injecting an `innerClient` names the same fork the SDK resolved. From here, follow the reply through [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution), the failure shapes through [Unified Failure Surface: Error Mapping and HTTP Diagnostics](16-unified-failure-surface-error-mapping-and-http-diagnostics), and the timeout/retry/subscription mechanics through [Timeouts, Transient Retries, and Live Subscription Wiring](17-timeouts-transient-retries-and-live-subscription-wiring). For the header-borne auth flow in practice, see [Auth Group: Header-Borne Tokens, Refresh, and Credential Classification](23-auth-group-header-borne-tokens-refresh-and-credential-classification).

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L1-L88)