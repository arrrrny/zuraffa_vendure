# TDD Audit Report — `arrrrny/zuraffa_vendure` test surface @ `22f6108`

- **Repo / HEAD**: `arrrrny/zuraffa_vendure` @ `22f6108af15d8a3af6e49a4c78852b465dcc03cd` · **Date** 2026-12-31
- **Flavor**: Pure Dart (`dart test`, `dart_test.yaml` concurrency 2, timeout 300s)
- **Mode**: `oracle-whole` (reuses Step 0/1 reads, gates and the full 23-file test inventory from the test-slice agent)
- **Scoring schema**: `oracle-tdd-score/v1` — canonical calculator, **blind** (`tdd-score.json` written before reading any prior TDD report; none exists in-tree).
- **Inventory**: **23 test files / 5,323 LOC / 186 `test(` cases / 34 groups / 0 skips / 0 TODO / 0 commented tests**; harness 4 files / 660 LOC. Production `lib/src/v8` = 39 files ≈ 9,000 LOC. Feature-organized tests behind barrels (no mirrored `test/lib/src/...` tree, no `test-pairing-baseline.txt`, no `check_test_pairing.sh`).
- **Issue policy**: only **Urgent** auto-files; the one Urgent (base-red) is the same root cause as oracle G1 → **#148** (already filed). All High/Medium/Low stay **pending**; most are the exact test plans already specified in open issues #111/#120/#126/#132/#134/#135/#136/#117/#116/#113/#114/#110/#118/#144.

> **Score: raw 82.9 → capped 74.0 (`C`)** by the Urgent base-red. Pillars: Pairing **88.2 B+**, Anti-Mask **80.2 B**, Mutation **83.7 B**, Isolation **79.2 C+** (the −18 base-red gate penalty dominates). The suite is disciplined (deterministic, no skips, 530 expectations, strong cart/auth/channel/client tests) but **masks the document-shape decoder defects with full-entity mocks** and leaves the mutation gate with a live survivor. After #148: **86.5**; after the High mask set: **92.4**; after Medium: **98.3**.

## 1. Blind scorecard & projected milestones

| Pillar (weight) | Score | Grade | Defect pen. | Gate pen. |
| --- | ---: | :---: | ---: | ---: |
| Pairing & surface coverage (25%) | 88.2 | B+ | −6.25 | −5.55 (floor 57.81<80 target) |
| Anti-mask & boundary fidelity (30%) | 80.2 | B | −19.81 | 0 |
| Mutation resilience (25%) | 83.7 | B | −4.62 | −11.68 (scope 9/335) |
| Determinism, isolation & hygiene (20%) | 79.2 | C+ | −2.83 | −18.0 (base-red) |
| **Overall** | **74.0** (raw **82.9**) | **C** | — | capped by 1 Urgent |

| Milestone | Pairing | Anti-mask | Mutation | Isolation | Overall |
| --- | ---: | ---: | ---: | ---: | ---: |
| Current | 88.2 | 80.2 | 83.7 | 79.2 | **74.0** (raw 82.9) |
| After Urgent (#148) | 88.2 | 80.2 | 83.7 | 97.2 | **86.5** |
| After High (masks + survivor) | ~94 | ~95 | ~92 | ~97 | **92.4** |
| After Medium | 100 | ~99 | ~99 | 100 | **98.3** |
| After ALL | 100 | 100 | 100 | 100 | **100.0 A+** |

## 2. Measured test-surface inventory & gate health

- **Modes**: 2 files use the real `VendureClient` over `http/testing.MockClient` (`vendure_client_test.dart` 30, `vendure_module_test.dart` 11 + real loopback WS); 9 commerce files use `FakeVendureClient`/`FakeGraphqlPort`+`InMemoryVendureServer`; 6+ are pure codec/string/golden tests. **0 commerce tests traverse the real HTTP seam** (so #114's 5xx classification is untested end-to-end).
- **Pairing (feature layout)**: of 39 `lib/src/v8` files, **29 directly asserted · 10 indirect-only · 0 unreached** (per-file map in the test-slice report). Mirrored-path ratio is 0/335 but the repo does not enforce 1:1 mirroring, so the formula's pairing telemetry penalty is **not** applied; the floor-target penalty is.
- **Mutation**: `mutation-scope.xml` lists **9 files** (all exist) and runs `dart test -j 2 test/v8/commerce`; the nightly gate has been red with one survivor `vendure_store_repository.dart:144` (`removeVoidCall1`) — #111. No `mutation-swept.txt`/backlog ledger.
- **Coverage**: committed floor **57.81**; this run measured **58.22% (1775/3049)** lib and **87.6% (1325/1513)** commerce under dev.72 — both gates pass.
- **Determinism**: `DateTime.now()` in lib/test **0**; `Future.delayed` **0**; temp dirs **0**; real sockets only ephemeral `port: 0`; `Directory.current` **2** references in one read-only pubspec-walk test (`commerce_test.dart:30,36`); test `// ignore:` **0**; hardcoded dev-version literals only in explanatory comments.
- **Harness false-pass**: `InMemoryVendureServer.handle` returns `{root: _data[root]}` for an unseeded root (`in_memory_vendure_server.dart:51`) — #120.

## 3. Worker-ready issue summary

| ID | Pri | Pillar | Title (one line) | Canonical home |
| --- | --- | --- | --- | --- |
| TDD1 | Urgent | isolation | Base-red suite on fresh dev.73 resolve | **#148** |
| TDD2 | High | anti_mask | Order detail/history tested only via full trusted wires | #128 |
| TDD3 | High | anti_mask | Product/facet detail + quote methods masked by full mocks | #129/#131 |
| TDD4 | High | anti_mask | resetPassword/auth success masked by fictional typename + over-complete mock | #127 |
| TDD5 | High | anti_mask | Unseeded fake root `null` false-passes as empty | #120 |
| TDD6 | High | mutation | Kill `refreshThroughSingleton` survivor | #111 |
| TDD7 | High | anti_mask | 10 order mutations asserted by id only | this report (hardening) |
| TDD8 | Med | pairing | Reactive surfaces: post-cancel event, `watchAll`, dedup, params fallback, pooled execute | #126 |
| TDD9 | Med | pairing | `custom.mutate` zero tests; subscription conflict/dispose branches partial | this report |
| TDD10 | Med | anti_mask | Document tests parse/`contains` only; add SDL conformance | #118/#144 |
| TDD11 | Med | mutation | Widen mutation scope + add swept/backlog ledger | #111/#126 |
| TDD12 | Med | isolation | Example runner aborts all REQs at first throw (no per-REQ isolation) | #142/example |
| TDD13 | Med | pairing | No tests for `lib/src/v8/testing` harness; `rootFieldOf` untested directly | #120/#126 |
| TDD14 | Med | anti_mask | Union-regression tests are `isNotNull`-only; `decodeUnionSuccess` bool hardening | this report |
| TDD15 | Low | anti_mask | Missing malformed controls for `totalItems`/tax `value` fallbacks | #121 |
| TDD16 | Low | isolation | `Directory.current`-coupled pubspec walk | this report |
| TDD17 | Low | pairing | Coverage floor 57.81% below the 80% core target | #126 |

## 4. Detailed zero-improvisation specs

> Commands run from the package root with `-j 2`/`--concurrency=2`. Every new test must be RED first where it tracks an open bug (or GREEN-and-mutant-killing for hardening), per the stated proof.

**TDD1 (Urgent, isolation) — base-red.** Tracked by **#148**; acceptance: fresh clone `dart pub get` (core dev.73) → `dart run zuraffa_ci:api_summary --check` 0 and `dart test -j 2` 0 after the golden regen + the one reconciled Error-normalization test. RED proof is the current `+187 -2` log in `gates/test.log`.

**TDD2 (High, anti-mask) — order detail.** New `test/v8/commerce/order_detail_decode_test.dart`. Build the wire from `GetActiveOrderDataMockData.single(seed:0).toWire()['activeOrder']` (the document-exact shape, NOT `OrderMockData`), call the same decode `activeOrder()` uses, and assert `Ok` with `lines.length`, `totalWithTax`, `currencyCode`, one `fulfillments[0].id`; then a malformed variant (remove `total`) → `Err` code `vendure.boundary`. RED today: `Order.fromWire` returns `BoundaryErr` (violations listed in #128). Command `dart test -j 2 test/v8/commerce/order_detail_decode_test.dart`.

**TDD3 (High, anti-mask) — catalog + quotes.** New `catalog_detail_decode_test.dart` (document-exact `GetProductByIdData…['product']`, `GetFacetData…['facet']` → `productById`/`getFacet`; assert selected fields; RED per #129) and `quote_decode_test.dart`: seed `eligibleShippingMethods` with `{id,code,name,description,price,priceWithTax,metadata}` and payment `{id,code,name,description,isEligible,eligibilityMessage,customFields}`; call `getShippingMethods()`/`getPaymentMethods()`; expect `Ok<List<ShippingMethodQuote>>` / `Ok<List<PaymentMethodQuote>>` with `price == 1.5`, `isEligible == true`. RED today: full-entity `BoundaryErr` (#131).

**TDD4 (High, anti-mask) — auth.** In `commerce_domains_test.dart` replace the `{'__typename':'PasswordReset'}` seed (line ~41) with `{'__typename':'CurrentUser','id':'u1','identifier':'a@b.c','channels':[{'id':'c1','token':'t','code':'default','permissions':[]}]}`; expect `resetPassword` → `Ok(true)`; add `{'__typename':'PasswordValidationError','errorCode':'PASSWORD_VALIDATION_ERROR',...}` → typed failure. Add the same `permissions: []` to the four other channel seeds (#127). RED today: `Ok(false)` / `BoundaryErr`.

**TDD5 (High, anti-mask) — fake unscripted.** In `in_memory_vendure_server.dart` add `seedNull(root)` and make `handle` throw `AppFailure.notFound(code:'vendure.fake_unscripted')` when `!_data.containsKey(rootField)`; add `test/v8/testing/in_memory_vendure_server_test.dart` asserting unseeded → `Err` code `vendure.fake_unscripted`, `seedNull('activeOrder')` → `Ok(null)` through `VendureCommerce.create`. Update every test that relied on the implicit null to call `seedNull` (list in #120). Command `dart test -j 2 test/v8`.

**TDD6 (High, mutation).** Add the exact `refreshThroughSingleton registers the slot so a later put retargets it` test from #111 to `commerce_test.dart` group "store repository" (~line 736): `refreshThroughSingleton('k', fetch)` → `cached('k')?.id == first.id`; `put(second)` → `cached('k')?.id == second.id`; plus the non-singleton negative control. Verify with `dart run zuraffa_mutation_gate:zmutation_gate --out mutation-out` → 0 survivors in `vendure_store_repository.dart`.

**TDD7 (High, anti-mask).** For each of the 10 order mutations in `commerce_domains_test.dart:227`, after the id assertion add `expect(order.lines, isNotEmpty)` / `expect(order.total, isA<num>())` against the existing `orderWire()` seed, and assert the sent document root via `client.port.sent.last.document` contains the cart fragment; add one wrong-type field (`quantity:'x'`) → boundary `Err`. This converts id-only tests into mapper tests.

**TDD8 (Medium, pairing).** Add to `commerce_test.dart`/a new `store_repository_watch_test.dart`: after `watch(key)` emits `[a,b]`, cancel, `put(c)`, pump, assert no third event; `watchAll` length transitions; `watchAsStream` suppresses an equal instance; client `subscriptionConnectionParams` root fallback and latest-pooled context (#126 K25/K26); `PooledSubscriptionPort.execute` delegates (K27).

**TDD9 (Medium, pairing).** In `gateway_operation_name_test.dart` add a `custom.mutate` case (currently only `query`): `VendureCustomOperations.mutate(VendureGraphqlOperation(...))` → port receives mutation kind + variables and decodes. Add the single-port `subscription_channel_conflict` after `dispose()` reset (#135) and a never-listened factory subscribe count == 0.

**TDD10 (Medium, anti-mask).** Add `test/v8/commerce/document_schema_test.dart` per #144: merge the two SDL fixtures exactly like `generate_shop_api.dart:111-148`, iterate `VendureCommerceOperation.values` (+4 standalone constants), parse with `GraphqlDocumentParser`, walk selections and assert field/argument/type/spread validity; include the two negative self-tests (`nope` field, unused `$x`). RED today on the known `PasswordValidationFailedError` until #127 lands — so land #127 first or mark the one known error with a tracked issue reference (do not weaken the check).

**TDD11 (Medium, mutation).** After #111 is green, widen `mutation-scope.xml` one file at a time (order/customer/catalog mappings, gateway, decode) only when each sweeps clean at 100% (the file's stated WIDENING rule); add `mutation-swept.txt` recording date/commit per swept file. Do not lower the 100% expectation.

**TDD12 (Medium, isolation).** In `example/bin/vendure_example.dart`/`reqs_runtime.dart` wrap each REQ in its own try/catch that records `PASS/WORKAROUND/FAIL` and continues; exit non-zero if any FAIL. Add a test that a throwing REQ-05 does not prevent REQ-06..16 from running. (Lands with the #140/#141/#145 reverts and #142 CI job.)

**TDD13 (Medium, pairing).** New `test/v8/testing/root_field_scanner_test.dart`: table of documents (anonymous query, named query with variables, fragment+query, mutation, subscription, comments, commas) → `rootFieldOf` expected root; plus `InMemoryVendureServer` token rejection and `calls` counting.

**TDD14 (Medium, anti-mask).** Strengthen the two union-regression tests (`add_item_to_order_union_regression_test.dart`, `search_result_union_regression_test.dart`) to assert the decoded variant and a field value (e.g. `order.lines`/`price.amount`), not just `isNotNull`. Add a `decodeUnionSuccess` negative control: a success-shaped map carrying `success:false` is either honored as `false` or documented as impossible for that union (decide with #121; the dedicated logout/delete paths already read the bool).

**TDD15 (Low, anti-mask).** In `catalog_summary_test.dart` seed a connection missing `totalItems` and assert the strict behavior (#121d: today it silently uses `items.length`); in the tax test seed `value:'bad'` and assert a boundary failure instead of `0` (#121e).

**TDD16 (Low, isolation).** Replace the `Directory.current` pubspec walk in `commerce_test.dart:30-36` with a path derived from `Platform.script`/the package config or a constant relative path, so the test is CWD-independent under `-j 2`.

**TDD17 (Low, pairing).** After the #126 reactive tests and #128–#131 decoder tests land, re-run the CI coverage command and ratchet `coverage-floor.txt` to the measured value (never lower); target the commerce core toward the existing 80% gate.

## 5. Not verified

- A live `dart run zuraffa_mutation_gate` sweep (360-min nightly job; the #111 survivor and nightly red runs are the evidence).
- The example's end-to-end run on an unloaded host (concurrent coverage contention; static + existing issue run evidence used).
- Coverage of the example package (its own `pubspec.yaml`; CI does not run it — #142).

## Appendix B: machine index

See `tdd-score.json` (full calculator output) and the ready-to-file bundle `tdd-issues-manifest.json` + `issues/TDD1..TDD17_*.md` in the harvest directory. Minimal labels: `chore` (+ `high` for High/Urgent where the repo has that label; this repo currently has **no `high` label**, so only `bug`/`chore`/`spec` are used).
