In a Vendure storefront, every personalized commerce flow begins with an **open customer session**. Opening a session binds your application to a Vendure `shop-api` endpoint, supplies the credentials or access token that Vendure expects, and prepares the `Vendure` facade so that subsequent GraphQL queries and mutations automatically carry the right authentication headers. This page walks you through the four primary ways to open a customer session—**Native (username and password)**, **Firebase (UID and JWT)**, **Custom token providers**, and **API-Key / Guest access**—and shows you how tokens are captured, stored, refreshed, and inspected during the lifetime of the SDK.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L35-L78), [README.md](README.md#L35-L80)

## How Customer Sessions Work in This SDK
Before choosing an entry point, it helps to understand two architectural facts about how the `vendure` package handles authentication. First, the `Vendure` class acts as a **process-wide facade and singleton**: calling any static initializer constructs the outbound `GraphQLVendureDataSource` over a `VendureContext`, wires a `TokenManager` for session lifetime tracking, initializes the `DataAuthRepository` and `DataCustomerRepository`, and stores the resulting instance in `Vendure._instance`. Second, Vendure delivers session tokens in one of two places depending on the mutation used: the native `authenticate` and Firebase `authenticate` mutations can return a typed `AuthenticationResult` in the GraphQL response **body**, while Vendure also places the active session token in the **`vendure-auth-token` HTTP response header**. Header-based token extraction is a first-class operation in the SDK, executed through `VendureDataSource.mutateWithHeaders` so that even when the response body is empty or contains only `__typename`, the session token in the response header is captured and saved into `TokenLocalDataSource` and `TokenManager`.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L84-L98), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L12-L34), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L21-L38), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L221-L259)

When an outbound request is made, `GraphQLVendureDataSource` builds a chained link pipeline from `VendureContext`. If an **API key** is present, it attaches an `AuthLink` using `apiKeyHeaderKey` (which defaults to `vendure-api-key`). If a **channel token** is present, it attaches an `AuthLink` with header `vendure-token`. If Firebase App Check is configured, it attaches an `AuthLink` using `appCheckConfig.headerName` (default `X-Firebase-AppCheck`). Finally, unless `useVendureGuestSession` is `true`, any non-null session `token` is attached as an `Authorization: Bearer <token>` header. Live WebSocket subscriptions follow the exact same rules by passing the API key, `Bearer` token, and `vendure-token` inside the socket's `initialPayload`.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L171-L215), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L431-L445)

## Choosing Your Session Entry Point
The table below compares the entry points available on the `Vendure` facade and the `vendure.auth` operation group so you can pick the right method for your application's identity architecture.

| Entry Point / Method | Required Inputs | How the Session Token Is Obtained | Default `sessionDuration` | Best Used For |
|---|---|---|---|---|
| `Vendure.initializeWithNativeAuth` | `endpoint`, `username`, `password` | Calls `auth.getToken` to read `vendure-auth-token` response header before resolving | `365 days` | Standard email/username and password login |
| `Vendure.initializeWithFirebaseAuth` | `endpoint`, `uid`, `jwt` | Calls `auth.getTokenFirebase` (`firebase` input) to read `vendure-auth-token` response header | `1 hour` | Mobile/web apps authenticated via Firebase Auth |
| `Vendure.initializeWithCustomAuth` | `endpoint`, `fetchToken`, `tokenParams` | Invokes your `TokenFetcher(params)` closure upfront and on refresh | `365 days` | SSO, OAuth2, biometric, or custom backend token exchange |
| `Vendure.initializeWithApiKey` | `endpoint`, `apiKey`, `apiKeyHeaderKey?` | Sends `apiKey` in request header (`vendure-api-key` by default) | None | Server-to-server scripts, admin guards, fixed channel keys |
| `Vendure.initialize` (Guest / Pre-set) | `endpoint`, `useVendureGuestSession: true` or `token` / `fetchToken` | Runs unauthenticated as a guest or uses a pre-issued token | `365 days` | Browsing public catalogs or starting a guest cart |

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L100-L344), [token_manager.dart](lib/src/vendure/token_manager.dart#L1-L36), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L21-L42)

## Step-by-Step Session Initialization Flow
Every initializer follows a deliberate sequence: check that initialization is not already in progress (`_initializing` guard), acquire the session token if the chosen strategy requires one, assemble the `VendureContext` and `GraphQLVendureDataSource`, construct `DataAuthRepository` and `DataCustomerRepository` over that datasource, and run `_finalizeInitialization` to verify that the stack holds a valid token, API key, guest flag, or token manager (and optionally ping `query { __typename }`).

```mermaid
flowchart TD
    Start["Call Initializer"] --> Guard{"_initializing == true?"}
    Guard -->|Yes| ErrInit["Throw StateError"]
    Guard -->|No| Strategy{"Entry Point?"}
    Strategy -->|Native Auth| Native["Call getToken(username, password)\nvia mutateWithHeaders"]
    Strategy -->|Firebase Auth| Firebase["Call getTokenFirebase(uid, jwt)\nvia mutateWithHeaders"]
    Strategy -->|Custom Auth| Custom["Call fetchToken(tokenParams)"]
    Strategy -->|API Key| ApiKey["Use apiKey directly"]
    Strategy -->|Guest / Token| Guest["Use token or guest flag"]
    Native --> Store1["Save token to TokenManager"]
    Firebase --> Store1
    Custom --> Store1
    ApiKey --> Stack["Build VendureContext &\nGraphQLVendureDataSource"]
    Guest --> Stack
    Store1 --> Stack
    Stack --> Finalize["_finalizeInitialization"]
    Finalize --> Check["Valid credential present?"]
    Check -->|No| ErrCred["Throw Exception"]
    Check -->|Yes| Return["Store singleton & return Vendure"]
```

### 1. Opening a Session with Native Username and Password
To open a session directly from a customer's username and password, call **`Vendure.initializeWithNativeAuth`**. Under the hood, this initializer first builds a temporary stack to call `stack.auth.getToken(username: username, password: password)`. That call executes `authenticateMutation` (`mutation Authenticate($username: String!, $password: String!)` with `native: { username: $username, password: $password }`) via `mutateWithHeaders`, extracts the string value from the `vendure-auth-token` response header, and saves it into `TokenLocalDataSource`. Once the initial token is captured, `initializeWithNativeAuth` constructs the permanent `Vendure` stack with a `fetchToken` closure that re-runs `_nativeAuthToken` using `params['username']` and `params['password']`, stores `tokenParams: {'username': username, 'password': password}`, and sets `sessionDuration` (defaulting to `365 days`).

```dart
import 'package:vendure/vendure.dart';

final vendure = await Vendure.initializeWithNativeAuth(
  endpoint: 'https://shop.example.com/shop-api',
  username: 'customer@example.com',
  password: 'secure-password',
  languageCode: 'en',
  channelToken: 'default-channel-token',
);

// The session token captured from the 'vendure-auth-token' response header:
print('Active session token: ${vendure.token}');
```

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L146-L206), [vendure.dart](lib/src/vendure/vendure.dart#L443-L470), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L221-L239), [authenticate_mutation.dart](lib/src/mutations/authenticate_mutation.dart#L1-L26)

If you initialize the facade first (for example, as a guest) and want to authenticate a customer later at runtime, the **`vendure.auth`** group gives you three native entry methods. **`vendure.auth.authenticate(username, password)`** sends `authenticateMutation` through `dataSource.mutate` and returns an **`AuthenticationResult`** sealed class (`CurrentUser`, `InvalidCredentialsError`, or `NotVerifiedError`). **`vendure.auth.getToken(username, password)`** sends the same mutation through `mutateWithHeaders` and returns the nullable token string from the response header. **`vendure.auth.login(username, password, rememberMe)`** invokes `loginMutation`, which returns a **`NativeAuthenticationResult`** sealed class (`CurrentUser`, `InvalidCredentialsError`, `NotVerifiedError`, or `NativeAuthStrategyError`).

| Runtime Auth Method | Return Type | GraphQL Root Field | Sealed Union Variants |
|---|---|---|---|
| `vendure.auth.authenticate(username, password)` | `Future<AuthenticationResult>` | `authenticate` (`native`) | `CurrentUser`, `InvalidCredentialsError`, `NotVerifiedError` |
| `vendure.auth.getToken(username, password, tokenName?)` | `Future<String?>` | `authenticate` (header `vendure-auth-token`) | Returns header token string or `null` |
| `vendure.auth.login(username, password, rememberMe?)` | `Future<NativeAuthenticationResult>` | `login` | `CurrentUser`, `InvalidCredentialsError`, `NotVerifiedError`, `NativeAuthStrategyError` |

Sources: [auth_operations.dart](lib/src/domain/operations/auth_operations.dart#L35-L77), [auth_operations.dart](lib/src/domain/operations/auth_operations.dart#L109-L125), [authentication_result.dart](lib/src/domain/entities/authentication_result/authentication_result.dart#L8-L28), [native_authentication_result.dart](lib/src/domain/entities/native_authentication_result/native_authentication_result.dart#L8-L30), [login_mutation.dart](lib/src/mutations/login_mutation.dart#L1-L29)

### 2. Opening a Session with Firebase Authentication
When your application uses Firebase Authentication, **`Vendure.initializeWithFirebaseAuth`** opens the customer session by passing the user's `uid` and Firebase `jwt` (JSON Web Token). Similar to native authentication, it builds a temporary stack and calls `stack.auth.getTokenFirebase(uid: uid, jwt: jwt)`, which executes `firebaseAuthMutation` (`mutation FirebaseAuth($uid: String!, $jwt: String!)` with `firebase: { uid: $uid, jwt: $jwt }`) through `mutateWithHeaders` and extracts the `vendure-auth-token` header. A key design detail in `mutateWithHeaders` is that it **does not require a data field in the GraphQL response body** when extracting response headers; if a Firebase token-exchange endpoint replies with only `{"data": {"__typename": "Mutation"}}` and places the session token in the header, `initializeWithFirebaseAuth` succeeds cleanly. Notice also that `initializeWithFirebaseAuth` defaults `sessionDuration` to **`1 hour`** (`const Duration(hours: 1)`), reflecting the shorter lifetime of Firebase ID tokens.

```dart
import 'package:vendure/vendure.dart';

final vendure = await Vendure.initializeWithFirebaseAuth(
  endpoint: 'https://shop.example.com/shop-api',
  uid: firebaseUser.uid,
  jwt: await firebaseUser.getIdToken(),
  // Optional Firebase App Check enforcement header (X-Firebase-AppCheck):
  appCheckConfig: AppCheckConfig(
    tokenProvider: () async => 'app-check-token',
    required: true,
  ),
);
```

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L208-L268), [vendure.dart](lib/src/vendure/vendure.dart#L472-L493), [data_auth_repository.dart](lib/src/data/repositories/data_auth_repository.dart#L241-L259), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L286-L355), [firebase_auth_mutation.dart](lib/src/mutations/firebase_auth_mutation.dart#L1-L25)

### 3. Opening a Session with a Custom Token Provider
If your application manages identity through a custom backend, SSO provider, or device-level secure enclave, **`Vendure.initializeWithCustomAuth`** lets you supply your own **`TokenFetcher`** function (`typedef TokenFetcher = Future<String?> Function(Map<String, dynamic> params)`) alongside a `tokenParams` map. The initializer immediately awaits `fetchToken(tokenParams)` and throws an `Exception('Failed to fetch token')` if the closure returns `null`. It then binds both your `fetchToken` closure and `tokenParams` into the facade's `TokenManager`, enabling automatic token refresh via **`await Vendure.refreshToken(params)`** whenever you need to rotate credentials mid-session. If you want to reuse the SDK's built-in header-extraction closures as your custom fetcher, you can pass **`vendure.auth.getTokenFetcher`** (for native credentials) or **`vendure.auth.getTokenFirebaseFetcher`** (for Firebase `uid` and `jwt` credentials).

```dart
import 'package:vendure/vendure.dart';

// Define your own token fetcher (e.g., calling your identity microservice):
Future<String?> myTokenFetcher(Map<String, dynamic> params) async {
  final userId = params['userId'] as String;
  return 'custom-session-token-for-$userId';
}

final vendure = await Vendure.initializeWithCustomAuth(
  endpoint: 'https://shop.example.com/shop-api',
  fetchToken: myTokenFetcher,
  tokenParams: {'userId': 'usr_123'},
  sessionDuration: const Duration(minutes: 30),
);

// Explicitly refresh the token at runtime using the TokenManager:
await Vendure.refreshToken({'userId': 'usr_123'});
```

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L270-L311), [vendure.dart](lib/src/vendure/vendure.dart#L577-L584), [token_manager.dart](lib/src/vendure/token_manager.dart#L1-L30), [auth_operations.dart](lib/src/domain/operations/auth_operations.dart#L93-L107)

### 4. Opening an API-Key, Guest, or Pre-Authenticated Session
For server-to-server integrations, trusted administrative scripts, or storefronts that restrict access by channel API key rather than customer login, **`Vendure.initializeWithApiKey`** configures the facade without performing a user authentication mutation. Instead, it passes `apiKey` and `apiKeyHeaderKey` (defaulting to `'vendure-api-key'`) into `VendureContext`, where `GraphQLVendureDataSource` prepends an `AuthLink` that attaches the API key to every outbound HTTP request. After assembling the stack, `initializeWithApiKey` runs a lightweight connection check (`query { __typename }`) to confirm the endpoint is reachable. Alternatively, passing **`useVendureGuestSession: true`** (or a pre-existing `token` / `fetchToken` pair) to **`Vendure.initialize`** creates an anonymous guest session in which Vendure issues a guest customer identity for an active order while omitting the `Authorization: Bearer` header from HTTP and WebSocket requests.

```dart
import 'package:vendure/vendure.dart';

// Server-to-server / API-key protected channel:
final vendure = await Vendure.initializeWithApiKey(
  endpoint: 'https://shop.example.com/shop-api',
  apiKey: 'my-secret-api-key',
  apiKeyHeaderKey: 'vendure-api-key',
);

// Or open an anonymous guest session to build a guest cart:
final guestVendure = await Vendure.initialize(
  endpoint: 'https://shop.example.com/shop-api',
  useVendureGuestSession: true,
);
```

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L103-L144), [vendure.dart](lib/src/vendure/vendure.dart#L313-L344), [vendure.dart](lib/src/vendure/vendure.dart#L642-L669), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L171-L215)

## Inspecting the Active Session and Customer Identity
Once a session is open, you can verify who is signed in and which Vendure channel is active using the **`vendure.customer`** operation group. **`vendure.customer.getCurrentUser()`** runs `getCurrentUserQuery` (`query getCurrentUser { me { id identifier channels { id token code } } }`) and decodes the `me` field into a **`CurrentUser?`** entity. **`vendure.customer.getActiveCustomer()`** runs `getActiveCustomerQuery` (`query GetActiveCustomer { activeCustomer { ...Customer } }`) and decodes the `activeCustomer` field into a **`Customer?`** entity containing profile details such as `id`, `firstName`, `lastName`, and `emailAddress`. **`vendure.customer.getActiveChannel()`** queries `activeChannel` and returns the active **`Channel`** entity. If you need to subscribe to live changes to the customer record while the session is open, **`vendure.customer.activeCustomerStream()`** (or `vendure.activeCustomerStream(includeInitialValue: true)`) opens a WebSocket subscription to `activeCustomerStream`.

```dart
// Inspect the authenticated user and customer profile:
final user = await vendure.customer.getCurrentUser();
print('Signed in as: ${user?.identifier} (ID: ${user?.id})');

final customer = await vendure.customer.getActiveCustomer();
print('Customer email: ${customer?.emailAddress}');

final channel = await vendure.customer.getActiveChannel();
print('Active channel: ${channel.code}');
```

Sources: [customer_operations.dart](lib/src/domain/operations/customer_operations.dart#L20-L30), [data_customer_repository.dart](lib/src/data/repositories/data_customer_repository.dart#L23-L54), [get_current_user_query.dart](lib/src/queries/get_current_user_query.dart#L1-L14), [get_active_customer_query.dart](lib/src/queries/get_active_customer_query.dart#L1-L12), [customer_fragment.dart](lib/src/fragments/customer_fragment.dart#L1-L14)

## Updating, Ending, and Destroying a Session
During runtime, you can rotate session credentials without recreating the entire stack using the static setters on `Vendure`. Calling **`Vendure.setAuthToken(token)`**, **`Vendure.setApiKey(apiKey, apiKeyHeaderKey: ...)`**, **`Vendure.setChannelToken(channelToken)`**, or **`Vendure.setLanguageCode(languageCode)`** updates the facade's runtime fields so subsequent calls use the new values. To explicitly sign a customer out on the server, call **`await vendure.auth.logout()`**, which executes `logoutMutation` (`mutation Logout { logout { success } }`) and returns a **`Success`** entity. When your application is completely finished with a commerce session (or when tearing down between unit tests), call **`Vendure.destroy()`** to release the singleton instance; afterward, accessing `Vendure.instance` or calling any static setter throws a `StateError` until a new initializer is called.

| Runtime Session Action | Method Call | Behavior |
|---|---|---|
| Rotate session token | `Vendure.setAuthToken(newToken)` | Updates `_token` on the active singleton |
| Rotate API key | `Vendure.setApiKey(key, apiKeyHeaderKey: 'x-api-key')` | Updates `_apiKey` and optional header key |
| Switch channel | `Vendure.setChannelToken(channelToken)` | Updates `vendure-token` header on outbound calls |
| Refresh via fetcher | `await Vendure.refreshToken(params)` | Calls `TokenManager.refreshToken(params)` |
| Server-side logout | `await vendure.auth.logout()` | Executes `logout` mutation and returns `Success` |
| Release singleton | `Vendure.destroy()` | Clears `_instance`; subsequent access throws `StateError` |

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L543-L584), [auth_operations.dart](lib/src/domain/operations/auth_operations.dart#L127-L133), [logout_mutation.dart](lib/src/mutations/logout_mutation.dart#L1-L8), [facade_suite_test.dart](test/facade_suite_test.dart#L63-L93)

## Troubleshooting Common Session Issues
Because all authentication failures funnel through a single error path (`VendureDataSourceException`) and `AuthErrorClassifier`, beginners can diagnose session issues by matching the error message or union variant to its root cause.

| Symptom / Error | Why It Happens | How to Resolve It |
|---|---|---|
| `StateError: Vendure has not been initialized...` | Accessing `Vendure.instance` or static setters before `initialize*` or after `destroy()` | Await one of the `Vendure.initialize*` methods before making calls |
| `Invalid credentials: <message>` | `authenticate` or `login` failed and `AuthErrorClassifier` matched credential vocabulary (`invalid`, `unauthorized`, `credentials`, `authentication`) | Verify `username` and `password` and check that the customer account exists |
| `InvalidCredentialsError` in `AuthenticationResult` | Server returned a 200 GraphQL error union member instead of `CurrentUser` | Pattern-match on `result is CurrentUser` before accessing `user.id` or `user.identifier` |
| `NotVerifiedError` in `AuthenticationResult` | Customer registered but has not clicked the email verification link | Prompt the user to verify their email or call `refreshCustomerVerification` |
| `Exception: No TokenFetcher configured.` | Calling `Vendure.refreshToken(params)` on a stack initialized without `fetchToken` and `tokenParams` | Initialize with `initializeWithNativeAuth`, `initializeWithFirebaseAuth`, or `initializeWithCustomAuth` |
| `Failed to set token in instance` | Initializing a non-guest, non-API-key stack where neither `token`, `_apiKey`, nor `_tokenManager` was populated | Supply valid credentials, a `fetchToken` closure, or `useVendureGuestSession: true` |

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L87-L96), [vendure.dart](lib/src/vendure/vendure.dart#L646-L654), [token_manager.dart](lib/src/vendure/token_manager.dart#L15-L29), [auth_error_classifier.dart](lib/src/vendure/auth_error_classifier.dart#L5-L38), [facade_suite_test.dart](test/facade_suite_test.dart#L192-L249)

## Where to Go Next
Now that you know how to open and manage a customer session, continue building your commerce flow with **[Cart to Checkout: Active Order, Items, Addresses, Shipping, Payment](4-cart-to-checkout-active-order-items-addresses-shipping-payment)** to add items to the active order and complete checkout, or explore **[Browsing the Catalog: Products, Collections, Facets, and Search](5-browsing-the-catalog-products-collections-facets-and-search)** to populate product listings. For a deeper technical dive into header extraction, token refresh, and credential error classification, see **[Auth Group: Header-Borne Tokens, Refresh, and Credential Classification](23-auth-group-header-borne-tokens-refresh-and-credential-classification)**.