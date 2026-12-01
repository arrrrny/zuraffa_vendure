Seven files in `test/` guard this package, and they are not seven flavors of the same thing. They split along a single architectural seam: **whether the suite exercises the port contract with a pure-Dart stand-in, or drives the real transport over a scripted link or loopback socket.** Knowing which side a suite sits on tells you what a failure means before you read a single assertion — a red `datasource_suite_test.dart` means the port's shape moved, while a red `graphql_datasource_suite_test.dart` means the wire contract moved. This page is the index to that split, suite by suite, with the issue or spec anchor each one carries.

Sources: [dart_test.yaml](dart_test.yaml#L1-L9), [datasource_suite_test.dart](test/datasource_suite_test.dart#L1-L13), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L1-L11)

## The Shape of the Suite

The runner is deliberately plain: four-way concurrency, a 30-second per-test budget, and **`retry: 0`**. That last value is a policy statement, not a default — a flaky test here is a defect to fix, never a flake to paper over, which matters because several transport tests race a 50 ms budget against a 150 ms server on purpose.

Sources: [dart_test.yaml](dart_test.yaml#L1-L9)

```mermaid
flowchart TD
    subgraph PURE["Pure-Dart seam — no transport, no socket"]
        DS["datasource_suite_test.dart<br/>6 tests · port contract"]
        FAC["facade_suite_test.dart<br/>10 tests · lifecycle + groups"]
        PG["custom_operations_paginated_suite_test.dart<br/>3 tests · #2 envelope"]
    end
    subgraph WIRE["Real transport, scripted"]
        GQL["graphql_datasource_suite_test.dart<br/>24 tests · T / G / H groups"]
        DEF["custom_operations_default_expected_data_type_suite_test.dart<br/>10 tests · #17 root field"]
    end
    subgraph STATIC["Compile-time and repo guards"]
        BARREL["barrel_transport_surface_test.dart<br/>2 tests · #15"]
        CLONE["isolated_clone_resolution_test.dart<br/>2 tests · issue 9"]
    end

    PURE -->|"InMemoryVendureDataSource<br/>records + scripts"| PORT["VendureDataSource port"]
    WIRE -->|"GraphQLVendureDataSource<br/>Link.function / HttpServer"| PORT
    PORT --> FACADE["Vendure facade + operation groups"]
    STATIC -.->|"pins the seam<br/>without running it"| BARREL
    STATIC -.->|"pins the repo layout"| CLONE
```

Fifty-seven test cases total. The three pure-Dart suites (19 cases) never open a socket; the two transport suites (34 cases) either inject a `Link.function` or bind an ephemeral loopback port; the two guards (4 cases) assert on types and files rather than behavior.

Sources: [datasource_suite_test.dart](test/datasource_suite_test.dart#L14-L115), [facade_suite_test.dart](test/facade_suite_test.dart#L42-L61), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L74-L86), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L54-L70)

## Suite Inventory

| Suite file | Cases | Seam under test | Transport | Anchor |
|---|---|---|---|---|
| `datasource_suite_test.dart` | 6 (D1–D6) | `VendureDataSource` port + in-memory adapter | none | FR-005, FR-008 / US4 |
| `facade_suite_test.dart` | 10 (F1–F4, O1–O3, A1–A2, C1) | Facade lifecycle + order/auth/custom groups | none | US1, US2 |
| `graphql_datasource_suite_test.dart` | 24 (T1–T8, G1–G10, H1–H5) | GraphQL adapter, context, failure surface | `Link.function` + loopback `HttpServer` | FR-005, issues #4/#6/#8/#13 |
| `custom_operations_default_expected_data_type_suite_test.dart` | 10 (D1–D10) | Root-field default extraction | scripted `Link.function` | zuraffa_vendure#17 |
| `custom_operations_paginated_suite_test.dart` | 3 (P1–P3) | Paginated envelope normalization | in-memory | zuraffa_vendure#2 / zik_zak#508 |
| `barrel_transport_surface_test.dart` | 2 | Public export surface | none (compile-time) | issues #13, #15 |
| `isolated_clone_resolution_test.dart` | 2 | Repo/dependency hygiene | none (file read) | issue 9 |

One practical wrinkle: **the `D` prefix is used twice**, by `datasource_suite_test.dart` and by the `#17` suite. When you grep for a failing test name, include the filename.

Sources: [datasource_suite_test.dart](test/datasource_suite_test.dart#L15-L168), [facade_suite_test.dart](test/facade_suite_test.dart#L47-L271), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L91-L763), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L73-L275), [custom_operations_paginated_suite_test.dart](test/custom_operations_paginated_suite_test.dart#L71-L134), [barrel_transport_surface_test.dart](test/barrel_transport_surface_test.dart#L17-L35), [isolated_clone_resolution_test.dart](test/isolated_clone_resolution_test.dart#L9-L34)

## The Port Suites: Contract Without a Wire

`datasource_suite_test.dart` pins the outbound port itself — the `VendureDataSource` abstraction, the recording `InMemoryVendureDataSource`, and the **one-error-path guarantee**. Its central instrument is the request record: every call appends document, variables, headers, `isMutation`, and `expectedDataType` to a list, so a test can assert not just the decoded result but the exact shape the layer above sent down. D3 fixes the miss behavior (an unscripted operation decodes an empty payload, mirroring a real endpoint with no data), D4 fixes accumulation order across mixed `query`/`mutate` calls, and D5–D6 fix that a scripted `VendureDataSourceException` surfaces **verbatim** — identity-equal, with no raw transport exception escaping around it.

Sources: [datasource_suite_test.dart](test/datasource_suite_test.dart#L15-L168), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L31-L54), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L14)

`facade_suite_test.dart` climbs one layer to the facade and its operation groups, still with no server. F1–F2 pin the singleton lifecycle (`forTesting` binds the in-memory stack and exposes all six groups; `destroy()` releases it and `Vendure.instance` then throws `StateError`), F3 pins the four runtime setters, and O1–O3 / A1–A2 / C1 pin document-and-decode fidelity for representative operations in three groups. Two of these cases are regression locks rather than happy paths: O2 feeds the **raw wire shape** (`__typename: 'Order'`) to prove the normalization step bridges it to the sealed union's `runtimeType` dispatch, and A2 proves the Firebase token exchange returns the header-borne token even when the body carries nothing but a `__typename`.

Sources: [facade_suite_test.dart](test/facade_suite_test.dart#L13-L40), [facade_suite_test.dart](test/facade_suite_test.dart#L47-L107), [facade_suite_test.dart](test/facade_suite_test.dart#L134-L167), [facade_suite_test.dart](test/facade_suite_test.dart#L221-L248), [vendure.dart](lib/src/vendure/vendure.dart#L346-L369)

## The Transport Suite: Three Groups, Three Failure Histories

`graphql_datasource_suite_test.dart` is the largest file and the only one that binds real sockets. It is organized into three groups that map cleanly onto three separate production incidents, and reading the group headers is the fastest way to understand the package's transport history.

| Group | Cases | What it pins | Incident |
|---|---|---|---|
| **T** — wire configuration | T1–T8 | `queryRequestTimeout` stays `null`; `copyWith` round-trips transport fields; `graphql-transport-ws` subprotocol; timeout budget via `Future.timeout` with zero unhandled async errors | zik_zak websocket loop + `Bad state: Future already completed` |
| **G** — envelope handling | G1–G10 | `expectedDataType` extraction incl. dot paths, `ErrorResult` message surfacing, `__typename` → `runtimeType`, header-only auth responses | ported from source SDK |
| **H** — HTTP diagnostics | H1–H5 | status / content-type / 512-byte excerpt, redaction, null HTTP fields on transport failure | zik_zak#622 non-JSON/502 burst |

Sources: [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L91-L308), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L310-L591), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L593-L764)

The T group is the subtle one. T1 and T2 assert a **negative** — that the client's `queryManager.requestTimeout` is null even when the context carries a 42-second timeout — because a non-null value arms graphql's `Stream.timeout`, whose synthetic exception let the late real response double-complete the query manager's completer from inside a stream callback where no surrounding `try/catch` could reach it. The budget therefore lives in `_withinBudget`, a `Future.timeout` wrapper whose timer cancels on completion. T5 and T7 prove the consequence empirically: a 150 ms delayed loopback server against a 50 ms budget must surface a clean `VendureDataSourceException` **and leave the zone's unhandled-error list empty**. T8 goes one level deeper and pins the hardened `graphql_plus` dependency itself.

Sources: [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L92-L104), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L153-L196), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L259-L307), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L139-L169), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L541-L554)

The H group pins the diagnostic surface that makes a 502 distinguishable from a Cloudflare challenge or an empty 204: status code, content type, and a body excerpt capped at 512 bytes with a tail marker the excerpt must not reach. H4 is the security-relevant case — a bearer token and a JWT planted in the response body must both appear as `[redacted]` and must not appear in the excerpt at all. H5 fixes the complementary contract: a transport failure with no response leaves all three HTTP fields null while preserving the underlying `OperationException` as `cause`.

Sources: [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L594-L625), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L701-L728), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L730-L763), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L600-L675)

## The Custom-Group Regression Suites

Both custom-group suites exist because of live downstream breakage, and both use the **real** `GraphQLVendureDataSource` over a scripted link rather than the in-memory stand-in — the point being to pin the SDK's own response handling, not a substitute's.

The `#17` suite covers the tolerant `expectedDataType` default. The old default was `'data'`, but the client has already unwrapped the top-level `data` envelope, so `_handleErrors` searched for a `data` key *inside* the operation's field map — a key that cannot exist — and threw on responses the backend had accepted. The ten cases map the full decision table: single root field for `query`/`mutate`/`queryList`/`queryListPaginated`/`mutateListPaginated` (D1–D5), whole envelope for a multi-field document rather than a guess (D6), explicit name still honored (D7), a missing explicit key naming the keys it *did* return (D8), a **null** single root field treated as an answer rather than a failure (D9), and a paginated multi-field envelope failing loudly instead of reporting a real page as empty (D10).

Sources: [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L1-L30), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L72-L275), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L560-L590)

The `#2` suite is narrower and nastier. `gql()` injects `__typename` into every selection set, and the raw escape hatch handed entity decoders nested maps like `{__typename: 'ChannelListing', ...}`; a polymorphic `explicitSubTypes` dispatcher throws `UnsupportedError` on any server type it does not list. Its decoder is written to be exactly that strict, so P1 and P2 fail if envelope-wide normalization is ever dropped from the paginated query and mutate paths, and P3 pins the `convertEnums` passthrough that was dead code before 7.3.6 by asserting a known enum field arrives in its Dart format.

Sources: [custom_operations_paginated_suite_test.dart](test/custom_operations_paginated_suite_test.dart#L1-L28), [custom_operations_paginated_suite_test.dart](test/custom_operations_paginated_suite_test.dart#L70-L134), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L234-L253), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L285-L291)

## The Two Static Guards

Two suites assert nothing about runtime behavior at all, and they are the cheapest insurance in the directory.

`barrel_transport_surface_test.dart` imports **only** `package:vendure/vendure.dart` — deliberately, because a second direct import of the transport package would hide the very regression it guards. If the barrel ever stops re-exporting the transport shim, the file fails to *compile* with `Undefined class 'GraphQLClient'`, which is precisely the consumer failure it exists to prevent. Its second case is a compile-time pin on the `GraphQLVendureDataSource` constructor's `innerClient` parameter type, the one place a consumer injects a transport client.

Sources: [barrel_transport_surface_test.dart](test/barrel_transport_surface_test.dart#L1-L35), [graphql.dart](lib/graphql.dart#L1-L15), [vendure.dart](lib/vendure.dart#L17-L20)

`isolated_clone_resolution_test.dart` guards the fleet layout instead: the committed `pubspec.yaml` must never contain a `path: ../zuraffa` pin, and `.gitignore` must keep `pubspec_overrides.yaml` untracked. Together they guarantee a bare clone into `/tmp` resolves hosted `zuraffa` with no sibling checkout beside it. If you are adding a fleet-local override while developing, this is the suite that will tell you when you have put it in the wrong file.

Sources: [isolated_clone_resolution_test.dart](test/isolated_clone_resolution_test.dart#L1-L35)

## Working With the Map

When a suite goes red, the file tells you where to look before the assertion does. A pure-Dart failure is a contract or shape change in the port, the in-memory adapter, or an operation group; a T-group failure is a transport configuration change; a G- or H-group failure is response handling or diagnostics; a `#2` or `#17` failure is a custom-group envelope regression with a known downstream reporter. And when you add a suite, place it on the correct side of the seam — reach for `InMemoryVendureDataSource` when you are pinning what the layer above sends, and for a scripted `Link.function` or loopback `HttpServer` only when the behavior under test *is* the transport.

Sources: [datasource_suite_test.dart](test/datasource_suite_test.dart#L4-L8), [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L7-L11), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L26-L30)

To connect these suites to the machinery they exercise, continue with [The Outbound Port: One Contract, Two Adapters](12-the-outbound-port-one-contract-two-adapters) for the port and its two implementations, [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution) for the G-group and `#17` behavior in full, and [Unified Failure Surface: Error Mapping and HTTP Diagnostics](16-unified-failure-surface-error-mapping-and-http-diagnostics) for the H-group contract. For running and regenerating any of this locally, see [Local Toolchain: Code Generation, Analysis, and Test Commands](7-local-toolchain-code-generation-analysis-and-test-commands); for the repository rules the static guards enforce, see [Contributing in the Fleet: Agent Rules, PR Pool, and Dependency Hygiene](9-contributing-in-the-fleet-agent-rules-pr-pool-and-dependency-hygiene).