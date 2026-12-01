Testing a commerce SDK against a live Vendure server is slow, flaky, and impossible to run offline. This page shows you the alternative that ships inside the package: the **`InMemoryVendureDataSource`**, a pure-Dart stand-in for the real GraphQL adapter. You hand it a *script* of canned responses, run your code against it, and then assert both what came back and exactly what request went out — all with no server, no socket, and no network. By the end you will be able to write a complete, deterministic test for any operation group in a handful of lines.

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L22-L54)

## The Idea: One Seam, Two Adapters

Every repository in the SDK talks to a single interface called `VendureDataSource`. On a real device that interface is implemented by the GraphQL adapter that speaks HTTP; in tests it is implemented by the in-memory adapter that speaks nothing but Dart maps and lists. Because the repositories only ever see the interface, swapping in the in-memory adapter changes *where the data comes from* without changing a single line of the code under test.

```mermaid
flowchart LR
    Test["Your test"] --> Facade["Vendure facade / operations"]
    Facade --> Repo["Repositories"]
    Repo --> Port["VendureDataSource port"]
    Port -->|on device| GQL["GraphQLVendureDataSource -> HTTP"]
    Port -->|in tests| Mem["InMemoryVendureDataSource"]
    Mem --> Script["script: canned payloads"]
    Mem --> Recorder["requests: recorded calls"]
```

The in-memory adapter plays the role the shop-api plays on a server: it maps an operation name to the canned `data` payload it should return, and it records every executed document, variables, and headers so a test can inspect the exact outbound request. This is the seam the whole offline test strategy is built on.

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L22-L31), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L1-L14)

## Anatomy of the Adapter

The adapter has a small, deliberate surface. Two constructor inputs shape what it returns, and three public fields let you seed responses and read back what happened.

| Member | Type | What it does |
| --- | --- | --- |
| `script` | `Map<String?, dynamic>` | Canned payloads keyed by the operation's `expectedDataType`. A miss resolves to an empty payload. |
| `error` | `VendureDataSourceException?` | When non-null, **every** operation throws this instead of returning a scripted value. |
| `requests` | `List<VendureRequestRecord>` | Every executed call, in order, as document/variables/headers/isMutation/expectedDataType. |
| `responseHeaders` | `Map<String, String>` | Seeded by the test; returned alongside `mutateWithHeaders` (the auth-token header seam). |
| `subscriptionEvents` | `List<Map<String, dynamic>>` | Scripted events a `subscribe` call replays in emission order. |

The key detail for beginners: the `script` key is the **operation name** the repository declares via `expectedDataType` (for example `'activeOrder'` or `'addItemToOrder'`), and the value is the *already-extracted* payload — the response envelope with the `data` wrapper and the `expectedDataType` key stripped away. A map for object operations, a bare list for list operations, a scalar for raw custom queries.

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L31-L54)

## Your First Scripted Test

Writing a test is a three-step rhythm: build the adapter with a script, call the code under test, then assert on the result and the recorded request.

```mermaid
flowchart TD
    A["Create adapter with script{...}"] --> B["Call adapter.query / mutate (or a facade group)"]
    B --> C["Adapter records a VendureRequestRecord"]
    C --> D["Adapter looks up script[expectedDataType]"]
    D --> E{"fromJson supplied?"}
    E -->|no| F["Return raw payload as-is"]
    E -->|yes| G["Normalize + decode -> typed T"]
    F --> H["Assert result + adapter.requests"]
    G --> H
```

Here is the smallest complete example, using a trivial decoder that sums a field. The adapter returns the scripted payload, and the test then confirms the request was recorded exactly as it was passed.

```dart
final adapter = InMemoryVendureDataSource(
  script: {'activeOrder': {'a': 41}},
);

final result = await adapter.query<int>(
  'query getActiveOrder { activeOrder { id } }',
  variables: const {},
  headers: const {'languageCode': 'en'},
  fromJson: _sumDecoder,
  expectedDataType: 'activeOrder',
);

expect(result, 41);
expect(adapter.requests.single.expectedDataType, 'activeOrder');
```

If you script nothing for an operation, the adapter behaves like a real endpoint that answered with no data: an object query decodes an empty map, a list query returns an empty list, and a header mutation returns null data. That "empty by default" behavior is what makes tests forgiving to write.

Sources: [datasource_suite_test.dart](test/datasource_suite_test.dart#L14-L39), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L109-L135)

## The Four Scripted Surfaces

The port defines five operations, and the in-memory adapter scripts each one slightly differently. Understanding which surface your operation uses tells you what shape to put in the `script`.

| Port method | Script value shape | Decode behavior | Miss resolves to |
| --- | --- | --- | --- |
| `query` / `mutate` | `Map` (object) | `fromJson` normalizes + decodes; no `fromJson` returns raw | empty map `{}` |
| `queryList` | `List` | each element decoded; no `fromJson` casts raw elements | empty list `[]` |
| `mutateWithHeaders` | `Map` (object) | decodes and pairs with `responseHeaders` | `null` data + headers |
| `subscribe` | events in `subscriptionEvents` | yields decoded events in order | stream emits nothing |

The header surface exists because the Vendure session token rides the `vendure-auth-token` **response header**, not the body. A test seeds `adapter.responseHeaders['vendure-auth-token'] = token;` and the mutation returns null data plus the captured header — exactly the shape the auth repository expects. The subscription surface replays whatever maps you place in `subscriptionEvents`, and a subscription with no script simply emits nothing while staying open, mirroring the real transport.

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L56-L90), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L138-L228), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L236-L273)

## Asserting the Outbound Request

The recording side is just as important as the scripted side. Every call appends a `VendureRequestRecord` to `requests` **before** any decoding happens, so even a call that throws still leaves a record. Records accumulate in call order across queries and mutations, which lets a single test verify a whole sequence.

```dart
expect(adapter.requests.map((r) => r.document), ['q1', 'm1', 'q2']);
expect(adapter.requests[1].isMutation, isTrue);
```

This is how the operation-group tests confirm fidelity: they assert the mutation carried the right variables (`{'productVariantId': 'v-1', 'quantity': 2}`), that `isMutation` is `true`, and that the document contains the expected field — all without a network round-trip.

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L92-L108), [datasource_suite_test.dart](test/datasource_suite_test.dart#L79-L114), [facade_suite_test.dart](test/facade_suite_test.dart#L134-L167)

## Testing the Failure Path

Because the port promises a single error type, the in-memory adapter lets you script that error too. Pass `error:` a `VendureDataSourceException` and every operation throws it verbatim — the very same instance, so a test can assert identity with `identical`. This one field is shared by `query`, `mutate`, `queryList`, `mutateWithHeaders`, and `subscribe`, which is how the suite proves no raw transport exception ever escapes the seam.

```dart
final boom = VendureDataSourceException('transport dead');
final adapter = InMemoryVendureDataSource(error: boom);
// ... any operation now throws `boom` unchanged.
```

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L47-L51), [datasource_suite_test.dart](test/datasource_suite_test.dart#L117-L168)

## Wiring the Whole Facade

Scripting the adapter directly is enough for unit-level tests, but most of your tests will exercise a real operation group like `vendure.order` or `vendure.auth`. The `Vendure.forTesting` constructor binds the in-memory adapter into the full stack — repositories, groups, and all — and installs it as the singleton, **without** running a live connection check. You pass the endpoint string for routing fidelity and the adapter you scripted.

```dart
final adapter = InMemoryVendureDataSource(
  script: {'activeOrder': _orderJson('o-1')},
);
final vendure = Vendure.forTesting(
  endpoint: 'https://shop.example.com/shop-api',
  dataSource: adapter,
);

final order = await vendure.order.getActiveOrder();
expect(order!.id, 'o-1');
```

Always tear the singleton down between tests with `Vendure.destroy()` in a `tearDown` block, so one test's bindings never leak into the next. For code that resolves dependencies through service location instead of the facade, `registerVendureTestDependencies` performs the same binding over a `GetIt` container.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L346-L369), [vendure.dart](lib/src/vendure/vendure.dart#L714-L719), [facade_suite_test.dart](test/facade_suite_test.dart#L42-L61)

## A Note on Normalization

When you supply a `fromJson` decoder, the adapter runs the payload through `VendureUtils.normalizeGraphQLData` with `convertEnums: false` before decoding. This rewrites the wire's `__typename` key into `runtimeType`, which is what the sealed result unions use to pick a variant, and it leaves GraphQL enum values raw because the generated entity enum maps expect them. In practice this means you can script the **raw wire shape** — including `__typename` — and the adapter will normalize it for you, so a union-returning mutation like `addItemToOrder` decodes correctly from a script that looks exactly like a server response.

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L127-L135), [facade_suite_test.dart](test/facade_suite_test.dart#L134-L167), [custom_operations_paginated_suite_test.dart](test/custom_operations_paginated_suite_test.dart#L72-L97)

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| Object query returns `0`/empty | No script entry for that `expectedDataType` | Add `script: {'yourOp': {...}}` |
| List query returns `[]` | Key missing, or value is not a `List` | Script a bare `List` under the key |
| `Expected a JSON object/list` thrown | Script value shape mismatches the method | Match map to `query`, list to `queryList` |
| Auth token is `null` | `responseHeaders` not seeded | Set `adapter.responseHeaders['vendure-auth-token'] = ...` |
| Union decode fails | Script used a variant name without `__typename` | Script the raw `__typename`; normalization maps it |
| Every call throws | `error:` was set on the adapter | Remove `error` to return scripted payloads |
| Singleton state bleeds across tests | Missing teardown | `Vendure.destroy()` in `tearDown` |

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L109-L135), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L159-L171), [facade_suite_test.dart](test/facade_suite_test.dart#L43-L45)

## Where to Go Next

You now have a fully offline testing harness. To run and structure these tests alongside the rest of the suite, continue to [Local Toolchain: Code Generation, Analysis, and Test Commands](7-local-toolchain-code-generation-analysis-and-test-commands). To understand exactly what each recorded request should contain, read [Request Assembly: Endpoint Routing, Header Vocabulary, and Link Chain](14-request-assembly-endpoint-routing-header-vocabulary-and-link-chain). For the full inventory of what the existing suites pin down, see [Test Suite Map: What Each Suite Pins Down](26-test-suite-map-what-each-suite-pins-down), and for the lifecycle of the facade you wire up with `forTesting`, see [The Facade Object: Initializers, Runtime Setters, and Teardown](11-the-facade-object-initializers-runtime-setters-and-teardown).