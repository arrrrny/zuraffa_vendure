Every operation that crosses the outbound port ends the same way: a raw `QueryResult` arrives from the transport, and the adapter must decide **which slice of that result is the caller's payload**. This page dissects that decision — how `GraphQLVendureDataSource` navigates the response envelope, how it resolves a document's root field when no name is supplied, and how it distinguishes a server *answering* `null` from a name that was *absent*. It is the direct sequel to [Request Assembly: Endpoint Routing, Header Vocabulary, and Link Chain](14-request-assembly-endpoint-routing-header-vocabulary-and-link-chain) and the payload-side counterpart to [Unified Failure Surface: Error Mapping and HTTP Diagnostics](16-unified-failure-surface-error-mapping-and-http-diagnostics).

The single most important fact — the one that shapes every helper on this page — is that **the GraphQL client has already unwrapped the top-level `data` envelope before the SDK ever sees a result**. What the adapter receives as `result.data` is the operation's own field map, not a `{ "data": { … } }` wrapper. Every root-field and dot-path rule below is a consequence of that pre-unwrapping.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L104-L133), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L39)

## The Pre-Unwrapped Envelope

A GraphQL HTTP response on the wire is `{"data": { "<rootField>": … }}`, but the `graphql_plus` client strips the outer `data` key and hands the SDK a `QueryResult` whose `.data` is the **inner** map. Because `gql()` injects `__typename` into every selection set, that inner map always carries a `__typename` key (e.g. `"Query"` or `"Mutation"`) sitting next to the one or more root fields the document selected. The extraction problem is therefore never "find the `data` key" — that key is gone — but "select the right root field from a map that also contains `__typename`."

```mermaid
flowchart LR
    A["HTTP body<br/>{data: {__typename, activeOrder}}"] --> B["graphql_plus client<br/>unwraps outer data"]
    B --> C["QueryResult.data<br/>{__typename, activeOrder}"]
    C --> D{"expectedDataType<br/>supplied?"}
    D -->|"explicit name"| E["_extractExpectedData<br/>dot-path walk"]
    D -->|"null (default)"| F["_extractDefaultData<br/>root-field resolution"]
```

The port contract encodes this nullable-name convention directly: `expectedDataType` is `String?` on `query`, `mutate`, `queryList`, `mutateWithHeaders`, and `subscribe`, and the doc comments state that null means "the document's own root field(s)." The retired default was the literal `'data'` — a key that cannot exist inside the pre-unwrapped map, which is exactly the defect issue #17 fixed.

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L22-L39), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L556-L578)

## The Extraction Pipeline

All four transport verbs funnel into one raw step. `query` and `mutate` call `_execute`, which calls `_executeRaw`; `queryList` calls `_executeRaw` directly; `mutateWithHeaders` reimplements the raw step inline because it must retain the `QueryResult` for its headers. The shared validation-and-extraction logic lives in `_handleErrors`, and the typed decode lives one layer up in `_execute`.

```mermaid
flowchart TD
    Q["query / mutate"] --> EX["_execute[T]"]
    QL["queryList"] --> RAW
    EX --> RAW["_executeRaw<br/>sanitize → execute → withinBudget"]
    RAW --> HE["_handleErrors<br/>validate + extract"]
    HE -->|"result.hasException"| FE["_failureException"]
    HE -->|"result.data == null"| ND["throw: No data returned"]
    HE -->|"name == null"| DEF["_extractDefaultData"]
    HE -->|"name supplied"| EXP["_extractExpectedData"]
    DEF --> AN{"extracted null?"}
    EXP --> AN
    AN -->|"null & not answered-null"| NF["throw: No data returned for expected type"]
    AN -->|"ok"| ER{"__typename == ErrorResult?"}
    ER -->|"yes"| ERX["throw: ErrorResult message"]
    ER -->|"no"| OUT["extracted payload"]
    OUT --> EX
    EX --> NORM["normalizeGraphQLData → fromJson"]
```

`_handleErrors` is the gatekeeper: it throws on a transport exception, throws on a null envelope, extracts the payload by one of two strategies, applies the null-answer tolerance, and finally intercepts an `ErrorResult` typename. Only after all five gates pass does the payload climb back to `_execute` for normalization and the caller's `fromJson`.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L447-L529), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L556-L598)

## Root-Field Resolution: The Tolerant Default

When `expectedDataType` is null, `_extractDefaultData` resolves the payload by counting root fields — but it must first discard `__typename`, because `gql()` guarantees that key is present on every real response. Counting it would make the single-root-field case unreachable. The rule is deliberately conservative:

| Envelope shape (after `__typename` removed) | Resolved payload | Rationale |
|---|---|---|
| Exactly one root field | That field's value | The unambiguous payload — the pre-`data`-default behavior |
| Two or more root fields | The **whole envelope**, unchanged | No single field is "the" answer; guessing would be the wrong heuristic |
| Not a Map (scalar/list already) | The value as-is | Nothing to resolve |

This is why a multi-field document does **not** get silently reduced to one field: the adapter hands the entire map through and lets the caller — who should have passed an explicit name — see everything. The test suite pins both branches: D2 resolves a single `activeOrder` root field to its map, while D6 asserts that a two-field envelope returns both `activeOrder` and `nextOrderStates` intact rather than a guess.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L707-L727), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L87-L104), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L174-L190)

## Explicit-Name Resolution: Dot-Path Navigation

When a name is supplied, `_extractExpectedData` walks a dot-separated path through nested maps — `expectedDataType: 'order.lines.items'` descends `data['order']['lines']['items']`. The walk is fail-soft: if any segment is missing, or the current node is not a `Map<String, dynamic>` that contains the segment, it returns null immediately. That null then flows into the null-answer gate below, where an explicit-but-absent name is treated as a failure (the caller named a key and did not get it).

The G2 test exercises the multi-segment case end to end, decoding `order.lines.items.id` to `7`; G1 covers the single-segment case extracting `activeOrder`. The convention across the generated repositories is to pass the operation's own field name — `'activeOrder'`, `'addItemToOrder'`, `'setOrderShippingAddress'` — so the common path is a one-segment walk.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L679-L692), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L311-L356), [data_order_repository.dart](lib/src/data/repositories/data_order_repository.dart#L74-L107)

## The Null-Answer Distinction

The subtlest rule on this page separates a server that **answered `null`** from a name that was **absent**. A guest session with no active order returns `{"__typename":"Query","activeOrder":null}` — a healthy 200 whose payload is legitimately empty. `_defaultAnsweredNull` recognizes this: under the tolerant default, if the envelope contains any key other than `__typename`, then a root field the document selected is present, and a `null` value there is the server's reply, not a missing key.

| Scenario | `expectedDataType` | Envelope has non-`__typename` key? | Outcome |
|---|---|---|---|
| Guest session, no active order (D9) | null | yes (`activeOrder`) | Returns `null` — an answer |
| Explicit name not in envelope (G3) | `'activeOrder'` | (name absent) | Throws `No data returned for expected type` |
| Default, empty `{__typename}` only | null | no | Throws `No data returned` |

The asymmetry is intentional: an explicit name that resolves to null keeps the old failure, because there the caller *named* a key and did not receive it; only the tolerant default treats a present-but-null root field as an answer. D9 locks the guest-session case — the raw escape hatch returns `null` rather than throwing on a response the backend accepted.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L579-L589), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L694-L705), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L229-L244)

## The ErrorResult Intercept and Diagnostic Suffix

Two final gates operate on the *extracted* payload rather than the envelope. First, if the extracted value is a Map whose `__typename` is exactly `'ErrorResult'`, the adapter throws with that map's `message` (or a generic `'Vendure ErrorResult'`). This runs after extraction, so a mutation that returns a typed error union surfaces its message here — G4 pins `'Invalid credentials'` propagating verbatim. Second, when an explicit name is absent, `_envelopeKeysSuffix` appends the envelope's actual keys to the failure message, turning a bare `No data returned for expected type: data` into a one-glance diagnosis that names the keys the server *did* return (D8). `_describeExpectedType` renders a null name as `'the whole envelope'` so a default-path failure never reads as a type literally called "null."

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L591-L595), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L729-L743), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L389-L420)

## Downstream Decoding and Normalization

Extraction is only half the journey; the extracted payload is then normalized before the caller's `fromJson` runs. `_execute` calls `VendureUtils.normalizeGraphQLData` with `convertEnums: false` — always false, because the generated entity `.g.dart` files carry `@JsonValue` enum maps that expect the **raw** GraphQL enum strings. Normalization's essential job for extraction is the `__typename` → `runtimeType` rewrite: it renames the injected `__typename` key to `runtimeType` with a lower-cased first letter, giving the sealed-union dispatchers the discriminator they switch on. The raw escape hatch (`fromJson == null`) skips both normalization and Map validation, returning the extracted payload as-is — the path scalar and custom operations ride.

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L462-L482), [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L127-L147), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L245-L253)

## Divergent Tolerance Contracts Across the Port

The same extraction core serves callers with materially different tolerances for an absent payload. The table below is the practical contract each verb honors after extraction:

| Verb | Expected payload shape | Absent / null key behavior | Notes |
|---|---|---|---|
| `query` / `mutate` (typed) | `Map<String, dynamic>` | Explicit name → throw; default answered-null → `null` | Normalizes then `fromJson` |
| `query` / `mutate` (raw, `fromJson==null`) | scalar / Map / List | Returns extracted value as-is | Custom escape hatch |
| `queryList` | `List` | Missing → `[]` in-memory; non-list → throw | Scalar lists decode elements as `T` |
| `mutateWithHeaders` | `Map` (body irrelevant) | **Absent key tolerated → `null` data** | Session token rides the header (G10) |
| `subscribe` | `Map` per event | Non-map event → throw | Same `_handleErrors` per stream event |
| `queryListPaginated` | Map with `items`/`totalItems` | Multi-field envelope with neither key → **throw** | Fails loudly, never a fake empty page |

`mutateWithHeaders` is the deliberate outlier: it validates only for a transport exception and a null envelope, then extracts *tolerantly* — an absent `expectedDataType` key yields `null` data plus the response headers, because the auth seam reads the session token from the `vendure-auth-token` header, not the body. G10 locks this: a server answering with only `__typename` returns `response.data == null` instead of throwing. The paginated path is the opposite outlier — `_paginate` refuses to report a page when the extracted envelope has neither `items` nor `totalItems`, because the old fallback answered `items: [], totalItems: 0`, a real page misreported as empty (D10).

Sources: [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L286-L355), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L569-L590), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L265-L303), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L246-L275)

## The In-Memory Mirror

`InMemoryVendureDataSource` honors the identical port contract with no envelope to unwrap. Its `script` is keyed by the nullable `expectedDataType`, and each value **is** the already-extracted payload — a Map for object operations, a bare List for list operations, a scalar for raw queries. Because there is no envelope, the root-field heuristic never runs on this double; `script[null]` holds the payload a default-path caller receives. This is what lets offline tests assert the exact `expectedDataType` a repository passed (recorded in `VendureRequestRecord`) while returning the shape the real adapter would have extracted.

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L31-L51), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L92-L136)

## What the Tests Pin Down

Two suites guard this page's behavior. The `graphql_datasource_suite_test.dart` envelope group (G1–G4, G10) drives the **real** `GraphQLVendureDataSource` over a scripted `Link.function`, pinning single-key extraction, dot-path navigation, the missing-key failure, the `ErrorResult` message, and the header-tolerance of `mutateWithHeaders`. The `custom_operations_default_expected_data_type_suite_test.dart` group (D1–D10) pins the tolerant default specifically: root-field resolution for query/mutate/list/paginated, the whole-envelope multi-field contract, explicit-name extraction, the diagnostic key suffix, the answered-null guest session, and the loud paginated failure. Together they cover both the named and default resolution paths against the real adapter with no server and no network.

Sources: [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L310-L420), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L72-L276)

## Where to Go Next

With the payload extracted and decoded, the failure shapes that produced no payload are documented in [Unified Failure Surface: Error Mapping and HTTP Diagnostics](16-unified-failure-surface-error-mapping-and-http-diagnostics), and the per-operation budget and live subscription wiring that wrap the raw step are covered in [Timeouts, Transient Retries, and Live Subscription Wiring](17-timeouts-transient-retries-and-live-subscription-wiring). For how the custom group rides the raw escape hatch and paginated envelope in practice, see [Custom Group: Raw Documents, Pagination, and Header Extraction](25-custom-group-raw-documents-pagination-and-header-extraction); for the union discriminators that the `__typename` → `runtimeType` rewrite feeds, see [Sealed Result Unions and Wire Discriminator Dispatch](19-sealed-result-unions-and-wire-discriminator-dispatch).