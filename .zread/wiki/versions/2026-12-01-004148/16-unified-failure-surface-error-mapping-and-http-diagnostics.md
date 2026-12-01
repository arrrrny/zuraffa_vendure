Every operation this SDK issues — query, mutation, list, header-bearing auth call, or live subscription — can fail in a dozen structurally different ways: a socket never connects, a CDN returns an HTML challenge page, a backend answers `500` with a JSON error, a GraphQL document resolves to an `ErrorResult` union member, a requested root field is simply absent, or a per-operation budget expires mid-flight. Rather than leaking each of these as a distinct exception type the caller must switch over, the transport collapses them all into **one port-level error type**, `VendureDataSourceException`, and — for the subset of failures that actually reached an HTTP response — enriches that single type with just enough diagnostic context (status, content-type, a redacted body excerpt) to tell a Cloudflare interstitial apart from a gateway error after the fact. This page documents that funnel: where each failure shape is detected, how it is normalized, and what diagnostic payload survives to the caller.

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L90-L140), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L104-L119)

## The One Error Type

The outbound port declares a single error contract. The interface documentation states the invariant plainly — *"transport failures, GraphQL errors, and unexpected payload shapes surface as `VendureDataSourceException` (or a subtype); no raw exception escapes the port to callers"* — and the class itself is the materialization of that promise. It is a plain `implements Exception` with four optional diagnostic slots layered on top of the mandatory message and cause: `statusCode`, `contentType`, and `responseBodyExcerpt`. The first two are nullable precisely because a request that never received a response (a DNS failure, a connect error, a timeout) has no status to report; the excerpt is nullable for the same reason. This is the type that both adapters — the real `GraphQLVendureDataSource` and the pure-Dart `InMemoryVendureDataSource` — throw, which is what lets repositories script one `catch` clause and stay oblivious to the transport underneath.

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L1-L13), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L100-L123)

The class's `toString()` is deliberately engineered so that the flattened, human-readable rendering still carries the HTTP context — because a downstream classifier (the auth seam, and third-party consumers like zik_zak) historically read only the message string, never the typed fields. The rendering appends ` [HTTP <status> <content-type>]` when a status is present and ` body: "<excerpt>"` when an excerpt survived, so a log line reads `VendureDataSourceException: GraphQL operation failed: … [HTTP 502 text/html] body: "<html>…502 Bad Gateway…"`.

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L125-L139)

```mermaid
classDiagram
    class VendureDataSourceException {
        +String message
        +Object? cause
        +int? statusCode
        +String? contentType
        +String? responseBodyExcerpt
        +String toString()
    }
    class Exception
    Exception <|-- VendureDataSourceException
    VendureDataSourceException : "null HTTP fields = no response ever arrived"
    VendureDataSourceException : "excerpt = first 512 bytes, credential-redacted"
```

## The Failure Funnel

All four public operations route into a shared execution core, and that core is where normalization happens. `query` and `mutate` call `_execute`, `queryList` calls `_executeRaw` directly, and `mutateWithHeaders` inlines its own variant — but every path passes through `_withinBudget` (the timeout wrapper) and then through the same validation-and-extraction logic. `_executeRaw` sanitizes the document, assembles the request context, dispatches the `QueryOptions`/`MutationOptions` with `noCache`, wraps the future in the budget, and hands the `QueryResult` to `_handleErrors`. `_handleErrors` is the single gatekeeper: it is the only place that inspects `result.hasException`, the only place that checks for a null envelope, and the only place that recognizes the `ErrorResult` typename. The result is that no matter which operation the caller invoked, the shape of the failure they receive is identical.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L447-L529), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L556-L598)

```mermaid
flowchart TD
    A["query / mutate / queryList / mutateWithHeaders"] --> B["_executeRaw: sanitize + dispatch noCache"]
    B --> C["_withinBudget: Future.timeout or pass-through"]
    C --> D["_handleErrors(result, expectedDataType)"]
    D --> E{"result.hasException?"}
    E -- yes --> F["_failureException: flatten + HTTP context"]
    E -- no --> G{"data == null?"}
    G -- yes --> H["No data returned from GraphQL operation"]
    G -- no --> I["extract expected / default payload"]
    I --> J{"extracted null AND not answered-null?"}
    J -- yes --> K["No data returned for expected type + envelope keys"]
    J -- no --> L{"__typename == ErrorResult?"}
    L -- yes --> M["throw payload.message"]
    L -- no --> N["return extracted payload"]
    F --> X["VendureDataSourceException"]
    H --> X
    K --> X
    M --> X
```

The table below is the complete taxonomy of what the funnel can produce. Each row is a distinct detection site, and the right-hand columns show what the caller actually receives — note that only the top three rows (the ones routed through `_failureException`) ever populate the HTTP fields, because only those correspond to a response that physically arrived.

| Failure shape | Detection site | Message form | HTTP fields populated |
|---|---|---|---|
| Network / transport exception (no response) | `_handleErrors` → `_failureException` | `GraphQL operation failed: <exception>` | none — status/content-type/excerpt all null |
| Non-JSON or HTTP-error body (502 HTML, 500 JSON, CDN challenge, empty 204) | `_failureException` via link-exception raw `Response` | `GraphQL operation failed: <exception>` | status + content-type + 512-byte redacted excerpt |
| GraphQL errors on a `200` | `_handleErrors` → `_failureException` via response context | `GraphQL operation failed: <exception>` | status `200` + content-type, no body |
| Per-operation timeout | `_withinBudget` `TimeoutException` | `GraphQL operation timed out after <ms>ms` | none — original cause preserved |
| Null data envelope | `_handleErrors` `data == null` | `No data returned from GraphQL operation` | n/a |
| Absent expected key | `_handleErrors` extracted-null branch | `No data returned for expected type: <x> (envelope keys: […])` | n/a |
| `ErrorResult` union member | `_handleErrors` typename check | the payload's own `message` | n/a |
| Wrong payload shape | `_execute` / `queryList` / `mutateWithHeaders` | `Expected a JSON object/list for <x>, got <runtimeType>` | n/a |

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L564-L598), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L626-L644), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L253-L284)

## HTTP Diagnostics: Recovering Context From a Discarded Body

The hardest failures to diagnose are the ones where the GraphQL JSON parser throws the response body away. When a CDN serves a `502` HTML page, or a gateway returns an empty `204`, `gql_http_link` fails to parse the body and raises a link exception — and the useful evidence (the status, the content-type, the HTML) is exactly what a naive handler would drop. The `_failureException` method exists to recover that evidence from **two independent sources**, because the two failure modes expose their context in different places. A GraphQL error on a `200` yields a `Response`, so the status rides `HttpLinkResponseContext` on the result; a parse/server failure yields no `Response` in the context, but the `gql_http_link` exception itself carries the raw `http.Response` that failed to parse. The method reads both and merges their headers, preferring the context status and falling back to the raw response's status.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L615-L644)

```mermaid
flowchart LR
    subgraph "Source 1: response context"
      RC["HttpLinkResponseContext"] --> S1["statusCode + headers"]
    end
    subgraph "Source 2: link exception"
      LE["linkException"] --> RO["_responseOf: structural .response read"]
      RO --> S2["http.Response: statusCode + headers + bodyBytes"]
    end
    S1 --> M["merge headers; status = context ?? raw"]
    S2 --> M
    M --> E["VendureDataSourceException(status, contentType, excerpt)"]
    S2 --> RB["_redactBodyExcerpt(bodyBytes)"]
    RB --> E
```

The structural read in `_responseOf` is intentionally defensive: it casts the link exception to `dynamic` and probes for a `.response` field inside a `try`/`on NoSuchMethodError`. On older `gql_http_link` resolutions the field is absent (a bare `ResponseFormatException` with the body already lost), and on a `NetworkException` no response ever existed — in both cases the excerpt simply stays null rather than throwing a second, masking error. This is what keeps the "no response" contract intact: a pure transport failure surfaces with all three HTTP fields null and the original `OperationException` preserved as the cause.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L646-L661)

### The 512-Byte, Credential-Redacted Excerpt

The body excerpt is capped at the first 512 bytes and then scrubbed of credential-shaped substrings before it can ever reach a log span. Two patterns drive the redaction: a JWT pattern matching the three-base64url-segment shape (`eyJ…`), and a labeled-secret pattern matching `bearer`/`authorization`/`token`/`api-key`/`password`/`secret` followed by a value of eight or more characters. The decode is lossy (`allowMalformed: true`) so a truncated multi-byte character at the 512-byte boundary never throws, and the redaction replaces a JWT with `[redacted-jwt]` and a labeled secret with `<label>[redacted]`. The practical effect is that a failing response body containing `Authorization: Bearer sk_live_…` and an inline `token=$jwt` reaches the operator with both secrets masked, while the surrounding HTML — the `502 Bad Gateway` marker that identifies the failure class — survives intact.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L600-L613), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L663-L677)

## Timeout as a First-Class Failure

A per-operation budget expiry is not a special case bolted on afterward — it is folded into the same single-type contract by `_withinBudget`. When the context carries a `timeout`, the request future is wrapped in `Future.timeout`; on expiry the `TimeoutException` is caught and re-thrown as a `VendureDataSourceException` whose message reads `GraphQL operation timed out after <ms>ms` and whose `cause` is the original timeout. When the context carries no timeout, the future passes straight through. Crucially, the budget is enforced here via `Future.timeout` and **not** through graphql's `queryRequestTimeout` — that client option is pinned to `null` deliberately, because a `Stream.timeout` on the response stream fires a synthetic timeout and then lets the late real response double-complete the query manager's completer (the `Bad state: Future already completed` storm). `Future.timeout` cancels its timer the instant the request settles and drops a late response silently, which is why a quiet stream now surfaces one clean exception with zero unhandled async errors. The retry and subscription-lifecycle mechanics that surround this budget are covered separately.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L531-L554), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L139-L169)

## Credential Classification: The Auth Seam's Second Normalization

One repository layer re-normalizes the unified failure for its own vocabulary. The auth repository wraps `authenticate` and `login` in a `try`/`on VendureDataSourceException` that runs the message through `AuthErrorClassifier.describe`, producing a `VendureDataSourceException` whose message is prefixed `Invalid credentials: …` whenever the original text reads as an authentication failure. The classifier is pure Dart and vocabulary-driven: `isInvalidCredentials` lowercases the message and checks whether it contains any of `invalid`, `unauthorized`, `credentials`, or `authentication`; `describe` applies the prefix for matches and passes non-auth messages through unchanged (and substitutes a fixed "No error message returned from server" string for an empty message). This means a caller of the auth use cases sees a stable, classified message regardless of whether the underlying failure was an `ErrorResult` payload, a GraphQL error, or a transport fault — the classification rides on the message string, which is exactly why the exception's `toString()` is engineered to keep the message readable.

Sources: [auth_error_classifier.dart](lib/src/vendure/auth_error_classifier.dart#L1-L38), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L53-L55), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L264-L266)

| Classifier input (lowercased contains) | `describe` output |
|---|---|
| `invalid` / `unauthorized` / `credentials` / `authentication` | `Invalid credentials: <original message>` |
| any other non-empty message | `<original message>` (unchanged) |
| null or empty | `Invalid credentials: No error message returned from server` |

## "No Data" Is Not One Failure — It Is Three

The most subtle part of the failure surface is distinguishing an *answer of null* from a *missing key* from a *missing envelope*, because a guest session's `activeOrder: null` is the ordinary, correct Vendure reply and must not be treated as an error. The funnel resolves this with three cooperating helpers. When the caller names an explicit `expectedDataType` and that key resolves to null, it remains a failure — the caller named a key and did not get it — and the message is enriched by `_envelopeKeysSuffix` with the envelope's own keys, turning a previously opaque `No data returned for expected type: x` into a one-glance diagnosis of a stale or misspelled name. When the caller omits `expectedDataType` (the tolerant default), `_defaultAnsweredNull` recognizes that any envelope key other than the injected `__typename` is a root field the server *answered*, so a null there is a reply, not a fault. The human-readable naming of the null case is handled by `_describeExpectedType`, which renders a null type as `the whole envelope` rather than the literal string `null`. The dot-path navigation and single-root-field heuristic that feed these helpers are documented on the envelope-extraction page.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L694-L743), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L579-L589)

## Parity in the In-Memory Double

The failure contract is not exclusive to the HTTP adapter — the in-memory datasource throws the same `VendureDataSourceException` for the same shapes, which is what makes offline scripted tests faithful to production failure handling. It exposes a single `error` injection seam: when set, every operation throws that pre-built exception instead of returning the scripted payload. Its wrong-shape guards (`Expected a JSON object/list for …`) mirror the real adapter's messages verbatim, and its `mutateWithHeaders` honors the same header-only contract — an unscripted key resolves to null data rather than throwing, because on that seam the session token rides the response header and the body is irrelevant. A test therefore scripts either a payload or a failure and asserts against the identical type the device path produces.

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L47-L51), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L109-L126), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L205-L218)

## What the Tests Pin Down

The failure surface is verified by two concentrated test groups in the datasource suite. The **H-group** drives real local HTTP servers that return non-JSON and error bodies, asserting that a `502` HTML page surfaces status `502`, content-type `text/html`, and a ≤512-byte excerpt that contains the `502 Bad Gateway` marker but not the page tail; that a `500` JSON body surfaces through the `mutateWithHeaders` path; that a GraphQL error on a `200` carries the context status but no body; that the excerpt is redacted of bearer tokens and JWTs; and that a pure transport failure keeps all HTTP fields null with the cause preserved. The **G-group** and **T-group** pin the message-level behaviors: an `ErrorResult` typename surfaces its own `message`, a GraphQL error maps to `GraphQL operation failed`, a null envelope maps to `No data returned`, and a quiet stream past the budget surfaces a clean `timed out` exception with zero unhandled async errors.

Sources: [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L593-L764), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L389-L458), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L153-L196)

| Test | Pins down |
|---|---|
| H1 | `502` HTML → status, content-type, ≤512-byte excerpt, `[HTTP 502` in `toString()` |
| H2 | `500` JSON via `mutateWithHeaders` → status/body surfaced |
| H3 | GraphQL error on `200` → context status, null body |
| H4 | Excerpt redaction — no bearer token, no JWT |
| H5 | No-response transport failure → null HTTP fields, cause preserved |
| G4 | `ErrorResult` typename → its `message` as the failure |
| G5 | GraphQL error → `GraphQL operation failed`, no raw escape |
| G6 | Null data → `No data returned from GraphQL operation` |
| T5 / T7 | Quiet stream past budget → clean `timed out`, zero unhandled errors |

## Where to Go Next

The failure surface is the terminal stage of the transport; the stages that precede it are documented separately. To see how the request that fails is assembled — endpoint routing, the header vocabulary, and the link chain — read [Request Assembly: Endpoint Routing, Header Vocabulary, and Link Chain](14-request-assembly-endpoint-routing-header-vocabulary-and-link-chain). To understand how a successful response is unwrapped before the failure checks run — the `{data: {<root>: …}}` envelope and dot-path root-field resolution — read [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution). For the timeout budget's surrounding machinery and the live subscription transport, read [Timeouts, Transient Retries, and Live Subscription Wiring](17-timeouts-transient-retries-and-live-subscription-wiring). For the full auth-token lifecycle that the credential classifier feeds into, read [Auth Group: Header-Borne Tokens, Refresh, and Credential Classification](23-auth-group-header-borne-tokens-refresh-and-credential-classification). To see the one-contract/two-adapters posture that makes this a single error type, read [The Outbound Port: One Contract, Two Adapters](12-the-outbound-port-one-contract-two-adapters), and for the complete verification landscape read [Test Suite Map: What Each Suite Pins Down](26-test-suite-map-what-each-suite-pins-down).