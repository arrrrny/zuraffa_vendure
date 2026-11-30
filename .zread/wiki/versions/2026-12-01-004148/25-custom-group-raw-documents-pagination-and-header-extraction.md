The **Custom Group** is the deliberate escape hatch in an otherwise fully-typed SDK. Where the Order, Auth, Catalog, Customer, and System groups each wrap a fixed set of Vendure operations behind generated entities and sealed result unions, `CustomOperations` hands you the raw GraphQL seam: you write the document, you name the root field, and you supply the decoder. This page dissects that seam for advanced callers — how raw documents flow through the shared port, how the paginated envelope is decoded and defended, and how the header-extraction path recovers the session token that rides an HTTP response header rather than the JSON body.

Sources: [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L54-L67)

## Architectural Position: One Port, No Second Datasource
The custom group is not a parallel transport. It is constructed from the very same `VendureDataSource` port that every repository-backed group rides, wired in the facade constructor as `custom = CustomOperations(dataSource)`. This is a deliberate divergence from the source SDK, which built a *second* datasource for custom operations; the reimplementation threads the facade's single datasource through so that custom operations inherit the shared request context, the unified error path, and the retry/timeout policy without any special casing.

The diagram below shows the dependency direction: `CustomOperations` depends only on the `VendureDataSource` interface, and the concrete adapter (GraphQL on device, in-memory in tests) is supplied at construction. The group exposes the port itself via a public `dataSource` getter for callers who need to drop even lower.

```mermaid
graph TD
    Facade["Vendure Facade"] -->|constructs| CO["CustomOperations"]
    CO -->|depends on| Port["VendureDataSource (port)"]
    Port -.->|implemented by| GQL["GraphQLVendureDataSource"]
    Port -.->|implemented by| Mem["InMemoryVendureDataSource"]
    CO -->|public getter| Port
    Repo["Repositories / other groups"] -->|same port| Port
```

Because the port's `query`/`mutate` treat `fromJson` as optional — returning the extracted payload as-is when omitted — the raw escape hatch needs no separate interface method. `T` may be a scalar, a `Map`, or a `List`, and the custom group leans on that optionality throughout.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L69-L78), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L39)

## The Raw Document Surface
`CustomOperations` presents six execution methods, each a thin normalization layer over a port call. The two "single result" methods (`mutate`, `query`) differ only in their default enum-conversion posture — mutations default `convertEnums = true` because they typically write typed input, while queries default `false` because they read. The two "list" methods (`queryList`, `mutateList`) decode each element through `fromJson`, and notably `mutateList` routes through the port's `queryList` rather than a mutation-specific list method, since the list envelope decode is identical.

| Method | Port call | Default `convertEnums` | Result shape |
| --- | --- | --- | --- |
| `mutate<T>` | `mutate` | `true` | single decoded `T` |
| `query<T>` | `query` | `false` | single decoded `T` |
| `queryList<T>` | `queryList` | `false` | `List<T>` |
| `mutateList<T>` | `queryList` | `true` | `List<T>` |
| `queryListPaginated<T>` | `query` + `_paginate` | `false` | `PaginatedList<T>` |
| `mutateListPaginated<T>` | `mutate` + `_paginate` | `true` | `PaginatedList<T>` |
| `extractResponseHeaders` | `mutateWithHeaders` | `true` | `Map<String,String>` |

Every method passes `headers: const {}` down to the port — the custom group deliberately does not inject the auth/channel/api-key vocabulary itself; that context is applied by the adapter from the shared `VendureContext`, exactly as it is for the typed groups. Before dispatch, `mutate` additionally runs the document through `VendureUtils.replaceCustomFieldsFragment(mutation, const {})`, so a raw mutation still gets the custom-fields fragment substitution the rest of the SDK relies on (with an empty config it is a pass-through, but the hook is present for callers who need it).

Sources: [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L77-L143)

## Root-Field Resolution and the `expectedDataType` Default
The single most important contract on this group is the `expectedDataType` default of `null` (zuraffa_vendure#17). The GraphQL client has *already* unwrapped the top-level `data` envelope before the SDK sees a result, so the retired default of `'data'` named a key that can never exist inside the operation's own field map — the adapter threw `No data returned for expected type: data` on responses the backend had *accepted*, and only on the success path, making the message actively misleading.

A `null` default means "the document's own root field(s)": the adapter returns the single root field when the envelope selects exactly one, and the whole envelope when it selects more than one. This yields four well-defined behaviors, each pinned by the default-expected-data-type suite:

| Scenario | Input envelope | Result |
| --- | --- | --- |
| Single root field | `{postListing: {...}}` | the `postListing` payload |
| Single root field, null value | `{activeOrder: null}` | `null` (an answer, not a failure) |
| Multiple root fields | `{activeOrder, nextOrderStates}` | the whole envelope, no guessing |
| Explicit name, absent key | `expectedDataType: 'data'` | throws, naming the keys it *did* return |

The multi-field case is intentionally *not* resolved by heuristic — silently picking one root field would be wrong for a document that legitimately selects several. When a caller omits the name on a multi-field document, the whole envelope is the answer, and an explicit name is still the correct call to extract exactly one key.

Sources: [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L69-L109), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L23-L39), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L4-L30)

## Paginated Shapes: `PaginatedList` and `ListOptions`
Two small value types anchor the paginated surface. `PaginatedList<T>` is the `items`/`totalItems` pair every Vendure list query returns (ported from the source SDK's `PaginatedList`), and `ListOptions` is the shared `filter`/`sort`/`skip`/`take` vocabulary serialized onto the wire as the `options` variable. `ListOptions.toJson` omits null fields and defensively serializes `sort`/`filter` via a `try`/`catch` `toJson()` so a caller may pass either a raw `Map` or a typed options object.

```mermaid
flowchart LR
    Caller["Caller: query + fromJson + options"] --> WO["_withOptions: inject options var"]
    WO --> Port["port.query / port.mutate"]
    Port --> NE["_normalizeEnvelope: __typename to runtimeType"]
    NE --> PG["_paginate: decode items/totalItems"]
    PG --> PL["PaginatedListImpl<T>"]
```

The paginated methods (`queryListPaginated`, `mutateListPaginated`) require a `fromJson` decoder and an optional `ListOptions`. They fetch the raw envelope through the port, run `_normalizeEnvelope`, then hand off to `_paginate`, which decodes each `items` element through `fromJson` and reads `totalItems`.

Sources: [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L4-L52), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L145-L179)

## Envelope Normalization: The `__typename` Trap
The paginated path exists to solve a specific, hard-to-notice corruption (zuraffa_vendure#2, reported from zik_zak#508). `gql()` injects `__typename` into every selection set, and the raw escape hatch returns the extracted payload as-is, so `__typename` keys survive into entity `fromJson`. A polymorphic dispatcher (a zorphy `explicitSubTypes` decoder such as zik_zak's `Listing.fromJson`) then throws `UnsupportedError` on any server type it does not list — for example `ChannelListing` nested inside a `Deal.listing`.

`_normalizeEnvelope` calls `VendureUtils.normalizeGraphQLData`, which converts each `__typename` into a `runtimeType` key (an unknown key that `json_serializable` entities ignore) and, when `convertEnums` is enabled, converts known enum fields to their Dart form. The paginated suite pins all three effects: the row's own `__typename` becomes `runtimeType: 'deal'`, the nested `listing`'s `__typename` becomes `runtimeType: 'channelListing'` (so the strict decoder sees no `__typename` and decodes the base type — the pre-7.x behavior), and a known enum field like `currencyCode: 'USD'` normalizes to `'usd'` under `convertEnums: true`.

Sources: [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L234-L253), [custom_operations_paginated_suite_test.dart](test/custom_operations_paginated_suite_test.dart#L4-L28)

## Failing Loudly on a Missing Page
`_paginate` refuses to fabricate an empty page. When a multi-field document reaches a paginated method without an `expectedDataType`, the *whole* envelope arrives with neither `items` nor `totalItems`. The historical fallbacks answered `items: [], totalItems: 0` — reporting a page that *exists* as empty, with no error and no log, the hardest kind of wrong to notice downstream. The current code throws a `VendureDataSourceException` naming the envelope keys it actually received and advising the caller to pass `expectedDataType`. It also rejects a null envelope and a non-object envelope with distinct messages, so every malformed shape is diagnosable at a glance.

Sources: [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L265-L303), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L246-L275)

## Header Extraction: Recovering the Session Token
The final method, `extractResponseHeaders`, exposes the auth seam's header capture publicly (the source SDK kept it on the custom group). It executes an operation through the port's `mutateWithHeaders`, then reads only the named headers out of `response.headers`. The critical detail is `expectedDataType: null` on this call: the session token rides the `vendure-auth-token` **response header**, not the body, so the body is irrelevant here — a mutation the server answers with only `__typename`, or an empty data envelope, resolves to null data rather than throwing.

The adapter's `mutateWithHeaders` implements exactly this tolerance: it validates errors, extracts data for shape-checking only, and — when the extracted payload is null — returns `VendureResponse(null, responseHeaders)` instead of raising. It harvests the headers from the `HttpLinkResponseContext`, and passes an identity `fromJson` (`_identityAsMap`) so the port's typed decode is satisfied while the envelope map is returned unchanged. `extractResponseHeaders` then keeps only the requested header names, dropping the rest.

```mermaid
sequenceDiagram
    participant C as Caller
    participant CO as CustomOperations
    participant P as Port (mutateWithHeaders)
    participant A as GraphQL Adapter
    C->>CO: extractResponseHeaders(op, vars, [vendure-auth-token])
    CO->>P: mutateWithHeaders(expectedDataType: null, fromJson: identity)
    P->>A: mutate + capture HttpLinkResponseContext
    A-->>P: VendureResponse(data?, headers)
    P-->>CO: response
    CO->>CO: keep only requested header names
    CO-->>C: Map<String,String>
```

Sources: [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L181-L219), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L67-L76), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L287-L355)

## Behavioral Summary and Verification Map
The custom group's correctness rests on two regression suites that together pin the raw seam's contract. The paginated suite (`custom_operations_paginated_suite_test.dart`) drives the in-memory datasource with a `ChannelListing`-nested envelope to prove `__typename` normalization and enum conversion. The default-expected-data-type suite (`custom_operations_default_expected_data_type_suite_test.dart`) drives the *real* `GraphQLVendureDataSource` over a scripted `Link.function` — no server, no network — to prove root-field resolution across ten cases (D1–D10), including the null-value answer, the multi-field envelope, and the loud paginated failure.

| Concern | Verifying suite | Key cases |
| --- | --- | --- |
| `__typename` → `runtimeType`, enum conversion | paginated suite | P1, P2, P3 |
| Root-field default resolution | default-expected suite | D1–D10 |
| Loud failure on missing page | default-expected suite | D10 |
| Explicit-name extraction & diagnostics | default-expected suite | D7, D8 |

Sources: [custom_operations_paginated_suite_test.dart](test/custom_operations_paginated_suite_test.dart#L70-L135), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L54-L73)

## Where to Go Next
The custom group is the raw counterpart to the typed groups; to see how the same port backs a fully-generated surface, read [Catalog, Customer, and System Groups](24-catalog-customer-and-system-groups) and [Order Group: Mutations, State Transitions, and Typed Results](22-order-group-mutations-state-transitions-and-typed-results). For the shared envelope-unwrapping mechanics the custom group depends on, continue to [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution), and for the header/token interplay on the auth side, see [Auth Group: Header-Borne Tokens, Refresh, and Credential Classification](23-auth-group-header-borne-tokens-refresh-and-credential-classification). The full verification landscape is catalogued in [Test Suite Map: What Each Suite Pins Down](26-test-suite-map-what-each-suite-pins-down).