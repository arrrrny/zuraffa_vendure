This page takes you from an empty `pubspec.yaml` to a live, typed call against a Vendure shop-api in three moves: **add the dependency**, **initialize the facade once**, and **invoke an operation group**. It is the shortest path that still reflects the real architecture — a single `Vendure` facade that wires a context, a token manager, and five repositories behind one outbound port. Everything here is pure Dart: the package carries no Flutter dependency, so it runs in a CLI, a server, or a Flutter app alike. By the end you will have made a genuine query, seen how errors surface through one path, and learned how to swap the network for an in-memory datasource when you want to develop offline.

Sources: [pubspec.yaml](pubspec.yaml#L1-L23), [README.md](README.md#L14-L96)

## What You Need

Before the first call, confirm three things about your environment. The package requires the **Dart SDK `^3.13.1`** and pulls a small, fixed set of runtime dependencies — `get_it` for service location, `graphql_plus` and `http` for transport, `json_annotation` and `zorphy_annotation` for the generated entity vocabulary, and `zuraffa` for the clean-architecture primitives. You also need a **reachable Vendure `shop-api` endpoint** (for example `https://shop.example.com/shop-api`), and — unless you only ever call the catalog in guest mode — a **credential**: a session token, a username/password, a Firebase uid+jwt, or an API key. None of these are hidden behind code generation at install time; the generated sources ship inside the package, so a plain `dart pub get` is enough to begin.

Sources: [pubspec.yaml](pubspec.yaml#L13-L23), [lib/vendure.dart](lib/vendure.dart#L1-L15)

## Step 1 — Install the Package

Add `vendure` to your `dependencies` and resolve. The current published version is `7.6.1`, so pin the caret range to it. Because the package is a **pure-Dart library**, there is no `flutter pub get` special case and no platform setup — the same `dart pub get` works everywhere.

```yaml
# pubspec.yaml
dependencies:
  vendure: ^7.6.1
```

```sh
dart pub get
```

Everything you are about to use is re-exported from a single barrel, `package:vendure/vendure.dart`, so one import gives you the facade, the six operation groups, the datasource port, both adapters, the token manager, and the full entity vocabulary. You rarely need to import anything deeper.

Sources: [pubspec.yaml](pubspec.yaml#L1-L23), [README.md](README.md#L28-L33), [lib/vendure.dart](lib/vendure.dart#L17-L38)

## Step 2 — Initialize the Facade

Initialization is a **one-time, async** step that returns a fully wired `Vendure` instance and stores it as a process-wide singleton. The facade family offers five initializers for the five ways a session can begin, plus a test constructor. Pick the row that matches your credential; all of them build the same underlying stack (a GraphQL datasource over a `VendureContext`, five repositories, and the operation groups) and differ only in how the session token is obtained.

| Initializer | Credential model | Authenticates before resolving? | Typical use |
|---|---|---|---|
| `Vendure.initialize` | endpoint + optional `token` / `fetchToken` / `apiKey` | No (unless `checkConnection`) | Default entry point; guest, pre-set token, or API-key |
| `Vendure.initializeWithNativeAuth` | `username` + `password` | Yes — captures the header token | Email/password login |
| `Vendure.initializeWithFirebaseAuth` | `uid` + `jwt` | Yes — via the firebase mutation | Firebase-backed auth |
| `Vendure.initializeWithCustomAuth` | your `TokenFetcher` + `tokenParams` | Yes — calls your fetcher | You own token acquisition/refresh |
| `Vendure.initializeWithApiKey` | `apiKey` | Connection check only | Server-to-server / admin guard |
| `Vendure.forTesting` | an in-memory `VendureDataSource` | Never — no network | Tests and offline dev |

Sources: [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L100-L369), [README.md](README.md#L35-L96)

The simplest and most common start is the plain initializer. It takes the endpoint and a set of optional knobs; with none of the credential knobs set, the stack runs as a guest and can still browse the catalog.

```dart
import 'package:vendure/vendure.dart';

final vendure = await Vendure.initialize(
  endpoint: 'https://shop.example.com/shop-api',
  languageCode: 'en',
);
```

The table below is the full parameter vocabulary for `Vendure.initialize`. The routing knobs are worth internalizing early: the **language code rides the endpoint URL** as a `languageCode` query parameter, the **channel token rides the `vendure-token` header**, and the **API key rides `vendure-api-key`** (a header name you can override). These are assembled per request by the datasource's link chain, so setting them at init time is enough.

| Parameter | Type | Default | Effect |
|---|---|---|---|
| `endpoint` | `String` (required) | — | The shop-api URL |
| `token` | `String?` | `null` | A pre-set session token |
| `fetchToken` | `TokenFetcher?` | `null` | Closure the token manager refreshes through |
| `tokenParams` | `Map<String, dynamic>?` | `null` | Params passed to `fetchToken` |
| `sessionDuration` | `Duration` | `365 days` | Token lifetime before refresh |
| `languageCode` | `String?` | `null` | Rides the endpoint URL query |
| `channelToken` | `String?` | `null` | Rides the `vendure-token` header |
| `apiKey` | `String?` | `null` | Rides the API-key header |
| `apiKeyHeaderKey` | `String?` | `vendure-api-key` | API-key header name |
| `useVendureGuestSession` | `bool?` | `false` | Enables guest-session semantics |
| `customFieldsConfig` | `Map<String, List<dynamic>>?` | `null` | Custom-field sanitizer config |
| `timeout` | `Duration?` | `null` | Per-operation timeout budget |
| `appCheckConfig` | `AppCheckConfig?` | `null` | Firebase App Check vocabulary |
| `enableEnumDiscovery` | `bool` | `false` | Enum discovery toggle |

Sources: [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L103-L144), [lib/src/data/datasources/graphql/graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L21-L102)

Under the hood, every initializer funnels through one private assembler that constructs the `GraphQLVendureDataSource` over a `VendureContext`, wraps a `TokenManager` when a fetcher is present, and builds the five repositories against that single datasource. The plain and API-key initializers then run a **connection check** — a lightweight `query { __typename }` ping — before the future resolves; a failure tears the singleton back down and surfaces as an initialization exception, so a bad endpoint never yields a half-alive instance. The native, Firebase, and custom initializers authenticate first (capturing the token that rides the `vendure-auth-token` response header) and skip the extra ping.

Sources: [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L375-L441), [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L642-L669)

The whole journey from install to first call looks like this:

```mermaid
flowchart TD
    A["Add vendure to pubspec.yaml"] --> B["dart pub get"]
    B --> C{"Which credential?"}
    C -->|token / guest / apiKey| D["Vendure.initialize"]
    C -->|username + password| E["initializeWithNativeAuth"]
    C -->|uid + jwt| F["initializeWithFirebaseAuth"]
    C -->|your fetcher| G["initializeWithCustomAuth"]
    C -->|api key only| H["initializeWithApiKey"]
    D --> I["await the future → Vendure singleton"]
    E --> I
    F --> I
    G --> I
    H --> I
    I --> J["vendure.order / catalog / customer / system / auth / custom"]
    J --> K["await a typed result"]
```

## Step 3 — Make Your First Call

The facade exposes six operation groups as fields — `order`, `catalog`, `customer`, `system`, `auth`, and `custom` — and each method returns a typed `Future`. The most forgiving first call is a catalog read, because it needs no session; the most common commerce call is reading the active order. Both are shown below.

```dart
// A catalog read — no session required.
final products = await vendure.catalog.getProducts(
  options: ProductListOptions(),
);
for (final p in products.items) {
  print(p.name);
}

// The active order — null when the session has no open order.
final order = await vendure.order.getActiveOrder();
if (order != null) {
  print('Order ${order.code} — ${order.state}');
}

// A mutation: add a variant to the active order.
final result = await vendure.order.addItemToOrder(
  productVariantId: 'T_1',
  quantity: 2,
);
```

Each call is a thin, four-layer descent: the **operation group** forwards to a **repository**, the repository assembles a GraphQL document plus variables and calls the **datasource port**, and the port's adapter executes the request and decodes the `expectedDataType` key out of the response envelope into a typed entity. The sequence below traces `getActiveOrder()` through those layers so you can see exactly where your first call travels.

```mermaid
sequenceDiagram
    participant App
    participant Facade as Vendure (facade)
    participant Ops as OrderOperations
    participant Repo as OrderRepository
    participant Port as VendureDataSource (port)
    participant Adapter as GraphQLVendureDataSource
    participant API as Vendure shop-api

    App->>Facade: vendure.order.getActiveOrder()
    Facade->>Ops: getActiveOrder()
    Ops->>Repo: getActiveOrder()
    Repo->>Port: query(getActiveOrderQuery, expectedDataType: 'activeOrder')
    Port->>Adapter: execute over HttpLink → AuthLink chain
    Adapter->>API: HTTP POST (GraphQL)
    API-->>Adapter: { data: { activeOrder: {...} } }
    Adapter-->>Port: decode Order.fromJson
    Port-->>App: Order?
```

Sources: [lib/src/domain/operations/order_operations.dart](lib/src/domain/operations/order_operations.dart#L31-L33), [lib/src/data/repositories/data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L74-L83), [lib/src/domain/operations/catalog_operations.dart](lib/src/domain/operations/catalog_operations.dart#L21-L23), [lib/src/domain/datasources/vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L39)

## One Error Path

Every failure — a transport error, a GraphQL error payload, a malformed response, even a CDN challenge page — is normalized to a single type, `VendureDataSourceException`, so you write one `catch` and never guess which raw exception leaked. On transport and parse failures the exception also carries HTTP diagnostics: the `statusCode`, the `contentType`, and a length-capped `responseBodyExcerpt`, which is what lets you tell a `502` HTML gateway page apart from an empty body after the fact.

```dart
try {
  final order = await vendure.order.getActiveOrder();
} on VendureDataSourceException catch (e) {
  // e.statusCode, e.contentType, e.responseBodyExcerpt carry the diagnostics
  print('Commerce call failed: $e');
}
```

Sources: [lib/src/domain/datasources/vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L90-L140), [README.md](README.md#L194-L196)

## Runtime Reconfiguration and Teardown

The instance is a singleton, but its routing context is mutable mid-session through static setters — useful when a token rotates, a channel switches, or the language changes without a full re-init. When you are done (or between tests), `Vendure.destroy()` releases the singleton; afterward `Vendure.instance` throws a `StateError` until you initialize again.

| Call | Purpose |
|---|---|
| `Vendure.setAuthToken(token)` | Replace the session token |
| `Vendure.setLanguageCode(code)` / `Vendure.getLanguageCode()` | Change the URL language routing |
| `Vendure.setChannelToken(token)` / `Vendure.getChannelToken()` | Change the `vendure-token` header |
| `Vendure.setApiKey(key, apiKeyHeaderKey: ...)` | Replace the API key (and optionally its header name) |
| `await Vendure.refreshToken(params)` | Refresh via the configured fetcher (throws if none) |
| `Vendure.destroy()` | Release the singleton; instance throws until re-init |

Sources: [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L547-L584), [README.md](README.md#L159-L168)

## Develop Without a Server

When you want to build and test offline, the `Vendure.forTesting` constructor binds the pure-Dart `InMemoryVendureDataSource` instead of the HTTP adapter — no server, no socket. You hand it a **script** keyed by each operation's `expectedDataType`, where every value is the already-extracted payload (the envelope minus `data` and minus the key itself). The in-memory adapter also records every request, so tests can assert the exact document, variables, and headers that left the repository.

```dart
final vendure = Vendure.forTesting(
  endpoint: 'https://shop.example.com/shop-api',
  dataSource: InMemoryVendureDataSource(
    script: {
      'activeOrder': <String, dynamic>{ /* extracted Order payload */ },
    },
  ),
);

final order = await vendure.order.getActiveOrder(); // decodes the scripted map
```

Sources: [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L346-L369), [lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L31-L54), [test/facade_suite_test.dart](test/facade_suite_test.dart#L47-L61)

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `StateError: Vendure has not been initialized` | Called an operation (or `instance`) before init, or after `destroy()` | `await Vendure.initialize(...)` first; re-init after teardown |
| `StateError: Vendure initialization is already in progress` | Two initializers ran concurrently | Await the first future before starting another |
| `Exception: Failed to initialize Vendure` | The `__typename` connection check failed | Verify the endpoint is reachable and correct |
| `VendureDataSourceException` on a call | Any transport/GraphQL/parse failure | Inspect `statusCode`, `contentType`, `responseBodyExcerpt` |
| `StateError: No TokenManager configured` | `refreshToken` on a stack built without a fetcher | Initialize with `fetchToken`/`tokenParams`, or use an auth initializer |

Sources: [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L88-L98), [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L119-L122), [lib/src/vendure/vendure.dart](lib/src/vendure/vendure.dart#L577-L584), [lib/src/domain/datasources/vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L100-L123)

## Where to Go Next

You now install, initialize, and call with confidence. The natural progression from here follows the catalog's **Get Started** track: learn the four ways to open a customer session in [Opening a Customer Session: Native, Firebase, Custom, and API-Key Entry Points](3-opening-a-customer-session-native-firebase-custom-and-api-key-entry-points), then move a real order from cart to payment in [Cart to Checkout: Active Order, Items, Addresses, Shipping, Payment](4-cart-to-checkout-active-order-items-addresses-shipping-payment), and broaden into discovery with [Browsing the Catalog: Products, Collections, Facets, and Search](5-browsing-the-catalog-products-collections-facets-and-search). To go deeper offline, [Scripted Testing with the In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource) and [Local Toolchain: Code Generation, Analysis, and Test Commands](7-local-toolchain-code-generation-analysis-and-test-commands) cover the developer loop. For the reasoning behind the layers you just traversed, continue to [Layered Structure: Facade, Use Cases, Repositories, Ports, Adapters](10-layered-structure-facade-use-cases-repositories-ports-adapters) and [The Facade Object: Initializers, Runtime Setters, and Teardown](11-the-facade-object-initializers-runtime-setters-and-teardown).