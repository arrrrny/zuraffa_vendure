The Auth Group is the commerce seam's identity layer: it opens a customer session, extracts the **session token that Vendure delivers in an HTTP response header rather than the GraphQL body**, keeps that token alive across a long-lived session, and classifies every authentication failure into a single credential vocabulary. This page dissects those three concerns — **header-borne token extraction**, **token lifecycle and refresh**, and **credential classification** — as they are implemented across the operation group, the repository, the use cases, and the transport port. It is an explanation for advanced developers who already understand the layered structure and the transport mechanics; for the entry-point initializers that *consume* these mechanics, see [Opening a Customer Session: Native, Firebase, Custom, and API-Key Entry Points](3-opening-a-customer-session-native-firebase-custom-and-api-key-entry-points).

## The Auth Group Surface

`AuthOperations` is the public face of the group, and it is deliberately thin: every method constructs a use case, executes it against the injected `AuthRepository`, and unwraps the zuraffa `Result` back into the source SDK's `Future<T>` contract — success yields the value, failure rethrows the underlying cause. The group bundles three distinct capability clusters that share one repository but behave very differently at the transport boundary.

| Capability | Methods | Transport path | Body vs. header |
|---|---|---|---|
| **Session authentication** | `authenticate`, `authenticateFirebase`, `login`, `logout` | `dataSource.mutate` | Body (`AuthenticationResult` / `NativeAuthenticationResult` / `Success`) |
| **Token extraction** | `getToken`, `getTokenFirebase` | `dataSource.mutateWithHeaders` | **Header** (`vendure-auth-token`) |
| **Account lifecycle** | `registerCustomerAccount`, `refreshCustomerVerification`, `verifyCustomerAccount`, `updateCustomerPassword`, `requestUpdateCustomerEmailAddress`, `updateCustomerEmailAddress`, `requestPasswordReset`, `resetPassword` | `dataSource.mutate` | Body (sealed result unions) |

The two `getToken*` methods are the only ones that touch the header seam, and they are the reason the port exposes a dedicated `mutateWithHeaders` contract. The `getTokenFetcher` and `getTokenFirebaseFetcher` getters adapt those two methods into the `TokenFetcher` closure shape the facade wires into the token lifecycle, closing the loop between "authenticate once" and "refresh forever."

Sources: [auth_operations.dart](lib/src/domain/operations/auth_operations.dart#L30-L107), [auth_repository.dart](lib/src/domain/repositories/auth_repository.dart#L9-L109)

## Layered Anatomy: From Facade to Header

The Auth Group is a clean-architecture stack assembled once by the facade and then reused. The facade builds a `GraphQLVendureDataSource`, wraps a `TokenManager` in a `TokenLocalDataSource`, and injects both into `DataAuthRepository`; the repository is then wrapped by `AuthOperations`. Each `getToken*` call flows down through a use case to the repository, which calls the port's `mutateWithHeaders` and reads the token out of the returned `VendureResponse.headers` map.

```mermaid
flowchart TD
    subgraph Facade["Vendure facade"]
        A["AuthOperations<br/>getToken / getTokenFirebase"]
        TM["TokenManager<br/>(fetchToken, params, expiry)"]
        TLD["TokenLocalDataSource<br/>(wraps TokenManager)"]
    end
    subgraph Domain["Domain layer"]
        UC["GetTokenUseCase<br/>GetTokenFirebaseUseCase"]
        AR["AuthRepository<br/>(abstract contract)"]
    end
    subgraph Data["Data layer"]
        DAR["DataAuthRepository<br/>reads response.headers[tokenName]"]
    end
    subgraph Port["Outbound port"]
        MWH["VendureDataSource.mutateWithHeaders<br/>returns VendureResponse<T>"]
    end
    A --> UC --> AR --> DAR
    DAR --> MWH
    MWH -->|"VendureResponse(data, headers)"| DAR
    DAR -->|"setToken(token)"| TLD --> TM
    TM -.->|"fetchToken closure"| A
```

The critical design decision is that the repository — not the operation group and not the transport — owns header extraction. `DataAuthRepository.getToken` calls `mutateWithHeaders`, pulls `response.headers[tokenName]` (default `vendure-auth-token`), and persists a non-null token through the local datasource before returning it. This keeps the header vocabulary out of the operation group's concern and lets the transport stay a pure "execute a document, hand back data plus headers" seam.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L407-L418), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L221-L259), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L67-L76)

## Header-Borne Tokens: The `vendure-auth-token` Seam

Vendure's session token does not ride the GraphQL response body — it arrives as the `vendure-auth-token` HTTP response header. The port models this with `mutateWithHeaders`, which returns a `VendureResponse<T>` pairing the decoded `data` with the raw `headers` map. The contract is explicit that the body is *irrelevant* on this path: `data` is nullable, and an absent `expectedDataType` key resolves to `null` data rather than throwing, because a token-exchange server may answer the mutation with only a `__typename`. This is a deliberate port of the source SDK's `extractResponseHeaders` behavior, and it is regression-locked by a test that seeds only a header and asserts the token is captured without a "No data returned" error.

| Concern | `mutate` (body path) | `mutateWithHeaders` (header path) |
|---|---|---|
| Return type | `Future<T>` | `Future<VendureResponse<T>>` |
| Body required? | Yes — extracts `expectedDataType` | No — `data` nullable |
| Missing `expectedDataType` key | Throws | Returns `null` data + headers |
| Used by | `authenticate`, `login`, account lifecycle | `getToken`, `getTokenFirebase` |
| Header source | n/a | `HttpLinkResponseContext.headers` |

The GraphQL adapter populates the header map from the link response context, converting each entry to a string; the in-memory adapter exposes a `responseHeaders` map that tests seed directly. Both adapters converge on the same `VendureResponse` shape, so the repository's extraction logic is transport-agnostic.

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L142-L157), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L287-L345), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L185-L239), [facade_suite_test.dart](test/facade_suite_test.dart#L221-L248)

## Token Lifecycle and Refresh

The `TokenManager` is the lifecycle engine: it holds the current token, computes an expiry from a configurable `sessionDuration` (default 365 days, one hour for Firebase), and optionally carries a `TokenFetcher` closure plus its `params`. `getValidToken` is the lazy-refresh primitive — if the token is absent or expired, it invokes the fetcher with the stored params and re-stamps the expiry; otherwise it returns the cached token. `refreshToken` is the eager path, calling the fetcher with caller-supplied params and throwing if no fetcher is configured or the fetcher returns null.

```mermaid
sequenceDiagram
    participant Caller
    participant TM as TokenManager
    participant F as TokenFetcher
    participant Auth as AuthOperations
    Caller->>TM: getValidToken()
    alt token present and not expired
        TM-->>Caller: cached token
    else token missing or expired
        TM->>F: fetchToken(params)
        F->>Auth: getToken(username, password)
        Auth-->>F: token from vendure-auth-token header
        F-->>TM: token
        TM->>TM: setToken + new expiry
        TM-->>Caller: fresh token
    end
```

The fetcher closure is produced by the operation group's `getTokenFetcher` / `getTokenFirebaseFetcher` getters, which adapt the `getToken*` methods into the `TokenFetcher` signature. The facade wires this closure into the `TokenManager` only when both `fetchToken` and `tokenParams` are present; otherwise it falls back to a bare `TokenManager` with no fetcher, and `getValidToken` returns null. A static `Vendure.refreshToken(params)` exposes the eager refresh to callers, throwing a `StateError` when no manager was configured. The `TokenLocalDataSource` is the seam the app replaces with a durable adapter — the default wraps the in-memory `TokenManager`, and the raw manager is reachable for advanced closure construction.

Sources: [token_manager.dart](lib/src/vendure/token_manager.dart#L1-L59), [token_local_datasource.dart](lib/src/data/datasources/local/token_local_datasource.dart#L1-L41), [auth_operations.dart](lib/src/domain/operations/auth_operations.dart#L93-L107), [vendure.dart](lib/src/vendure/vendure.dart#L577-L584)

## Credential Classification

Two classification mechanisms coexist, and they operate at different layers. The **sealed result unions** classify *successful* GraphQL responses that carry an error variant in the body: `AuthenticationResult` dispatches on `runtimeType` to `CurrentUser`, `InvalidCredentialsError`, or `NotVerifiedError`, while `NativeAuthenticationResult` adds `NativeAuthStrategyError` to that set. These are wire-level discriminators — the server returns a typed error object, and `fromJson` resolves it to the matching sealed subclass.

The **`AuthErrorClassifier`** handles the complementary case: a transport-level `VendureDataSourceException` whose *message* reads as an authentication failure. It lowercases the message and checks it against a fixed vocabulary — `invalid`, `unauthorized`, `credentials`, `authentication` — and, on a match, rewrites the message to `Invalid credentials: <message>`. `DataAuthRepository` applies this classifier to `authenticate` (via `_classified`) and `login` (inline), so a credential-shaped error payload surfaces uniformly regardless of which auth mutation produced it.

| Layer | Mechanism | Trigger | Output |
|---|---|---|---|
| Wire body | Sealed union `fromJson` | `runtimeType` discriminator | Typed error subclass |
| Transport | `AuthErrorClassifier` | Message vocabulary match | `Invalid credentials: …` message |

This dual approach means callers get a typed result when the server answers with a structured error, and a normalized message when the failure is a raw transport exception — one consistent credential story across both paths.

Sources: [authentication_result.dart](lib/src/domain/entities/authentication_result/authentication_result.dart#L8-L28), [native_authentication_result.dart](lib/src/domain/entities/native_authentication_result/native_authentication_result.dart#L8-L30), [auth_error_classifier.dart](lib/src/vendure/auth_error_classifier.dart#L1-L39), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L40-L96), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L261-L268)

## Credential Entry Points and the Fetcher Loop

The Auth Group's token mechanics are consumed by the facade's initializers, each of which authenticates once to obtain an initial token and then wires a fetcher so the `TokenManager` can refresh it. Native auth builds a fetcher over `_nativeAuthToken` (which spins up a throwaway auth-only stack and calls `getToken`); Firebase auth builds one over `_firebaseAuthToken` (calling `getTokenFirebase`); custom auth accepts a caller-supplied `TokenFetcher` directly; API-key auth configures no token manager at all, since the key rides a static header. The `_finalizeInitialization` guard accepts any of guest, token, api-key, or token-manager stacks as valid.

| Initializer | Initial token source | Refresh fetcher | Session default |
|---|---|---|---|
| `initializeWithNativeAuth` | `_nativeAuthToken` → `getToken` | `_nativeAuthToken` closure | 365 days |
| `initializeWithFirebaseAuth` | `_firebaseAuthToken` → `getTokenFirebase` | `_firebaseAuthToken` closure | 1 hour |
| `initializeWithCustomAuth` | caller `fetchToken(tokenParams)` | caller `fetchToken` | 365 days |
| `initializeWithApiKey` | none (static header) | none | n/a |

The header that carries the session token on outbound requests is assembled by the transport's link chain: `Authorization: Bearer <token>` when a token is present and guest sessions are disabled, alongside the `vendure-token` channel header and the api-key header. This is the symmetric counterpart to the inbound `vendure-auth-token` extraction — the same token the repository captured from the response header is what the link chain later emits as the bearer credential.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L443-L493), [vendure.dart](lib/src/vendure/vendure.dart#L642-L669), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L171-L215)

## Verification and Next Steps

The facade suite pins the two load-bearing behaviors of this group: that `authenticate` sends the native mutation with the right variables and `expectedDataType`, and that `getTokenFirebase` captures the header token even when the body is empty. Together with the classifier's vocabulary test surface, these lock the header-borne contract against regression.

To go deeper on the surrounding mechanics, continue with [The Outbound Port: One Contract, Two Adapters](12-the-outbound-port-one-contract-two-adapters) for the full `VendureDataSource` contract, [Request Assembly: Endpoint Routing, Header Vocabulary, and Link Chain](14-request-assembly-endpoint-routing-header-vocabulary-and-link-chain) for how the bearer token is emitted, and [Sealed Result Unions and Wire Discriminator Dispatch](19-sealed-result-unions-and-wire-discriminator-dispatch) for the `runtimeType` dispatch pattern. For the initializer-level entry points that consume this group, see [Opening a Customer Session: Native, Firebase, Custom, and API-Key Entry Points](3-opening-a-customer-session-native-firebase-custom-and-api-key-entry-points).