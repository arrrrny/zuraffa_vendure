# TDD Audit Report — arrrrrny/zuraffa_vendure @ 22f6108

- **Repo / HEAD**: `arrrrny/zuraffa_vendure` @ `22f6108af15d8a3af6e49a4c78852b465dcc03cd` (base: `master`)
- **Date**: `2026-12-31`
- **Version**: `8.0.0-dev.72` (`pubspec.yaml`)
- **Flavor / Layout**: `Pure Dart` · `Single package` (+ `example/` app, `publish_to: none`)
- **Mode**: `oracle-whole (reused Step 0/1 from ORACLE_AUDIT_REPORT_2026-12-31.md)`
- **Dependency pins**: `dart@3.14.0`, `zuraffa_core@8.0.0-dev.73` (fresh resolve; `pubspec.yaml` floor is `^8.0.0-dev.72`), `zuraffa_graphql@8.0.0-dev.72`, `zuraffa_codegen@8.0.0-dev.72`, `zorphy@3.11.8`, `test@1.34.0`
- **Excluded open issues**: `#74`, `#100`, `#106`–`#148` (snapshot `2026-12-31T18:43:07Z`; `#148` folded in)
- **Scoring schema**: `oracle-tdd-score/v1` (blind-scored; locked before any prior report was opened)
- **Overall TDD Score**: **`74.0/100 (C)`** — raw `87.3 (B+)`, capped at `74.0` by `1` Urgent (the base-red gate)
- **Total Worker-Ready Issues**: Urgent `1` · High `3` · Medium `5` · Low `3` = `12`
- **Issue-filing policy**: Only **`real-defect`** findings are eligible. **`Urgent`** is created automatically; **`High`**, **`Medium`**, and **`Low`** remain `pending` until explicitly requested. `Disproved` and `Unverifiable` are **never** filed.

> **Direct-run commands (`oracle-create-issue`)**
> - File **ALL** remaining real defects: `oracle-create-issue TDD_AUDIT_REPORT_2026-12-31.md ALL`
> - File by tier: `oracle-create-issue TDD_AUDIT_REPORT_2026-12-31.md urgent` | `high` | `medium` | `low`
> - Ready-to-file bundle: `python3 bulk-create-issues.py --repo arrrrrny/zuraffa_vendure --manifest <dir>/tdd-issues-manifest.json --issues-dir <dir>/issues`

## 1. Blind TDD Scorecard & Projected Post-Fix Milestones

### Pillar scores (`oracle-tdd-score/v1` — `eKLOC = 23.641`, `S = 2.107`)

| Pillar (weight) | Score | Grade | Defect pen. | Gate pen. | U | H | M | L | Summary (1 line, anchored) |
| --- | ---: | :---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Pairing & Surface Coverage (25%) | `96.0` | `A+` | `-4.0` | `-0.0` | 0 | 0 | 2 | 0 | `mutation-scope.xml` covers 9 of 33 hand-written files (`TDD8`); `_firstEvent` and `_decrementing` have no behavioural test (`TDD6`) |
| Anti-Mask & Boundary Fidelity (30%) | `86.5` | `B+` | `-13.5` | `-0.0` | 0 | 2 | 2 | 2 | The fake seeds full-`Order` wires for the lean cart documents (`TDD2`), `InMemoryVendureServer` answers `{root: null}` for unseeded roots (`TDD5`) |
| Mutation Resilience & Assertion Strength (25%) | `84.5` | `B` | `-6.8` | `-8.7` | 0 | 1 | 1 | 0 | Nightly gate red since Dec 22 (`TDD4`); 24 of 33 hand-written files carry `0%` mutation pressure (`TDD9`) |
| Determinism, Isolation & TDD Hygiene (20%) | `81.3` | `B` | `-0.7` | `-18.0` | 1 | 0 | 0 | 1 | Base-red suite under the fresh resolve (`TDD1`); `M10` sleeps 500 ms on the wall clock (`TDD11`) |
| **Overall** *(raw: `87.3`)* | **`74.0`** | **`C`** | — | — | **1** | **3** | **5** | **3** | *(capped at `74.0` by `1` Urgent)* |

### Projected score after applying fixes (deterministic, assuming no new defects)

| Milestone | Pairing | Anti-Mask | Mutation | Isolation | Overall (raw) | Grade | Δ vs current |
| --- | ---: | ---: | ---: | ---: | ---: | :---: | ---: |
| **Current** | 96.0 | 86.5 | 84.5 | 81.3 | 74.0 (87.3) | `C` | `—` |
| After `Urgent` *(auto-filed)* | 96.0 | 86.5 | 84.5 | 99.3 | 90.9 (90.9) | `A` | `+16.9` |
| After `Urgent` + `High` | 96.0 | 93.7 | 89.1 | 99.3 | 94.6 (94.6) | `A` | `+3.7` |
| After `Urgent` + `High` + `Medium` | 99.6 | 95.5 | 91.3 | 99.3 | 97.3 (97.3) | `A+` | `+2.7` |
| After `ALL` *(incl. `Low` & telemetry)* | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 (100.0) | `A+` | `+2.7` |

## 2. Measured Test Surface Inventory & Gate Health

| Measure | Value | Source |
| --- | --- | --- |
| Production files (`lib/`, non-generated `*.dart`) | `343` (`23,641` LOC, `23.641` KLOC) | Phase-1 `find … \| xargs wc -l` |
| Hand-written `lib/src/v8` files (excl. `*.zorphy.dart`, document parts) | `33` | Phase-2a inventory |
| Test files (`test/**`, non-generated) | `23` (`5,323` LOC) | Phase-1 inventory |
| `dart test -j 2 --timeout 300s` (fresh resolve) | **`+187 -2`** — base-red | Phase-2b gate |
| Failing tests | `test/v8/vendure_client_test.dart:628-643` (kernel `Error` normalization); `test/api_surface_test.dart:7` (`api.txt` golden) | Phase-2b gate; both owned by `#148` |
| Mirrored test pairing (`lib/src/<p>.dart` → `test/<p>_test.dart`) | `0 / 37` eligible — repo organizes tests by behaviour, no `check_test_pairing.sh`, no `test-pairing-baseline.txt` | Phase-2a probe |
| `zfa tdd verify --branch` | `PASS` (`no lib/ behaviour changes on this branch`) | Phase-2a probe |
| `mutation-scope.xml` files | `9` of `33` hand-written (`27%`); excludes `vendure_client.dart`, `vendure_module.dart`, `vendure_session_interceptor.dart`, `vendure_channel_interceptor.dart`, all three `*_mapping.dart` files, all `testing/*` | `mutation-scope.xml` |
| `mutation-swept.txt` / `mutation-sweep-backlog.txt` / `mutation-exclusions.txt` | none present | `find` |
| Nightly mutation gate | `failure` every night Dec 22–31 (survivor tracked by `#111`; untracked-red tracked by `#125`) | `gh run list` |
| Coverage floor (`coverage-floor.txt`) | `57.81` — measured **`58.22%`** (`1775/3049`) under the fresh resolve; margin `+0.41 pt` | Phase-2b gate |
| Commerce floor (`tool/check_coverage.dart 80`) | measured **`87.6%`** (`1325/1513`) | Phase-2b gate |
| `markTestSkipped(` / `skip:` in `test/**` | `0` / `0` | Phase-2a probe |
| `Directory.current` references in `test/**` | `2` (`commerce_test.dart:30-41`, read-only `_packageRoot()` walk) | Phase-2a probe |
| `Future.delayed(` in `test/**` | `0` (one `Future<void>.delayed(Duration.zero)` in `S16` is a yield, not a sleep) | Phase-2a probe |
| `DateTime.now()` in `test/**` | `0` | Phase-2a probe |
| `createTemp`/`createTempSync` in `test/**` | `0` | Phase-2a probe |
| Wall-clock sleeps in `test/**` | `1` — `vendure_module_test.dart:532` `Future<void>.delayed(const Duration(milliseconds: 500))` | Phase-1 read |
| Hardcoded version literals in `test/**` | `0` | Phase-2a probe |
| `// ignore:` / `// ignore_for_file:` in `test/**` | `0` | Phase-2a probe |
| `isOk`-only assertions in `test/**` | `10` (listed in `TDD10`) | Phase-2a probe |
| Last completed hosted CI run (`master`, `CI` workflow, non-cancelled) | `success` @ `7bc29e5` (`2026-12-30T14:20:23Z`); HEAD `22f6108`'s only run was `cancelled` | `gh run list` |

## 3. Worker-Ready Sniper-Shot Issues Summary

| ID | Priority | Pillar | Δ Pillar / Overall | Title |
| --- | --- | --- | ---: | --- |
| `TDD1` | Urgent | `isolation` | `+18.0 / +16.9` | Base-red suite under the fresh `zuraffa_core@dev.73` resolve — **fold-in to #148** (the test reconciliation is #148 step 4) |
| `TDD2` | High | `anti_mask` | `+3.6 / +0.0` | Seed the cart-mutation tests with the document-exact `cartOrderWire()` so the fake stops accepting full-`Order` payloads the cart documents never select |
| `TDD3` | High | `anti_mask` | `+3.6 / +0.0` | Add a document↔payload conformance assertion for every mutation seed (`__typename` + selected keys ⊆ payload keys) |
| `TDD4` | High | `mutation` | `+4.6 / +0.0` | Add the `refreshThroughSingleton` slot-registration test that kills the 10-night mutation survivor |
| `TDD5` | Medium | `anti_mask` | `+1.8 / +0.0` | Make `InMemoryVendureServer` fail closed for an unseeded root (`vendure.fake_unscripted`) and add `seedNull` |
| `TDD6` | Medium | `pairing` | `+1.8 / +0.0` | Cover `_firstEvent`'s four-cell matrix (emit/close × cancel/no-cancel) and `_decrementing`'s never-listened count |
| `TDD7` | Medium | `anti_mask` | `+1.8 / +0.0` | Assert the unwrapped value wherever a test only checks `isA<Ok<…>>()` (`commerce_test.dart:513-516`) |
| `TDD8` | Medium | `pairing` | `+1.8 / +0.0` | Widen `mutation-scope.xml` to the 24 unscoped hand-written files (`vendure_client`, `vendure_module`, interceptors, mappings, testing) — widening, not baseline |
| `TDD9` | Medium | `mutation` | `+2.2 / +0.0` | Add the boundary rows missing from the mapping tests: `null` vs absent, fractional int, unknown enum wire, bad DateTime |
| `TDD10` | Low | `anti_mask` | `+0.5 / +0.0` | Assert the failure `code` (not just `isA<NotFoundFailure>`) in the fake-port fallback test |
| `TDD11` | Low | `isolation` | `+0.7 / +0.0` | Replace `M10`'s 500 ms wall-clock sleep with a `Completer`-gated "two sockets accepted" signal |
| `TDD12` | Low | `anti_mask` | `+0.5 / +0.0` | Pin the duplicate `GuestCheckoutError` spread count in `setCustomerForOrderMutation` (and the cart variant's single spread) |

## 4. Detailed Zero-Improvisation Sniper-Shot Issues

### Urgent

### TDD1 — Base-red suite under the fresh `zuraffa_core@dev.73` resolve (fold-in to #148)
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: Urgent
- **TDD Pillar**: `isolation`
- **Marginal Score Impact**: pillar `+18.0`, overall `+16.9`
- **Labels**: `bug, high`
- **Status**: `fold-in: #148` (filed 2026-12-31T19:01Z, during this run's read phase; its body carries the exact mechanism and the exact test reconciliation)

#### Why this Matters (Risk)
A fresh clone resolving `zuraffa_core@8.0.0-dev.73` fails `dart test -j 2` with `+187 -2`. HEAD `22f6108`'s only CI run was `cancelled`, so no hosted run has certified HEAD against today's resolver. Every PR opened from this base inherits a red gate.

#### Exact Target Production / Defect Surface
- `test/v8/vendure_client_test.dart:628-643` — expects `throwsStateError`; the kernel's `ZfaPipeline.run` (`zuraffa_core-8.0.0-dev.73/lib/src/runtime/pipeline/zfa_middleware.dart:112-113`) now converts the handler `Error` to `Err(UnexpectedFailure)`.
- `test/api_surface_test.dart:7` — `api.txt` golden lists `ZfaWatch` under `zfa_store.dart`; dev.73 moved it to `zfa_watch.dart`.

#### Exact Test File Path(s) to Create or Modify
- `test/v8/vendure_client_test.dart` — exactly as #148 step 4 prescribes.

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
Per #148: rename to `network fallback: a non-HTTP Error from the transport is normalized to a typed failure at the pipeline boundary`; assert `result is Err`, `failure is UnexpectedFailure`, `failure.message contains 'transport bug'`.

#### RED-First Proof Requirement
Currently RED (`Expected: throws StateError / Actual: emitted Err(UnexpectedFailure)`). GREEN after #148.

#### Exact Verification Command
`dart test -j 2 --timeout 300s test/v8/vendure_client_test.dart && dart run zuraffa_ci:api_summary --check`

#### Non-Goals (Scope Lock)
Do not touch the decode-Error test (`:606-626`) or the dispose-Error test (`:645-670`); both still pass because those throws occur outside `ZfaPipeline.run`.

---

### High

### TDD2 — Seed the cart-mutation tests with the document-exact `cartOrderWire()`
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: High
- **TDD Pillar**: `anti_mask`
- **Marginal Score Impact**: pillar `+3.6`, overall `+0.0`
- **Labels**: `chore, high`
- **Status**: `pending`

#### Why this Matters (Risk)
The commerce catalog runs the **lean** `CartOrder` documents (`cart_documents.dart:73-113`) for every cart mutation (`vendure_commerce_operation.dart:221-284`), and `cartOrderFromWire` (`vendure_order_mapping.dart:36-80`) reads only the cart selection. But three tests seed those mutations with `VendureFixtures.orderWire()` — the **full** `Order` wire the document never selects. The fake never validates document↔payload agreement, so a decoder that silently started reading a full-`Order`-only field (e.g. `payments`) would still pass these tests and fail on every real server.

#### Exact Target Production / Defect Surface
- `test/v8/commerce/commerce_test.dart:408-420` ("addVariant applies a successful mutation") seeds `addItemToOrder` with `VendureFixtures.orderWire()` at `:410`.
- `test/v8/commerce/commerce_test.dart:445-467` ("an offline edit is queued and drained later") seeds `addItemToOrder` with `VendureFixtures.orderWire()` at `:460`.
- `test/v8/commerce/commerce_domains_test.dart:227-265` ("every order mutation decodes and caches the order") seeds all 10 cart mutations with the full wire at `:230,255`.
- Reference fixture that **is** document-exact: `test/v8/commerce/order_mutation_documents_test.dart:57-150` `cartOrderWire()`.

#### Exact Test File Path(s) to Create or Modify
- `test/v8/commerce/commerce_test.dart`
- `test/v8/commerce/commerce_domains_test.dart`
- `test/v8/commerce/order_mutation_documents_test.dart` — make `cartOrderWire()` a top-level public fixture (it already is top-level; add a doc comment marking it as the shared document-exact cart fixture).

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
1. In `commerce_test.dart:410`, replace `client.server.set('addItemToOrder', VendureFixtures.orderWire());` with `client.server.set('addItemToOrder', cartOrderWire());` (import `order_mutation_documents_test.dart` is not possible across test files — instead **move** `cartOrderWire()` into `lib/src/v8/testing/vendure_fixtures.dart` as `VendureFixtures.cartOrderWire()` and call `VendureFixtures.cartOrderWire()` from all three sites). Assert additionally: `expect(outcome, isA<VendureApplied<Order>>()); expect((outcome as VendureApplied<Order>).value.payments, isNull);` (the cart selection leaves `payments` null — proves the decoder read the lean shape).
2. In `commerce_test.dart:460`, same replacement; keep `expect(pushed, 1)` and `expect(await client.outbox.pendingCount, 0)`.
3. In `commerce_domains_test.dart:230`, replace `final wire = order.toWire();` with `final wire = VendureFixtures.cartOrderWire();` and `:259` `expect(decoded.id, order.id, …)` with `expect(decoded.id, 'order-1', reason: entry.key.name)` (the cart fixture's id). Add inside the loop: `expect(decoded.payments, isNull, reason: '${entry.key.name} decoded a full-Order-only field from a cart selection');`.
4. Negative control (new test in `commerce_test.dart` `group('order')`): `test('a cart mutation rejects a payload missing a selected cart field', …)` — seed `addItemToOrder` with `VendureFixtures.cartOrderWire()..remove('total')`; assert `VendureRejected<Order>` with `failure.code == 'vendure.boundary'` (mirrors `order_mutation_documents_test.dart:273-288`).

#### RED-First Proof Requirement
Test 4 is GREEN today (the boundary path exists). Tests 1-3 are GREEN today (the decoder reads the lean shape); their value is that a future decoder regression to a full-`Order` field turns them RED. Record `PASS on HEAD; kills the "decoder reads payments from a cart selection" mutant`.

#### Exact Verification Command
`dart test -j 2 test/v8/commerce/commerce_test.dart test/v8/commerce/commerce_domains_test.dart test/v8/commerce/order_mutation_documents_test.dart && dart analyze --fatal-infos`

#### Non-Goals (Scope Lock)
Do not change any document, decoder or `vendure_commerce_operation.dart` entry. Do not touch `mutation-scope.xml`. #118 (document↔schema↔decoder conformance gate) is the generic form; this issue is the seed-shape fix only.

---

### TDD3 — Add a document↔payload conformance assertion for every mutation seed
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: High
- **TDD Pillar**: `anti_mask`
- **Marginal Score Impact**: pillar `+3.6`, overall `+0.0`
- **Labels**: `chore, high`
- **Status**: `pending` (narrower than #118: a test helper, not a schema gate)

#### Why this Matters (Risk)
`InMemoryVendureServer.handle` (`in_memory_vendure_server.dart:37-52`) wraps whatever a test seeded under the root field and never compares the payload's keys to the document's selection. Ten `test/**` files import `package:vendure/src/` to reach the documents, yet none asserts that a seeded payload's `__typename` matches the document's `... on <Type>` spread. This is the mask that let `#94` (tax `rate` vs `value`) and `#96` (`{success}` vs bare `true`) survive a green suite.

#### Exact Target Production / Defect Surface
- `test/v8/commerce/order_mutation_documents_test.dart:15-29` — `cartOperations` maps every cart operation to its operation name; reuse it.
- Documents' success spread: `... on Order { ...CartOrder }` (`cart_documents.dart:119-121` etc.) → the seeded payload must carry `__typename: 'Order'` **and** every top-level key `CartOrder` selects.

#### Exact Test File Path(s) to Create or Modify
- `test/v8/commerce/order_mutation_documents_test.dart` — add the conformance test.
- `lib/src/v8/testing/vendure_fixtures.dart` — add `VendureFixtures.cartOrderWire()` (shared with `TDD2`; if `TDD2` lands first, reuse it).

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
Add in `group('cart mapping')`:
```dart
test('the cart fixture carries exactly the keys the CartOrder fragment selects', () {
  const selected = <String>{
    '__typename','id','code','state','active','type','createdAt','updatedAt',
    'currencyCode','couponCodes','totalQuantity','subTotal','subTotalWithTax',
    'shipping','shippingWithTax','total','totalWithTax',
    'discounts','taxSummary','lines','shippingLines',
  };
  final wire = VendureFixtures.cartOrderWire();
  expect(wire['__typename'], 'Order');
  expect(wire.keys.toSet(), selected, reason: 'cart fixture and CartOrder fragment disagree');
  for (final entry in cartOperations.entries) {
    expect(entry.key.document, contains('fragment CartOrder on Order'));
  }
});
test('every seeded cart mutation payload is a cart-shaped Order', () {
  for (final entry in cartOperations.entries) {
    final client = FakeVendureClient();
    client.server.set(entry.key.rootField, VendureFixtures.cartOrderWire());
    final decoded = valueOf(await entry.value(intentOf(entry.key), contextOf(client)));
    expect(decoded.payments, isNull, reason: entry.key.name);
  }
});
```
*(The second test is `async`; mark it `() async`. `valueOf`/`intentOf`/`contextOf` already exist in `commerce_domains_test.dart`; copy the two-line helpers into this file if absent.)*

#### RED-First Proof Requirement
Both GREEN on HEAD. They turn RED the moment a fixture or a document drifts (a key added to the fragment without the fixture, or a fixture field the fragment dropped). Record `PASS on HEAD; kills the fixture↔fragment drift mutant`.

#### Exact Verification Command
`dart test -j 2 test/v8/commerce/order_mutation_documents_test.dart`

#### Non-Goals (Scope Lock)
No production change. Not the SDL-backed conformance gate (#118 owns that).

---

### TDD4 — Add the `refreshThroughSingleton` slot-registration test (mutation survivor)
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: High
- **TDD Pillar**: `mutation`
- **Marginal Score Impact**: pillar `+4.6`, overall `+0.0`
- **Labels**: `chore, high`
- **Status**: `covered by #111` (same lines, same test; #111 is fully specified — do **not** file a duplicate)

#### Why this Matters (Risk)
Removing `_singletonKeys.add(key)` from `refreshThroughSingleton` (`vendure_store_repository.dart:144`) is undetected by `test/v8/commerce`, which is why the nightly Mutation gate has been red for ten consecutive nights. No test registers a singleton slot through a *refresh* and then observes a later `put` retargeting it.

#### Exact Target Production / Defect Surface
- `lib/src/v8/commerce/vendure_store_repository.dart:139-146` (`refreshThroughSingleton`), `:51-56` (`_put`), `:41` (`_cached`).
- Mask: `commerce_test.dart:717` uses a non-singleton refresh; `:761` and `:792` register via `readThroughSingleton` (cache-first), never via refresh.

#### Exact Test File Path(s) to Create or Modify
- `test/v8/commerce/commerce_test.dart` — `group('store repository')` (starts at `:736`).

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
Exactly as #111's Implementation plan prescribes: `test('refreshThroughSingleton registers the slot so a later put retargets it', …)` + the negative control `test('refreshThrough (non-singleton) registers no slot', …)`. Do not re-derive; execute #111.

#### RED-First Proof Requirement
GREEN on HEAD; RED when `_singletonKeys.add(key)` is deleted (the survivor). Run `dart test -j 2 test/v8/commerce` with that line commented to prove the kill before filing the PR.

#### Exact Verification Command
`dart test -j 2 test/v8/commerce/commerce_test.dart`

#### Non-Goals (Scope Lock)
Do not change production code under this issue. `ENG2` (`_put` retarget loop) is a different line and a different invariant.

---

### Medium

### TDD5 — Make `InMemoryVendureServer` fail closed for an unseeded root
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: Medium
- **TDD Pillar`: `anti_mask`
- **Marginal Score Impact**: pillar `+1.8`, overall `+0.0`
- **Labels**: `chore`
- **Status**: `covered by #120` (same lines `in_memory_vendure_server.dart:51`, same fix `vendure.fake_unscripted` + `seedNull`; do **not** file a duplicate)

#### Why this Matters (Risk)
`in_memory_vendure_server.dart:51` returns `{rootField: _data[rootField]}` for *any* root; an unseeded root yields `{rootField: null}`, which every `_decodeNullable` reads as `vendure.empty` (a legitimate "signed out"/"empty cart"). A test that forgets to seed a root passes with a false `null` success instead of failing with "unscripted". This is the fake-port fallback's strictness (`vendure.fake_unscripted`, `fake_graphql_port.dart:181-190`) undone by the server wrapper.

#### Exact Target Production / Defect Surface
`lib/src/v8/testing/in_memory_vendure_server.dart:47-52`.

#### Exact Test File Path(s) to Create or Modify
Per #120 (adds `seedNull` and a test that an unseeded root fails with `vendure.fake_unscripted` while a seeded `null` answers `vendure.empty`).

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
Per #120.

#### RED-First Proof Requirement
RED on HEAD (the unseeded root currently answers `{root: null}`); GREEN after #120.

#### Exact Verification Command
`dart test -j 2 test/v8/commerce/commerce_test.dart`

#### Non-Goals (Scope Lock)
Execute #120; do not file a second issue.

---

### TDD6 — Cover `_firstEvent`'s four-cell matrix and `_decrementing`'s never-listened count
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: Medium
- **TDD Pillar**: `pairing`
- **Marginal Score Impact**: pillar `+1.8`, overall `+0.0`
- **Labels**: `chore`
- **Status**: `pending`

#### Why this Matters (Risk)
`VendureCommerceGateway._firstEvent` (`vendure_commerce_gateway.dart:218-239`) is exercised only through `gateway_operation_name_test.dart`'s `Stream.empty()` port — one of its four behavioural cells. The silent-source hang (`ENG1`) has no test. `VendureClient._decrementing` (`vendure_client.dart:580-627`) is covered only for the listened-then-cancelled path; a subscription stream that is never listened to leaves `activeCount` incremented forever (`:202` increments at subscribe time, the decrement only fires on listen/cancel).

#### Exact Target Production / Defect Surface
- `lib/src/v8/commerce/vendure_commerce_gateway.dart:218-239`
- `lib/src/v8/vendure_client.dart:196-208` (increment), `:580-627` (`_decrementing`), `:650-656` (`activeSubscriptionCount`)

#### Exact Test File Path(s) to Create or Modify
- `test/v8/commerce/gateway_subscription_test.dart` — **new** (the `ENG1` acceptance tests; if `ENG1` lands first this issue is its test half — execute together).
- `test/v8/vendure_client_test.dart` — add the never-listened count test in `group('VendureClient')`.

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
1. `test('a subscription that closes empty is vendure.subscription_empty')` — port `subscribe` returns `Stream.empty()`; `dispatch` → `Err` with `failure.code == 'vendure.subscription_empty'`.
2. `test('the first event wins and the subscription is cancelled')` — a `StreamController` that adds two `Ok` envelopes; `dispatch` returns the first's data; after `dispatch`, `controller.hasListener` is `false`.
3. `test('a silent subscription source does not hang dispatch past the context deadline')` — a never-closed controller; `context.cancellation` aborted after 50 ms on a `ZfaVirtualClock`; `dispatch` completes (test timeout 5 s) with an `Err` whose `failure is CancelledFailure`. **Mark this test `skip: 'ENG1'` until ENG1 lands, with a `// WORKAROUND`-free TODO referencing ENG1** — no: do not skip; land it together with `ENG1`.
4. `test('a pre-cancelled context never subscribes')` — abort before `dispatch`; assert the port's `subscribeCount == 0`.
5. In `vendure_client_test.dart`: `test('factory mode: a subscription that is never listened to does not leak the active count', () async { final factory = _KeyedRecordingFactory(); final built = _build(MockClient((r) async => http.Response('{}', 200)), subscriptionPortFactory: factory); built.client.subscribe(_okOperation, context: _context); /* not listened */ await pumpEventQueue(); expect(built.client.activeSubscriptionCount, 0); await built.client.dispose(); })` — currently RED (count is 1). This is #135's territory ("count factory subscriptions on listen"); **if #135 lands first, keep only cells 1-4 here.**

#### RED-First Proof Requirement
Cells 1-2, 4: GREEN on HEAD (empty path exists; first-event path exists; pre-cancel is a no-op only after `ENG1` — so cell 4 is RED until `ENG1`). Cell 3: RED (hangs) until `ENG1`. Cell 5: RED until #135.

#### Exact Verification Command
`dart test -j 2 --timeout 30s test/v8/commerce/gateway_subscription_test.dart test/v8/vendure_client_test.dart`

#### Non-Goals (Scope Lock)
No production change under this issue alone; cells 3-4 ship with `ENG1`, cell 5 with #135.

---

### TDD7 — Assert the unwrapped value wherever a test only checks `isA<Ok<…>>()`
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: Medium
- **TDD Pillar**: `anti_mask`
- **Marginal Score Impact**: pillar `+1.8`, overall `+0.0`
- **Labels**: `chore`
- **Status**: `pending`

#### Why this Matters (Risk)
Ten assertions in `test/**` check only that a `Result` is an `Ok`. `commerce_test.dart:513-516` asserts `isA<Ok<Customer?, AppFailure>>()` and *then* calls `valueOf` on a **second** invocation (`:517`) — the first assertion would pass for any `Ok`, including one wrapping the wrong customer. A decoder returning `Ok(wrongValue)` survives.

#### Exact Target Production / Defect Surface
- `test/v8/commerce/commerce_test.dart:513-517` (primary), plus the other `isOk`-only sites listed by the Phase-2a probe (`grep -n "isA<Ok" test/**/*.dart`).

#### Exact Test File Path(s) to Create or Modify
`test/v8/commerce/commerce_test.dart`, `test/v8/commerce/commerce_domains_test.dart`, `test/v8/vendure_client_test.dart` (wherever the probe found them).

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
At `commerce_test.dart:513-517`, replace the two invocations with one:
```dart
final result = await client.commerce.customer.activeCustomer();
expect(result, isA<Ok<Customer?, AppFailure>>());
expect(valueOf(result), isNull);   // same invocation, unwrapped
```
Apply the same single-invocation shape at every `isA<Ok<…>>()` site the probe lists, asserting the unwrapped value's identity field (`id`, `code`, `length`) rather than only its type.

#### RED-First Proof Requirement
GREEN on HEAD; each turned assertion now fails if the `Ok` wraps the wrong value. Record `PASS on HEAD; kills the "Ok(wrongValue)" mutant`.

#### Exact Verification Command
`dart test -j 2 test/v8`

#### Non-Goals (Scope Lock)
Test-only. Do not weaken any existing assertion.

---

### TDD8 — Widen `mutation-scope.xml` to the 24 unscoped hand-written files
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: Medium
- **TDD Pillar`: `pairing`
- **Marginal Score Impact**: pillar `+1.8`, overall `+0.0`
- **Labels**: `chore`
- **Status**: `pending`

#### Why this Matters (Risk)
`mutation-scope.xml` lists 9 files; 24 hand-written `lib/src/v8` files — including `vendure_client.dart` (the HTTP/cancellation/subscription engine), `vendure_module.dart`, both interceptors, all three `*_mapping.dart` files and the whole `testing/` harness — carry **0%** mutation pressure. A surviving mutant in `_raceWithCancellation` or `cartOrderFromWire` would never be reported. The file's own header says "a file enters `<files>` only when its sweep is clean at 100%", so this is a **widening** program, not a baseline edit.

#### Exact Target Production / Defect Surface
`mutation-scope.xml:10-19` (`<files>`).

#### Exact Test File Path(s) to Create or Modify
- `mutation-scope.xml` — one file per PR, each after `dart run zuraffa_mutation_test` on that file is clean.
- No test file change; each PR adds the file once its sweep is green.

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
For each of the 24 files, in this order (risk × LOC): `vendure_client.dart`, `vendure_session_interceptor.dart`, `vendure_channel_interceptor.dart`, `vendure_module.dart`, `vendure_order_mapping.dart`, `vendure_catalog_mapping.dart`, `vendure_search_mapping.dart`, `vendure_auth.dart`, `vendure_customer.dart`, `vendure_system.dart`, `vendure_admin_registry.dart`, `vendure_custom_operations.dart`, `vendure_commerce_usecase.dart`, `vendure_commerce.dart`, `vendure_auth_session.dart`, `vendure_config.dart`, `vendure_money.dart`, `vendure_exchange.dart`, `queued_order_mutation.dart`, `vendure_commerce_intent.dart`, `vendure_commerce_operation.dart`, `testing/fake_graphql_port.dart`, `testing/in_memory_vendure_server.dart`, `testing/vendure_fixtures.dart`, `data/providers/vendure_memory_credential_provider.dart`: run `dart run zuraffa_mutation_test --scope <file>` (or the gate's per-file form), kill every survivor with a test, then add `<file>lib/src/v8/…</file>` to `mutation-scope.xml`. The PR body records the survivor count before/after.

#### RED-First Proof Requirement
Per file: the mutation run is RED (survivors) until the tests land; the gate is GREEN after. Record the survivor list in the PR.

#### Exact Verification Command
`dart run zuraffa_mutation_gate:zmutation_gate --out mutation-out` (the nightly command) must exit `0` after each widening PR.

#### Non-Goals (Scope Lock)
Never lower the 100% bar; never add `mutation-exclusions.txt` entries to force green. Do not bundle with #125 (gate files an issue on red).

---

### TDD9 — Add the missing adversarial-matrix rows to the mapping tests
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: Medium
- **TDD Pillar**: `mutation`
- **Marginal Score Impact**: pillar `+2.2`, overall `+0.0`
- **Labels**: `chore`
- **Status**: `pending`

#### Why this Matters (Risk)
`_Wire` (`vendure_catalog_mapping.dart:130-227`, `vendure_order_mapping.dart:302-400`) has typed readers with explicit edge semantics — `integer` accepts a whole-valued `double`, `dateTime` accepts an ISO string, `currencyCode` loops the enum. The tests exercise only the happy shapes. Flipping `value == value.truncateToDouble()` to `!=`, or `DateTime.tryParse` to `DateTime.parse`, or deleting the enum loop's `return code` survives.

#### Exact Target Production / Defect Surface
- `lib/src/v8/commerce/vendure_order_mapping.dart:314-325` (`integer`, `number`), `:333-341` (`dateTime`), `:385-391` (`currencyCode`)
- `lib/src/v8/commerce/vendure_catalog_mapping.dart:153-158`, `:166-174`, `:206-212`, `:229-235`

#### Exact Test File Path(s) to Create or Modify
- `test/v8/commerce/order_mutation_documents_test.dart` — add `group('cart mapping boundary rows')`.
- `test/v8/commerce/catalog_summary_test.dart` — add `group('summary mapping boundary rows')`.

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
Order mapping (seed `addItemToOrder` with `VendureFixtures.cartOrderWire()` mutated per case; call `addVariant('v', 1, context: …)`):
1. `'totalQuantity: 2.0 (whole double) decodes as 2'` — `'totalQuantity': 2.0` → `Ok`, `order.totalQuantity == 2`.
2. `'totalQuantity: 2.5 (fractional) is vendure.boundary'` → `VendureRejected`, `failure.code == 'vendure.boundary'`.
3. `'totalQuantity: "2" (string) is vendure.boundary'` → `VendureRejected`, `'vendure.boundary'`.
4. `'createdAt: "yesterday" is vendure.boundary'` → `VendureRejected`, `'vendure.boundary'`.
5. `'currencyCode: "XXX" (unknown) is vendure.boundary'` → `VendureRejected`, `'vendure.boundary'`.
6. `'createdAt as a DateTime instance decodes'` — build the wire in Dart with `'createdAt': DateTime.utc(2026)` → `Ok`, `order.createdAt == DateTime.utc(2026)`.

Catalog mapping (seed `products` with one `ProductSummary` item per case):
7. `'languageCode: "xx" (unknown) is vendure.boundary'` → `Err`, `'vendure.boundary'`.
8. `'variantList.totalItems: 3.0 decodes as 3'` → `Ok`, `product.variantList.totalItems == 3`.
9. `'enabled: "true" (string) is vendure.boundary'` → `Err`, `'vendure.boundary'`.
10. `'parentId: null decodes as empty string'` (CollectionSummary) — `'parentId': null` → `Ok`, `collection.parentId == ''`.

#### RED-First Proof Requirement
All GREEN on HEAD (the readers already implement these semantics). Each kills a named mutant (`==`→`!=` in `integer`, `tryParse`→`parse`, loop `return` deleted, `is bool`→`is String`). Record `PASS on HEAD`.

#### Exact Verification Command
`dart test -j 2 test/v8/commerce/order_mutation_documents_test.dart test/v8/commerce/catalog_summary_test.dart`

#### Non-Goals (Scope Lock)
Test-only. Do not touch the `_Wire` readers (#121 owns sharing them).

---

### Low

### TDD10 — Assert the failure `code` in the fake-port fallback test
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: Low
- **TDD Pillar`: `anti_mask`
- **Marginal Score Impact**: pillar `+0.5`, overall `+0.0`
- **Labels**: `chore`
- **Status**: `pending`

#### Why this Matters (Risk)
`commerce_domains_test.dart:444` asserts only `fallback.errorOrNull is NotFoundFailure`. The user-facing `code` (`vendure.fake_unscripted`, `fake_graphql_port.dart:187`) is what a test author reads to know they forgot a seed; changing the code string survives.

#### Exact Target Production / Defect Surface
`test/v8/commerce/commerce_domains_test.dart:438-444`.

#### Exact Test File Path(s) to Create or Modify
`test/v8/commerce/commerce_domains_test.dart`.

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
At `:444`, add: `expect(fallback.errorOrNull!.code, 'vendure.fake_unscripted'); expect(fallback.errorOrNull!.message, contains('probe'));`

#### RED-First Proof Requirement
GREEN on HEAD; kills the "code string changed" mutant.

#### Exact Verification Command
`dart test -j 2 test/v8/commerce/commerce_domains_test.dart`

#### Non-Goals (Scope Lock)
Single assertion addition.

---

### TDD11 — Replace `M10`'s 500 ms wall-clock sleep with a `Completer` gate
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: Low
- **TDD Pillar`: `isolation`
- **Marginal Score Impact**: pillar `+0.7`, overall `+0.0`
- **Labels**: `chore`
- **Status**: `pending`

#### Why this Matters (Risk)
`vendure_module_test.dart:532` waits `Future<void>.delayed(const Duration(milliseconds: 500))` for two WebSocket connections to be accepted before asserting `sockets.length == 2`. On a loaded shared host (the fleet's `-j 2` rule exists because of a load-260 incident) 500 ms can be too short — a flaky red with no code defect. `M7`/`M9` in the same file already use `Completer`s (`firstInit`, `twoInits`); `M10` is the outlier.

#### Exact Target Production / Defect Surface
`test/v8/vendure_module_test.dart:445-475` (server loop), `:531-533` (sleep + assert).

#### Exact Test File Path(s) to Create or Modify
`test/v8/vendure_module_test.dart`.

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
Add before `server.listen` (line 446): `final twoSockets = Completer<void>();`. Inside the listen callback, after `sockets.add(socket);` (line 449): `if (sockets.length == 2 && !twoSockets.isCompleted) twoSockets.complete();`. Replace lines 532-533 with: `await twoSockets.future.timeout(const Duration(seconds: 5)); expect(sockets.length, 2);`

#### RED-First Proof Requirement
GREEN on HEAD; the change is determinism, not a defect. Record `PASS on HEAD; removes the wall-clock dependency`.

#### Exact Verification Command
`dart test -j 2 test/v8/vendure_module_test.dart`

#### Non-Goals (Scope Lock)
Single test; do not touch `M7`/`M9` (already completer-gated).

---

### TDD12 — Pin the duplicate `GuestCheckoutError` spread count
- **Repository**: `arrrrny/zuraffa_vendure` @ `22f6108`
- **Priority**: Low
- **TDD Pillar`: `anti_mask`
- **Marginal Score Impact**: pillar `+0.5`, overall `+0.0`
- **Labels**: `chore`
- **Status**: `pending`

#### Why this Matters (Risk)
`order_operations.dart:226-230` and `:235-239` spread `... on GuestCheckoutError` twice inside one selection set on `SetCustomerForOrderResult`. The GraphQL spec merges identical inline fragments (§5.1), so it is valid — but it bloats every `SetCustomerForOrder` request and the `api.txt` golden, and `entity_operation_descriptor_test.dart:87-94` parses all 47 documents without noticing. No test counts spreads.

#### Exact Target Production / Defect Surface
`lib/src/v8/commerce/vendure_commerce_documents/order_operations.dart:226-239`; `generated lib/src/domain/entities/operations/set_customer_for_order_operation.dart` (regenerated from it).

#### Exact Test File Path(s) to Create or Modify
- `test/v8/commerce/order_mutation_documents_test.dart` — add in `group('cart documents')`:
  `test('no document spreads the same error type twice in one selection set', () { for (final entry in cartOperations.entries) { for (final type in <String>['InsufficientStockError','NegativeQuantityError','OrderLimitError','OrderModificationError','NoActiveOrderError','ErrorResult','CouponCodeExpiredError','CouponCodeInvalidError','CouponCodeLimitError','OrderModificationError','IneligibleShippingMethodError','OrderPaymentStateError','IneligiblePaymentMethodError','PaymentDeclinedError','PaymentFailedError','OrderStateTransitionError','AlreadyLoggedInError','EmailAddressConflictError','GuestCheckoutError']) { expect('... on $type {'.allMatches(entry.key.document).length, lessThanOrEqualTo(1), reason: '${entry.key.name} spreads $type twice'); } } expect('... on GuestCheckoutError {'.allMatches(setCustomerForOrderMutation).length, 1, reason: 'generated SetCustomerForOrder document carries a duplicate spread — regenerate after removing it from order_operations.dart'); });`

#### Exact Test Cases & Assertions (Execute Verbatim — Do Not Improvise)
As above. The last assertion is **RED on HEAD** (count is 2); the fix is a one-line deletion in `order_operations.dart:235-239` followed by `dart run tool/generate_shop_api.dart && dart run build_runner build --delete-conflicting-outputs && dart run zuraffa_ci:api_summary --write`.

#### RED-First Proof Requirement
RED on HEAD (count `2`). GREEN after the duplicate spread is removed and the slice regenerated.

#### Exact Verification Command
`dart test -j 2 test/v8/commerce/order_mutation_documents_test.dart && dart run zuraffa_ci:api_summary --check`

#### Non-Goals (Scope Lock)
Delete only the second spread. Do not touch the cart variant (`cart_documents.dart:285-289`, already single). #106 owns the generator-barrel migration; do not bundle.

## 5. Not Verified
- **Per-file mutation survivors for the 24 unscoped files** (`TDD8`) — `zuraffa_mutation_test` was not run per file in this audit (the nightly gate takes hours); the survivor count per file is unknown until each sweep runs.
- **Live `WsGraphqlTransport` close behaviour on a half-open socket** — not probed against a real socket; `TDD6` cell 3 is specified against the port contract.
- **Flakiness of `M10`'s 500 ms sleep under load** — reasoned from the fleet's load-260 incident, not reproduced here.
- **`bulk-create-issues --dedup` on the host** — the ready-to-file bundle was produced offline; run the `--dry-run` gate on the host before live creation.

## Appendix B — Machine-Readable Index (`oracle-tdd-index/v1`)

```json
{
  "schema": "oracle-tdd-index/v1",
  "date": "2026-12-31",
  "repo": "arrrrny/zuraffa_vendure",
  "version": "8.0.0-dev.72",
  "commit": "22f6108af15d8a3af6e49a4c78852b465dcc03cd",
  "scoring_schema": "oracle-tdd-score/v1",
  "effective_loc": 23641,
  "overall_score": 74.0,
  "raw_overall_score": 87.3,
  "grade": "C",
  "capped_by_urgent": true,
  "milestones": {
    "current": {"pairing": 96.0, "anti_mask": 86.5, "mutation": 84.5, "isolation": 81.3, "overall": 74.0, "raw": 87.3, "grade": "C"},
    "after_urgent": {"pairing": 96.0, "anti_mask": 86.5, "mutation": 84.5, "isolation": 99.3, "overall": 90.9, "raw": 90.9, "grade": "A"},
    "after_high": {"pairing": 96.0, "anti_mask": 93.7, "mutation": 89.1, "isolation": 99.3, "overall": 94.6, "raw": 94.6, "grade": "A"},
    "after_medium": {"pairing": 99.6, "anti_mask": 95.5, "mutation": 91.3, "isolation": 99.3, "overall": 97.3, "raw": 97.3, "grade": "A+"},
    "after_all": {"pairing": 100.0, "anti_mask": 100.0, "mutation": 100.0, "isolation": 100.0, "overall": 100.0, "raw": 100.0, "grade": "A+"}
  },
  "counts": {"Urgent": 1, "High": 3, "Medium": 5, "Low": 3},
  "issues": [
    {"id": "TDD1", "priority": "Urgent", "pillar": "isolation", "title": "Base-red suite under the fresh zuraffa_core@dev.73 resolve", "test_files": ["test/v8/vendure_client_test.dart"], "verify_cmd": "dart test -j 2 --timeout 300s test/v8/vendure_client_test.dart && dart run zuraffa_ci:api_summary --check", "labels": ["bug", "high"], "marginal_impact": {"pillar": 18.0, "overall": 16.9}, "status": "fold-in", "covers": 148},
    {"id": "TDD2", "priority": "High", "pillar": "anti_mask", "title": "Seed the cart-mutation tests with the document-exact cartOrderWire()", "test_files": ["test/v8/commerce/commerce_test.dart", "test/v8/commerce/commerce_domains_test.dart", "lib/src/v8/testing/vendure_fixtures.dart"], "verify_cmd": "dart test -j 2 test/v8/commerce/commerce_test.dart test/v8/commerce/commerce_domains_test.dart", "labels": ["chore", "high"], "marginal_impact": {"pillar": 3.6, "overall": 0.0}, "status": "pending"},
    {"id": "TDD3", "priority": "High", "pillar": "anti_mask", "title": "Add a document<->payload conformance assertion for every mutation seed", "test_files": ["test/v8/commerce/order_mutation_documents_test.dart", "lib/src/v8/testing/vendure_fixtures.dart"], "verify_cmd": "dart test -j 2 test/v8/commerce/order_mutation_documents_test.dart", "labels": ["chore", "high"], "marginal_impact": {"pillar": 3.6, "overall": 0.0}, "status": "pending"},
    {"id": "TDD4", "priority": "High", "pillar": "mutation", "title": "Add the refreshThroughSingleton slot-registration test (mutation survivor)", "test_files": ["test/v8/commerce/commerce_test.dart"], "verify_cmd": "dart test -j 2 test/v8/commerce/commerce_test.dart", "labels": ["chore", "high"], "marginal_impact": {"pillar": 4.6, "overall": 0.0}, "status": "covered-by", "covers": 111},
    {"id": "TDD5", "priority": "Medium", "pillar": "anti_mask", "title": "Make InMemoryVendureServer fail closed for an unseeded root", "test_files": ["lib/src/v8/testing/in_memory_vendure_server.dart", "test/v8/commerce/commerce_test.dart"], "verify_cmd": "dart test -j 2 test/v8/commerce/commerce_test.dart", "labels": ["chore"], "marginal_impact": {"pillar": 1.8, "overall": 0.0}, "status": "covered-by", "covers": 120},
    {"id": "TDD6", "priority": "Medium", "pillar": "pairing", "title": "Cover _firstEvent's four-cell matrix and _decrementing's never-listened count", "test_files": ["test/v8/commerce/gateway_subscription_test.dart", "test/v8/vendure_client_test.dart"], "verify_cmd": "dart test -j 2 --timeout 30s test/v8/commerce/gateway_subscription_test.dart test/v8/vendure_client_test.dart", "labels": ["chore"], "marginal_impact": {"pillar": 1.8, "overall": 0.0}, "status": "pending"},
    {"id": "TDD7", "priority": "Medium", "pillar": "anti_mask", "title": "Assert the unwrapped value wherever a test only checks isA<Ok<...>>()", "test_files": ["test/v8/commerce/commerce_test.dart", "test/v8/commerce/commerce_domains_test.dart", "test/v8/vendure_client_test.dart"], "verify_cmd": "dart test -j 2 test/v8", "labels": ["chore"], "marginal_impact": {"pillar": 1.8, "overall": 0.0}, "status": "pending"},
    {"id": "TDD8", "priority": "Medium", "pillar": "pairing", "title": "Widen mutation-scope.xml to the 24 unscoped hand-written files", "test_files": ["mutation-scope.xml"], "verify_cmd": "dart run zuraffa_mutation_gate:zmutation_gate --out mutation-out", "labels": ["chore"], "marginal_impact": {"pillar": 1.8, "overall": 0.0}, "status": "pending"},
    {"id": "TDD9", "priority": "Medium", "pillar": "mutation", "title": "Add the missing adversarial-matrix rows to the mapping tests", "test_files": ["test/v8/commerce/order_mutation_documents_test.dart", "test/v8/commerce/catalog_summary_test.dart"], "verify_cmd": "dart test -j 2 test/v8/commerce/order_mutation_documents_test.dart test/v8/commerce/catalog_summary_test.dart", "labels": ["chore"], "marginal_impact": {"pillar": 2.2, "overall": 0.0}, "status": "pending"},
    {"id": "TDD10", "priority": "Low", "pillar": "anti_mask", "title": "Assert the failure code in the fake-port fallback test", "test_files": ["test/v8/commerce/commerce_domains_test.dart"], "verify_cmd": "dart test -j 2 test/v8/commerce/commerce_domains_test.dart", "labels": ["chore"], "marginal_impact": {"pillar": 0.5, "overall": 0.0}, "status": "pending"},
    {"id": "TDD11", "priority": "Low", "pillar": "isolation", "title": "Replace M10's 500 ms wall-clock sleep with a Completer gate", "test_files": ["test/v8/vendure_module_test.dart"], "verify_cmd": "dart test -j 2 test/v8/vendure_module_test.dart", "labels": ["chore"], "marginal_impact": {"pillar": 0.7, "overall": 0.0}, "status": "pending"},
    {"id": "TDD12", "priority": "Low", "pillar": "anti_mask", "title": "Pin the duplicate GuestCheckoutError spread count", "test_files": ["test/v8/commerce/order_mutation_documents_test.dart", "lib/src/v8/commerce/vendure_commerce_documents/order_operations.dart"], "verify_cmd": "dart test -j 2 test/v8/commerce/order_mutation_documents_test.dart && dart run zuraffa_ci:api_summary --check", "labels": ["chore"], "marginal_impact": {"pillar": 0.5, "overall": 0.0}, "status": "pending"}
  ]
}
```
