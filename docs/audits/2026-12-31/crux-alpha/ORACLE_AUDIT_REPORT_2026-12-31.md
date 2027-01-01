# Oracle Whole Audit Report — `arrrrny/zuraffa_vendure` @ `22f6108`

- **Audited HEAD**: `22f6108af15d8a3af6e49a4c78852b465dcc03cd` (`master`, merge PR #147 / issue #109), audited **2026-12-31**.
- **Audit clone (stable, read-only target)**: `/private/var/folders/7w/2m9mp7052q955cls8y_4rwzr0000gn/T/opencode/zuraffa_vendure-oracle`. The live `~/Developer/zuraffa_vendure` checkout was fast-forwarded by an external `git pull` from `d85e989` to `22f6108` during framing (reflog `pull: Fast-forward`), so all line anchors were taken in the pinned clone.
- **Inventory** (one `git ls-files`): **812 tracked files**, **647 Dart** — **272 generated** (`*.zorphy.dart`/`*.g.dart`) and **375 hand-written**. Hand-written `lib/`: **343 files / 23,641 LOC** (`lib/src/v8` 39 files ≈ 9,000 LOC; `lib/src/domain` 301 files / 14,557 LOC; 3 barrels). Tests **23 files / 5,323 LOC / 186 `test(` cases / 34 groups**. Example **6 files / 6,534 LOC**; tool **3 files / 418 LOC**.
- **Dependency pins (fresh resolve)**: Dart 3.14.0 · `http 1.7.0` · **`zuraffa_core 8.0.0-dev.73`** (the dev.72 train declared `^8.0.0-dev.72`) · `zuraffa_graphql 8.0.0-dev.72` · `zuraffa_codegen 8.0.0-dev.72` · `zorphy`/`zorphy_annotation 3.11.8` · `zuraffa_ci 1.5.14` · `zuraffa_mutation_gate 0.20.2` · `zuraffa_mutation_test 2.0.12` · `analyzer 14.8.0`.
- **Excluded open issues**: the Phase-0 snapshot had **39 open issues** (#74, #100, #106–#145; snapshot `2026-12-31T18:09Z`). Those are the exclusion list and are **not re-filed**; each is re-verified against current code in §2B. A **concurrent oracle-whole run** in the live checkout filed **#149** during this run; it is treated as canonical for its line and not duplicated. This run filed **#148**, **#150** and upstream **arrrrny/zorphy#1719**.
- **Method**: exhaustive read of the 9K-LOC `v8/` core + all 23 test files + harness by the lead; parallel read-only slice agents for the 245 domain-type shells, the operations tree, and the example/tool/CI/workaround surface (reports in the harvest bundle). Every new claim was re-pinned with `nl -ba`; dependency contracts were read from the pinned pub-cache source.

> **Headline.** The package is well-architected, heavily tested (186 cases, 530 expectations, 0 skips) and `analyze`/`format` are green. The dominant risk is **process/dependency drift, not new logic bugs**: a fresh `dart pub get` today resolves `zuraffa_core dev.73` (published after HEAD's cancelled CI run) and is **base-red** (#148); the 2026-12-29 audit's ~30 sniper issues (#107–#145) remain open and were re-verified present; the self-verifying example is still red on stale workaround probes (#140/#141/#145) and absent from CI (#142); and one **new cross-repo codec defect** for the keyword-escaped `LanguageCode.as$`/`is$` members was found and filed upstream (zorphy#1719).

---

## 1. Architectural strengths & design weaknesses (SWOT input)

### Strengths (each proven by code/test)

- **Single typed network seam.** Every call crosses `VendureClient` (`lib/src/v8/vendure_client.dart:30`) as a `Result<GraphqlResponseEnvelope<TData>, AppFailure>`; the commerce layer adds exactly one gateway (`vendure_commerce_gateway.dart:31`) with circuit breaker, idempotency store, flight recorder and a total `on Object` decode boundary (`:109-123`).
- **Instance-scoped isolation.** No static token/client state; channel token, market headers and session token are resolved per `ZfaContext` (`vendure_channel_interceptor.dart:34-67`, `vendure_session_interceptor.dart:85`); multi-market WS pooling keys on `(channel, language, country, currency)` (`vendure_client.dart:567-576`) with an explicit cross-key refusal (`:231-248`).
- **Deterministic, clock-injected offline core.** The outbox (`vendure_order_outbox.dart`), store repository (`vendure_store_repository.dart`) and virtual-clock tests avoid real timers/network; the suite has **0 `DateTime.now()` in `lib/`, 0 `Future.delayed` in tests, 0 skips, 0 `// ignore:` in tests, 0 temp-dir leaks**.
- **Strong document tests for the cart path.** `order_mutation_documents_test.dart:154-225` pins fragment inclusion, forbids full-Order spreads, enforces a complexity budget, parses every document, and asserts ~25 mapped fields on a hand cart wire; `search_boundary_test.dart:79` is a document-exact decode test.
- **Honest money handling.** `vendure_money.dart:22-46` keeps Vendure minor-unit integer semantics and rejects fractional/non-finite input instead of silently truncating; 7 tests pin it.
- **Fail-closed coverage tooling.** `tool/check_coverage_floor.dart` and `check_coverage.dart` exit non-zero on missing/empty lcov and below-floor numbers (verified in source and by the green run: lib 58.22% vs 57.81 floor; commerce 87.6% vs 80 gate).
- **Clean static gate.** `dart analyze --fatal-infos` → "No issues found!" and `dart format --set-exit-if-changed` → exit 0 at `22f6108`.

### Design weaknesses (systemic patterns the individual findings instantiate)

1. **Two parallel decode philosophies that drift.** Deep/detail reads still call strict generated `Entity.fromWire` on lean document selections (`vendure_order.dart:367-369`, `vendure_catalog.dart:92,99,126`, `vendure_customer.dart:37,57,66,74,103,126`), while cart/summary/search reads use hand `_Wire` mappers + `fromTrusted` shells (`vendure_order_mapping.dart`, `vendure_catalog_mapping.dart`). The mismatch is the root of #107/#108/#127–#131 and the epic #123.
2. **Two sources of truth for the error vocabulary.** `vendureErrorTypenames` + `commerceUnionError` (`vendure_commerce_decode.dart:53-141`), the client's `_failureFor` (`vendure_client.dart:346-360`) and the session interceptor's `_isUnauthenticated` (`vendure_session_interceptor.dart:162-164`) classify the same codes with different completeness (first-error-only vs `any`).
3. **Caret constraints on a fast-moving dev train with an ignored lockfile.** `pubspec.yaml:20,24,38` use carets while adjacent comments promise exact pins; the untracked `pubspec.lock` means CI resolves "newest dev" and a kernel release can redden master between pushes (the #148 mechanism).
4. **Tests seed full-entity mocks where the document selects a lean shape**, so the green suite certifies the SDK's *belief* about the wire, not the server's answer (the dominant mask family: #120, #127–#131).
5. **The self-verifying example is outside CI and its drift probes assert pre-fix bugs**, so the runnable contract has been red on master for several commits (#140/#141/#145/#142).

---

## 2. Verified gaps

### 2A. New findings this run (full blocks)

#### G1. Fresh `dart pub get` is base-red: `zuraffa_core dev.73` moves `ZfaWatch` and changes the pipeline Error boundary — **High** — **Filed as #148**

- **Location**: `pubspec.yaml:20` (`zuraffa_core: ^8.0.0-dev.72`); `api.txt:45845-45849`; `test/v8/vendure_client_test.dart:628-643`; kernel `zuraffa_core-8.0.0-dev.73/lib/src/runtime/pipeline/zfa_middleware.dart:112-114` (vs dev.72 `:100-106`).
- **Defective/changed contract**: dev.73 added
  ```dart
  } on Object catch (error, stackTrace) {
    return Err<O, AppFailure>(AppFailure.from(error, stackTrace));
  }
  ```
  to `ZfaPipeline.run`, and moved `ZfaWatch` to `src/durable/store/zfa_watch.dart`.
- **Concrete failure (executed)**: clean clone + `dart pub get` (resolves core **dev.73**, published `2026-12-31T15:44Z`, after HEAD's cancelled CI at `06:29Z`) → `dart run zuraffa_ci:api_summary --check` exits 1 (the single `ZfaWatch`/`zfa_watch.dart` hunk) and `dart test -j 2` ends `+187 -2`: `api_surface_test` and the #90 test "a non-HTTP Error from the transport propagates" fail — the latter now observes `Err(UnexpectedFailure(message: Bad state: transport bug))` instead of a thrown `StateError`.
- **Attribution proof (executed)**: a temporary gitignored `pubspec_overrides.yaml` pinning core to exact `8.0.0-dev.72` → the client file passes **30/30** and `api_summary --check` exits 0; removing the override reproduces both. Under dev.72 the full suite is `+189 All tests passed!` and coverage gates pass (lib 58.22%, commerce 87.6%).
- **Mask**: no lockfile is committed (`pubspec.lock` gitignored) and HEAD's only CI run was cancelled, so the drift was never observed.
- **Single-PR fix**: adopt dev.73 — bump the core floor, regenerate `api.txt` with `api_summary --write`, and reconcile the one obsolete handler-Error test to assert the typed `Err` while keeping the decode/dispose Error-propagation tests (full blueprint in #148).
- **Filed as**: https://github.com/arrrrny/zuraffa_vendure/issues/148. Fold-in evidence (extend exact pinning to core/codegen) posted to #122.

#### G2. The README's primary sample calls a non-existent `client.query/mutate(..., parse:)` API — **Medium (guaranteed compile error in the front-page sample)** — **Filed as #150**

- **Location**: `README.md:64-78`; the only matching helper is the **private test extension** `test/v8/vendure_client_test.dart:13-27`; `VendureClient` has no `query`/`mutate` (`lib/src/v8/vendure_client.dart:30`).
- **Failure**: a consumer copying the first sample gets `The method 'query' isn't defined for the type 'VendureClient'` (and `mutate`, and the `parse:` parameter). `zuraffa_graphql dev.72` exports no such extension.
- **Mask**: docs are not compiled by `dart analyze` (markdown) and the example uses its own `req_*` harness, not the README block.
- **Single-PR fix**: rewrite the block to the public `execute(GraphqlOperation(..., decodeData:))` shape already shown in `lib/vendure.dart:10-21` (blueprint in #150).
- **Filed as**: https://github.com/arrrrny/zuraffa_vendure/issues/150.

#### G3. Keyword-escaped enum members break generated boundary codecs (`LanguageCode.as$`/`is$`) — **Medium (High for `as`/`is` locales)** — **Filed upstream as arrrrny/zorphy#1719**

- **Location (consumer)**: `lib/src/domain/entities/types/language_code.dart:8,66,171,229,326-333`; generated decode `channel.zorphy.dart:321-328` + force-unwrap `:449`; encode `channel.zorphy.dart:486`; **51** `enumByName<LanguageCode>` sites across 25 codecs, **0** `LanguageCode.fromWire` calls.
- **Location (root cause)**: `zorphy-3.11.8/lib/src/emission/boundary_codec_emitter/decode.dart:28-40` and `decode_collections.dart:184-190,259-260` always emit name-based `ZorphyPatchWire.enumByName`; runtime `zorphy_annotation-3.11.8/lib/src/patch_wire/wire_value.dart:212-238` matches `candidate.name`.
- **Mechanism**: `LanguageCode.as$.name == 'as$'`, so a real wire `"as"`/`"is"` matches nothing → violation + null → required-field `!`/boundary failure; encode writes `"as$"`/`"is$"`. `activeChannel` decodes through `Channel.fromWire` (`vendure_system.dart:40-42`), so an Assamese/Icelandic channel breaks `activeChannel` and country/translation reads.
- **Mask**: `test/v8/entity_enum_wire_test.dart` covers only `CurrencyCode`/`OrderType`/`ErrorCode`; no test feeds every `LanguageCode.wire` through an entity codec.
- **Single-PR fix**: in **zorphy**, prefer an enum's own `fromWire`/`toWire` when present, else name matching; add a keyword-member regression; then vendure regenerates (no hand edits to `*.zorphy.dart`).
- **Filed as**: https://github.com/arrrrny/zorphy/issues/1719 (cross-repo kernel defect per the fleet "fix once at the package level" rule). Consumer tracker: this report; no vendure issue duplicated because the fix cannot land in vendure without a hand-edited generated file.

#### G4. `VendureCommerceGateway._firstEvent` can hang forever on a silent subscription — **Medium** — **Filed by the concurrent run as #149 (covered, not duplicated)**

- **Location**: `lib/src/v8/commerce/vendure_commerce_gateway.dart:218-239` (`_port.subscribe(...).take(1).toList()` with no timeout/cancellation race).
- **Verification**: code read confirms the asymmetry with `VendureClient._raceWithCancellation` (`vendure_client.dart:412-431`); no built-in operation is a subscription today, so reachability is the custom-subscription path. The concurrent run produced a watchdog probe and filed the full sniper spec as **#149**; this run does not open a duplicate.
- **Filed as**: https://github.com/arrrrny/zuraffa_vendure/issues/149 (canonical; concurrent oracle run).

### 2B. Re-verification of the 2026-12-29 issue set at `22f6108`

Every issue below was checked against current source by the lead or a slice agent; **all remain open and the cited code is still present** unless noted. Full sniper blocks already live in the issues and in PR #146's reports, so this matrix is the dedup-correct record (no duplicate issues opened).

| Issue | Defect (one line) | Current anchor at `22f6108` | Status |
| --- | --- | --- | --- |
| #107/#127 | resetPassword unknown spread + wrong success typename + missing `permissions` | `customer_auth_documents.dart:225` (`...on PasswordValidationFailedError`); `vendure_auth.dart:99-101` (`PasswordReset`/`Success`); no `permissions` in 5 channel selections | Open, still present |
| #108/#131 | shipping/payment quotes decoded as full `ShippingMethod`/`PaymentMethod` | `vendure_order.dart:63-80` (`ShippingMethod.fromWire`/`PaymentMethod.fromWire`) | Open, still present; zero tests call the two use cases |
| #110 | logoutAndClear leaves identity singleton slots populated | `vendure_auth.dart` logout path; `commerce_test.dart:381-391` asserts token only | Open; prerequisite #109 merged but eviction not added |
| #111 | mutation survivor: `refreshThroughSingleton` slot registration untested | `vendure_store_repository.dart:144`; only `readThroughSingleton` tested (`commerce_test.dart:761`) | Open; nightly mutation gate still red (runs 12-28…12-31 failure) |
| #112/#132 | malformed `errors`/`path`/`code` casts escape; first-error-only classification | `vendure_client.dart:491,496` (`as List?`/`as List?` path), `vendure_exchange.dart:70` (`extensions['code'] as String?`), `vendure_client.dart:347-358` | Open; partial hardening present (`if error is Map`, extensions `is Map`) but the three cited casts remain |
| #113 | drain counts an error-union rejection as pushed and retires it | `vendure_order.dart:294-307` (any `Ok`→pushed); outbox `vendure_order_outbox.dart:153-179` | Open; success-only drain test `commerce_test.dart:445` |
| #114 | HTTP 5xx queued as offline edit (every `NetworkFailure` counts) | `vendure_order.dart:324-327` (`failure is NetworkFailure` with no `statusCode == null`) | Open, still present |
| #115/#137 | `GraphqlOperation` name collision transport vs commerce | `vendure_commerce_intent.dart:168`; `hide GraphqlOperation` still in 4 test files | Open, rename not done |
| #116 | registerDescriptors 51/60; hand-copied test set | `vendure_module.dart:170-223` = **51** entries; generated single-key descriptors = **60**; missing the same 9 admin types | Open; count re-measured 51 vs 60 |
| #117/#136 | substring `$languageCode` match; empty currency/apiKey injected | `vendure_channel_interceptor.dart:88,92-94` (no word boundary, no currency non-empty), `:60` (apiKey null-only) | Open, still present |
| #118/#144 | no document↔SDL conformance gate | no `document_schema*_test.dart`; `entity_operation_descriptor_test.dart:87` is parse-only | Open; the live unknown type proves the gap |
| #119 | stale v7 spec/.zfa.json/local_ci pin | `.zfa.json` present; `scripts/local_ci.sh`/`zci_engine.sh` default `^1.4.0` | Open, still present |
| #120 | InMemoryServer unseeded root → `{root:null}` false-pass | `in_memory_vendure_server.dart:47-52` (no `containsKey`); no `seedNull` | Open; `commerce_test.dart:509` uses explicit null (honest) |
| #121 | context param, duplicated `_decodeNullable`/`_Wire`, lenient totalItems/tax, nullable roots | `vendure_order.dart:353-371`; `vendure_customer.dart` twin; `vendure_catalog.dart:54-58`; `vendure_system.dart:135`; phantom typenames `vendure_commerce_decode.dart:68,78,79` | Open, mostly unchanged |
| #122 | exact graphql pin vs caret; defaultLanguageCode doc; params doc; phantom names; gate bump | `pubspec.yaml:21-24` comment "Pinned exactly" over `^…dev.72`; mutation gate bump **landed** (`^0.20.2`) | Open, partially done; dev.73 evidence comment added this run |
| #123 | lean selections mapped onto full entities via shells | `vendure_order_mapping.dart:118-121,189,197,219-298`; `vendure_catalog_mapping.dart`; shells now test-pinned | Open epic |
| #124 | split admin vocabulary out of main barrel | `lib/vendure.dart` → `v8.dart` + all `exports.dart`; admin types exported | Open spec |
| #125 | nightly mutation gate files/updates one tracking issue | `.github/workflows/mutation.yaml` has no issue step | Open |
| #126 | untested reactive surfaces + coverage ratchet | watch test now exists (`commerce_test.dart:737`); still missing post-cancel event, `watchAll`, `watchAsStream` dedup, params fallback, `PooledSubscriptionPort.execute`; floor still 57.81 | Open, partially landed |
| #128 | activeOrder/orderByCode document-shape mapper | `vendure_order.dart:353-371` still `Order.fromWire` | Open |
| #129 | product/facet detail document-shape mappers | `vendure_catalog.dart:86-127` | Open |
| #130 | customer/address/country/history document-shape mappers | `vendure_customer.dart` decoders; `vendure_system.dart:45-62` | Open |
| #133 | `stop()` must not throw + release HTTP client when dispose throws | `vendure_module.dart:147-160` (await dispose before `_releaseTransport`, no guard); failed-start `:138-141` | Open |
| #134 | detach per-request cancellation listener | `vendure_client.dart:424-430` (`onCancel.then`, no detach) | Open |
| #135 | count factory subs on listen; reset single-port state on dispose | `vendure_client.dart:202` increment before listen; `:632-648` dispose leaves `_singlePort*`; `:652-656` count | Open |
| #140 | revert #96 bool-envelope example probes | `example/bin/src/req_commerce.dart:1831-1875,2004-2040` | Open; probes still assert old `false` |
| #141 | revert #1983 union-root example workaround | `example/bin/src/req_domain_ops.dart` markers at 44,105,466,692,1090,1513 | Open; union roots typed in tree |
| #142 | run the self-verifying example in CI | `.github/workflows/ci.yaml:31-65` has no example job | Open |
| #143 | stale MIGRATION/CHANGELOG/spec claims | `MIGRATION-V8.md`, `CHANGELOG.md`, `specs/001` | Open |
| #144 | SDL conformance test | absent (same root as #118) | Open |
| #145 | revert #94/#95 example probes | `req_commerce.dart:755-800,2149-2190` | Open; first example failure is REQ-05 |
| #74 | decompose >600-LOC files + coverage floor | original 4 lib offenders split; remaining >600 hand-written: `vendure_client.dart` 702; tests `vendure_client_test.dart` 1002, `commerce_test.dart` 958; example `req_commerce.dart` 2827, `req_domain_ops.dart` 2157, `reqs_runtime.dart` 621; `vendure_module_test.dart` 602 | Epic open; scope shifted to tests/example |
| #100 | codegen-side golden remainder for #1983 | cross-repo tracking | Open |
| #106 | migrate generator/tests to `zuraffa_codegen/graphql.dart` barrel; reconcile exact pin | `tool/generate_shop_api.dart:32-36` still 5 `src/graphql` imports; 3 test `src/graphql` imports; codegen pin now `^dev.72` | Open; barrel not in resolved dev.72 |

**Example gate (static + prior executed evidence).** The example slice (17 findings EX1–EX17) verified the self-verifying example is red at REQ-05 (`req_commerce.dart:789-795` still asserts the document selects `rate` while `vendure_commerce_operation.dart:29` selects `value`), then REQ-08 (#96), REQ-09 (#95), REQ-12–15 (#1983). This run's own `dart run example/bin/vendure_example.dart` under concurrent host load produced no output within a 240 s watchdog (first compile contention with two coverage runs); the red state is nevertheless established statically and by the executed evidence already recorded in #140/#141/#145. The runner is fail-closed but aborts all 16 REQs at the first throw (EX6).

---

## 3. Not verified

- **Live example execution** on an unloaded host (watchdog timeout under concurrent Dart builds); static proof + existing issue run evidence used instead.
- **A runtime probe of G3 (`as`/`is` enum decode)** was not executed (avoided a third concurrent kernel compile); the defect is proven directly from the quoted emitter/helper source and the generated call sites. A one-line entity round-trip test is specified in zorphy#1719.
- **The commerce-features slice agent** was blocked by its model provider mid-run; its files (`vendure_auth/customer/catalog/system` + the six document libraries) were instead covered by the lead's core reads, the test slice's per-case audit, and the pinned issue bodies #107/#121/#127–#131.
- **The domain-operations slice report** did not land before consolidation; operation-tree concerns are covered by #107/#115/#116/#127 and the lead's read of `vendure_commerce_operation.dart` + `cart_documents.dart`.
- **Real Vendure server behavior** (the SDK is verified against the committed merged SDL fixtures and generated mock wires, not a live shop).
- **Mutation gate re-sweep** was not run (360-min CI job; the open #111 survivor and the nightly red runs are the evidence).

## 4. Disproved hypotheses (refutation ledger highlights)

- **"Keyed `getOrderByCode` read poisons the active-order singleton slot."** — Disproved: `getOrderByCode` is a plain `VendureCommerceUseCase` (`vendure_order.dart:58-62`), not the cached repository; only `getActiveOrder` is singleton-cached, and mutation `onValue` puts are intended retargets (`:344`). The broad `_put` slot loop (`vendure_store_repository.dart:51-56`) currently has a single slot per repository.
- **"The outbox unknown-operation branch is an unhandled poison-message crash."** — Disproved as a *new* defect: it is explicitly test-pinned at `commerce_test.dart:925` ("a queued unknown operation stamps retry and never runs"), returns `vendure.outbox.unknown_operation`, and the kernel outbox contract is "never drop a local edit" (`zfa_sync_outbox` `recordAttempt` doc). The residual design trade-off (no dead-letter; a permanently unknown op retries forever and blocks the in-order batch) is recorded as **ENG2 (Medium, pending)**, not a bug.
- **"The cart mapper reads fields the cart fragment does not select."** — Disproved field-by-field: every strict `_Wire` reader in `cartOrderFromWire` (`vendure_order_mapping.dart:36-122`) has a matching selection in `cartOrderFragment`/`CartOrderLine`/`CartShippingLine`/`CartDiscount` (`cart_documents.dart:4-113`); unselected relations use `fromTrusted` shells. The remaining issue is shell fidelity (#123), not a missing-field throw.
- **"`decodeUnionSuccess` returning true for `{success:false}` is a live bug."** — Not reachable: Vendure union success members carry no boolean except the dedicated logout/delete `Success{success}` paths, which already decode the nested bool (#96/#140). Recorded as a Low hardening note (TDD14), not filed.
- **"The 13 import cycles are layering violations."** — Disproved as architecture defects: all are schema-inherent cycles among generated-adjacent entity shells (`Order↔OrderLine↔Fulfillment`, `Product↔ProductVariant`, …), legal in Dart; the hand-written `v8/` runtime graph is acyclic.

## 5. Validation run (Phase 2b)

Executed in the pinned clone, concurrency capped at 2:

| Command | Result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test tool example/bin` | **PASS** (exit 0) |
| `dart analyze --fatal-infos` | **PASS** — "No issues found!" |
| `dart run zuraffa_ci:api_summary --check` (fresh dev.73 resolve) | **FAIL** (exit 1) — `ZfaWatch`/`zfa_watch.dart` golden hunk |
| `dart test -j 2 --timeout 300s` (fresh dev.73 resolve) | **FAIL** `+187 -2` (api_surface, #90 transport-Error test) |
| Same suite with core pinned exact dev.72 | **PASS** `+189 All tests passed!` (client file alone 30/30) |
| `dart run zuraffa_ci:api_summary --check` under dev.72 | **PASS** |
| `dart test -j 2 --coverage=coverage` + `format_coverage` + `check_coverage_floor` + `check_coverage 80` (dev.72) | **PASS** — lib **58.22% (1775/3049)** vs floor 57.81; commerce **87.6% (1325/1513)** vs 80 |

**Last completed hosted CI on `master`**: success `7bc29e5` (2026-12-30T14:20Z); the only run for HEAD `22f6108` (2026-12-31T06:29Z) was **cancelled**, so HEAD has no completed certification and dev.73 landed after that run.

## Appendix: refutation ledger (selected)

```text
H1  Fresh-clone test red is a vendure source regression → DISPROVED — exact core dev.72 override makes both gates green; dev.73 pipeline/golden change is the cause (G1/#148).
H2  _failureFor and _isUnauthenticated classify consistently → VERIFIED mismatch — first-error-only switch (client:347) vs errors.any (session:164); covered by #132.
H3  errors:'oops' still throws raw TypeError at HEAD → PARTIALLY DISPROVED — non-list errors and non-map entries are now tolerated (client:491-503); residual unguarded path cast (:496) and code cast (exchange:70) remain → #112/#132.
H4  registerDescriptors registers all generated entities → DISPROVED — 51 list entries vs 60 single-key descriptors; 9 admin types absent (#116).
H5  Cart mutation decode can throw on a real cart selection → DISPROVED — field-by-field selection/reader agreement (cart_documents ↔ order_mapping).
H6  Keyed order read poisons active-order slot → DISPROVED — getOrderByCode bypasses the repository (order.dart:58).
H7  Unknown outbox operation crashes the drain → DISPROVED — typed Err + retry, test-pinned at commerce_test.dart:925; no dead-letter is the residual ENG2 trade-off.
H8  LanguageCode.as$/is$ round-trip through entity codecs → VERIFIED broken — name-only enumByName + .name encode (G3/zorphy#1719).
H9  README query/mutate sample is valid public API → DISPROVED — helper is test-private (test:13-27); no public method (#150).
H10 _firstEvent honours cancellation/deadline → DISPROVED — bare take(1).toList (gateway:224-227); #149 canonical.
H11 Coverage floor fails at HEAD → DISPROVED — measured 58.22% ≥ 57.81 and commerce 87.6% ≥ 80.
H12 The 13 import cycles are v8 layering cycles → DISPROVED — generated entity relation cycles only.
```
