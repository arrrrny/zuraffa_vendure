# Code Quality Audit Report — zuraffa_vendure (whole repository) @ 22f6108

- **Repo / HEAD**: `arrrrny/zuraffa_vendure` @ `22f6108af15d8a3af6e49a4c78852b465dcc03cd` (base: `master`)
- **Date**: `2026-12-31`
- **Flavor / Layout**: `Pure Dart` · `Single package` (+ a `publish_to: none` `example/` app)
- **Mode**: `oracle-whole (reused Step 0/1 from ORACLE_AUDIT_REPORT_2026-12-31.md)`
- **Inventory**: primary read `343` / `343` non-generated `*.dart` files (`effective_loc` 23,641 lines, `eKLOC` 23.641, `S = 2.107`); tests read `23` / `23` (5,323 LOC). Generated `*.zorphy.dart` (≈ 390 files) excluded per `oracle-code-quality` §1.
- **Inventory command proof**: `find lib bin -type f -name '*.dart' ! -name '*.g.dart' ! -name '*.zorphy.dart' … | sort > primary_dart.txt` → `wc -l` = **343**; `xargs wc -l | tail -1` = **23641 total**.
- **Dependency pins** (fresh resolve after deleting the gitignored lock): `dart@3.14.0`, `zuraffa_core@8.0.0-dev.73`, `zuraffa_graphql@8.0.0-dev.72`, `zuraffa_codegen@8.0.0-dev.72`, `zorphy@3.11.8`, `zorphy_annotation@3.11.8`, `http@1.7.0`, `meta@1.19.0`, `lints@6.1.0`, `zuraffa_ci@1.5.14`, `zuraffa_mutation_gate@0.20.2`.
- **Excluded open issues**: `#74, #100, #106–#148` (snapshot `2026-12-31T18:43:07Z`; `#148` filed 19:01Z during the read phase and folded in before filing).
- **Last completed CI run**: `success` @ `7bc29e5c630b2ddbdf040d4cb31ac6ca292818d7` (`2026-12-30T14:20:23Z`, workflow `CI`); HEAD `22f6108` has only a `cancelled` run; nightly `Mutation gate` is `failure` since Dec 22 (#125).
- **Scoring schema**: `oracle-cq-score/v1` (blind-scored; `Advisory`/`Disproved`/`Unverifiable` = `0.0` pts)
- **Issue-filing policy**: Only **`real-defect`** findings are eligible. **`Urgent`** is created automatically; **`High`**, **`Medium`**, and **`Low`** remain `pending` until explicitly requested. `Advisory`, `Disproved`, and `Unverifiable` are **never** filed.

> **Direct-run commands (`oracle-create-issue`)**
> This report is self-contained and ready to execute directly (each `CQ<N>` carries pinned anchors, scope boundary, exact implementation plan, test plan, and acceptance criteria). Only unfiled `pending` `real-defect` entries are processed; HEAD drift and live `gh issue list` dedup run automatically before creation:
> - File **ALL** remaining real defects (`Urgent` + `High` + `Medium` + `Low`): `oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md ALL`
> - File by tier: `oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md urgent` | `high` | `medium` | `low`
> - File multiple tiers: `oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md urgent,high`

## 1. Executive scorecard & projected trajectory

### Pillar scores (`oracle-cq-score/v1` — `eKLOC = 23.641`, `S = 2.107`)

| Pillar (weight) | Score | Grade | Defect pen. | Gate pen. | U | H | M | L | Summary (1 line, anchored) |
| --- | ---: | :---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| SOLID — L1–L5 (25%) | `99.3` | `A+` | `-0.7` | `-0.0` | 0 | 0 | 1 | 0 | One DIP/lifecycle gap: `stop()` never disposes the module-owned `authSession` (`CQ4`) |
| DRY — L6–L8 (20%) | `97.2` | `A+` | `-2.8` | `-0.0` | 0 | 1 | 2 | 0 | Two `_Wire` helpers already diverge (`CQ2`); duplicate `GuestCheckoutError` spread (`CQ8`); stale `AGENTS.md` title (`CQ9`) |
| TDD — L9–L13 (30%) | `68.4` | `D` | `-8.6` | `-23.0` | 1 | 2 | 1 | 0 | Base-red test gate on fresh resolve (`CQ1`), uncertified HEAD, lean-cart docs seeded with full-Order wire (`CQ5`), fake port never validates documents (`CQ6`) |
| Architecture & Safety — L14–L18 (25%) | `88.8` | `B+` | `-5.2` | `-6.0` | 0 | 1 | 1 | 2 | `api.txt` golden drift (`CQ1`), 702-LOC client over ceiling (`CQ3`), subscription hang (`CQ7`), slot collapse (`CQ10`), stale workarounds (`CQ11`, `CQ12`) |
| **Overall** *(raw: `87.0`)* | **`74.0`** | **`C`** | — | — | **1** | **4** | **6** | **2** | *capped at `74.0` by 1 Urgent (base-red `dart test` on fresh resolve)* |

### Projected score after applying fixes (deterministic, assuming no new defects)

| Milestone | SOLID | DRY | TDD | Arch | Overall (raw) | Grade | Δ vs current |
| --- | ---: | ---: | ---: | ---: | ---: | :---: | ---: |
| **Current** | 99.3 | 97.2 | 68.4 | 88.8 | 74.0 (87.0) | `C` | `—` |
| After `Urgent` *(auto-filed)* | 99.3 | 97.2 | 86.4 | 94.8 | 92.4 (92.4) | `A` | `+18.4` |
| After `Urgent` + `High` | 99.3 | 99.3 | 92.4 | 98.0 | 96.8 (96.8) | `A+` | `+22.8` |
| After `Urgent` + `High` + `Medium` | 99.3 | 100.0 | 99.4 | 98.7 | 99.4 (99.4) | `A+` | `+25.4` |
| After `ALL` *(incl. `Low` & telemetry)* | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 (100.0) | `A+` | `+26.0` |

### 1b. Independent delta vs baseline
_First report — no baseline._

### Strengths (proven by code/tests)
- Strict modes 3/3 (`analysis_options.yaml:11-14`), `dart analyze --fatal-infos` clean, `dart format` 0 changed (647 files).
- Zero `dependency_overrides:`, zero `// ignore:` in production, 1 `late`, 1 `dynamic`, zero import cycles (DFS over 38 hand-written `lib/src/v8` files).
- `ZorphyIntent(replaySafe: false, discriminator: 'intentKind')` + per-request `isReplaySafe` (`vendure_commerce_intent.dart:20,154`) — WAL replay is fail-closed by type.
- Partial-drain retirement before `recordAttempt` (`vendure_order_outbox.dart:154-172`) with a test that proves `pendingCount == 1` after a mid-drain failure (`commerce_test.dart:821-857`).
- Every decoded field names its JSON pointer on failure (`_Wire._violation`, `commerceObject`) — no raw cast errors cross the boundary.
- Workaround hygiene: all 5 `.workarounds/` records have inline markers at every code site (12/12) and no untracked `WORKAROUND(` markers.

### Systemic weaknesses
- **Tests seed the fake server with shapes the catalog's documents never request** — the `InMemoryVendureServer` serves any map under any root field, so document↔payload drift is invisible (`CQ5`, `CQ6`; the #94 `rate`→`value` bug lived here).
- **The repo does not enforce mirrored test pairing** — no `check_test_pairing.sh`, no `test-pairing-baseline.txt`; 37 hand-written files share 9 behavior-named suites (TDD report `TDD6`).
- **Lifecycle resources are released on the happy path only** — `authSession._changes` and the single-port state both outlive `stop()`/`dispose()` (`CQ4`; #135 for the latter).
- **Two `_Wire` copies have already diverged** — the order copy grew `number`/`strings`/`currencyCode`, the catalog copy grew `read`/`languageCode`/`optionalString` (`CQ2`).

### Top 3 highest-leverage architectural moves
1. Land #148 (bump the `zuraffa_core` floor, regenerate `api.txt`, reconcile the pipeline-Error test) — resolves `CQ1`, est. `+18.4` overall and lifts the urgent cap.
2. Make `FakeGraphqlPort`/`InMemoryVendureServer` validate every seeded root field against the operation's document selection (the #118 conformance gate, narrowed to the fake) — resolves `CQ5` + `CQ6` and retroactively catches the `#94`-class bug.
3. Extract one `vendure_commerce_wire.dart` (`_Wire` → `WireReader`) used by both mapping files — resolves `CQ2` with a 2-copy Rule-of-Three proof already in hand.

## 2. Verified real defects (issue-eligible)

*(Ordered: `Urgent` → `High` → `Medium` → `Low`. Write `_None._` for empty tiers.)*

### Urgent (auto-filed)

#### CQ1. A fresh `dart pub get` is base-red: the dev.73 kernel normalizes handler `Error`s and moves `ZfaWatch`, failing one test and the `api.txt` golden — Urgent
- **Classification**: `real-defect`
- **Severity**: `urgent`
- **Auto-file**: `yes (default)` → **fold-in to #148**
- **Pillar / Lens**: `tdd` · `L13` (`TDD:Determinism, isolation & coverage honesty`) + `architecture` · `L18` (api.txt drift)
- **Score impact (solo fix)**: `pillar +18.0` · `overall +18.4` *(raw `+18.4`)* · `score_in_telemetry: true`
- **Labels**: `["bug", "high"]`
- **Location**: `test/v8/vendure_client_test.dart:628-643`; `api.txt:45845-45849`; `pubspec.yaml:20` @ `22f6108`
- **Defective code**:
  ```dart
  await expectLater(
    built.client.query<bool>('query { ok }', context: _context, parse: (data) => data['ok'] as bool),
    throwsStateError,   // dev.73's ZfaPipeline.run catches on Object → Err(UnexpectedFailure)
  );
  ```
- **Architectural diagnosis & proof**: `zuraffa_core-8.0.0-dev.73/lib/src/runtime/pipeline/zfa_middleware.dart:112-113` added `} on Object catch (error, stackTrace) { return Err<O, AppFailure>(AppFailure.from(error, stackTrace)); }` to `ZfaPipeline.run` (verified by diff against the `dev.70` checkout: those two lines are the method's only change). `VendureClient.execute` runs `_send` through that pipeline (`vendure_client.dart:136`), so a transport `StateError` is normalized before `_send`'s own `on Exception` clause is reached. Observed: `dart test -j 2` → `+187 -2`; the emitted value was `Err(UnexpectedFailure(message: Bad state: transport bug))`. Independently, `dev.73` ships `lib/src/durable/store/zfa_watch.dart` (new file) so the `ZfaWatch (referenced)` line moves blocks and `api_summary --check` exits 1. The root lock is gitignored (`.gitignore:7`), so every fresh clone and CI hits this. HEAD's only CI run is `cancelled`; the last certified commit predates `dev.73`.
- **Sibling check**: the decode-Error test (`:606-626`) and dispose-Error test (`:645-670`) still pass — both throw outside `ZfaPipeline.run`. The two base-red failures share one cause (#148 owns both).
- **Scope boundary**:
  - **In scope (ONLY touch)**: `pubspec.yaml`, `api.txt` (via `api_summary --write` only), `test/v8/vendure_client_test.dart`, `CHANGELOG.md`.
  - **Out of scope (DO NOT touch)**: any `lib/` production code, the `:606-626`/`:645-670` tests, generated files, CI pins, coverage floors, mutation scope, the exact-pin policy (#122/#106).
- **Implementation plan (execute exactly)**: see **#148** steps 1–6 (bump the `zuraffa_core` floor to `^8.0.0-dev.73`, regenerate the golden, rewrite the one test to assert `UnexpectedFailure` with `message contains 'transport bug'`, one CHANGELOG line, verify with the four CI commands).
- **Test / Mask plan**: the failing test *is* the mask-repair target (it pins a stale kernel contract). Mirrored path `test/v8/vendure_client_test.dart`.
- **Acceptance criteria**:
  - [ ] `dart run zuraffa_ci:api_summary --check` exits `0` on a fresh clone
  - [ ] `test/v8/vendure_client_test.dart` passes all tests incl. the renamed normalization test
  - [ ] `dart test -j 2 --timeout 300s` exits `0`; `dart analyze --fatal-infos` and the format check exit `0`
  - [ ] Diff is limited to `pubspec.yaml`, `api.txt`, `test/v8/vendure_client_test.dart`, `CHANGELOG.md`
- **Depends on**: `none`
- **Unlocks**: `CQ5`, `CQ6`, every pending finding that needs a green gate to land
- **Filed as**: `Fold-in: #148` *(the concurrent issue carries the identical mechanism and attribution proof; this run adds no new line to it)*

### High (on-demand — `oracle-create-issue <report> high` or `ALL`)

#### CQ2. Consolidate the two diverging `_Wire` JSON readers into one shared boundary helper — High
- **Classification**: `real-defect`
- **Severity**: `high`
- **Auto-file**: `no (on-demand: high)`
- **Pillar / Lens**: `dry` · `L7` (`DRY:Diverging helper copies`)
- **Score impact (solo fix)**: `pillar +6.0` · `overall +0.0` *(raw `+0.0`, absorbed by the urgent cap)* · `score_in_telemetry: false`
- **Labels**: `["chore", "high"]`
- **Location**: `lib/src/v8/commerce/vendure_catalog_mapping.dart:130-227` (`_Wire`); `lib/src/v8/commerce/vendure_order_mapping.dart:302-400` (`_Wire`) @ `22f6108`
- **Defective code**:
  ```dart
  // catalog_mapping.dart:136 — exists only in the catalog copy
  T read<T>(T Function(_Wire wire) decode) => decode(this);
  // order_mapping.dart:321 — exists only in the order copy
  double number(String key) { final value = map[key]; if (value is num) return value.toDouble(); throw _violation(key, 'num', value); }
  ```
- **Architectural diagnosis & proof**: Two private classes with the same name, same constructor, same `_violation` message format (`'Boundary decode failed at $path/$key: expected $expected, got ${actual.runtimeType}'`) and 6 shared readers (`string`, `integer`, `boolean`, `dateTime`, `object`, `optionalObject`, `objects`). They have **already diverged**: the order copy adds `number`, `strings`, `currencyCode`; the catalog copy adds `read`, `languageCode`, `optionalLanguageCode`, `optionalString`. The catalog copy also carries a second `_languageCode` violation path (`:222-234`). This is a proven-divergence DRY defect (`oracle-code-quality` §6 Q3a): one parsing invariant (the JSON-pointer boundary failure) is encoded twice and each copy fixes its own edge cases alone. `#121` names "share `_decodeNullable/_Wire`" inside a 6-item chore; this finding pins the exact lines and the extraction shape.
- **Sibling check**: `vendure_search_mapping.dart:250-279` has a *third*, smaller ad-hoc reader (`_price`, `_asDouble`) with a different violation message (`'Expected a number at $field'`) — three spellings of one invariant.
- **Scope boundary**:
  - **In scope (ONLY touch)**: new `lib/src/v8/commerce/vendure_commerce_wire.dart`; `vendure_catalog_mapping.dart`; `vendure_order_mapping.dart`; `vendure_search_mapping.dart`; `lib/src/v8/commerce/vendure_commerce.dart` (export); new `test/v8/commerce/commerce_wire_test.dart`.
  - **Out of scope (DO NOT touch)**: `vendure_commerce_decode.dart` (`commerceObject`/`commerceList` are public API), `api.txt` (the helper stays library-private via a `part`), documents, unrelated tests.
- **Implementation plan (execute exactly)**:
  1. Create `lib/src/v8/commerce/vendure_commerce_wire.dart` as `part of 'vendure_commerce_documents.dart'`-style **private** part: make `vendure_commerce.dart` declare `part 'vendure_commerce_wire.dart';`? No — the documents library is already a part-of root for strings only. Instead, declare the class `WireReader` **in** `vendure_commerce_decode.dart` (already exported, already the boundary-failure home) as a library-private `_WireReader` is impossible across files — so make it a **public** `final class VendureWireReader` with the union of readers (`string`, `optionalString`, `integer`, `number`, `boolean`, `dateTime`, `strings`, `currencyCode`, `languageCode`, `optionalLanguageCode`, `object`, `optionalObject`, `objects`) and one `_violation` that reuses `commerceObject`'s `code: 'vendure.boundary'`.
  2. In both mapping files replace every `_Wire(` with `VendureWireReader(` and delete both private classes; in `vendure_search_mapping.dart` replace `_price`/`_asDouble` with `VendureWireReader(raw, 'price').number('value')`-style reads (keep the `__typename` switch).
  3. Export it from `vendure_commerce.dart`; `api.txt` picks up one new public class (regenerate with `api_summary --write`, never by hand).
  4. In `test/v8/commerce/commerce_wire_test.dart` add: (a) `integer('k')` accepts `2.0` → `2`, rejects `2.5`; (b) `number('k')` rejects `'1'`; (c) `objects('k')` rejects a list containing a scalar naming the index; (d) `languageCode('k')` raises `vendure.boundary` for `'xx'`; (e) every failure message starts with `Boundary decode failed at <path>/<key>: expected`.
- **Test / Mask plan**: no test covers the divergence today (each copy is tested only through its mapper). Mirrored path `test/v8/commerce/commerce_wire_test.dart` (new).
- **Acceptance criteria**:
  - [ ] `grep -c "class _Wire" lib/src/v8/commerce/*_mapping.dart` prints `0`
  - [ ] All 5 `commerce_wire_test.dart` cases pass
  - [ ] `dart test -j 2 test/v8/commerce` exits `0`; `dart analyze --fatal-infos` exits `0`; `dart run zuraffa_ci:api_summary --check` exits `0` after regenerating
  - [ ] Diff is limited to the **In scope** files
- **Depends on**: `CQ1` (#148) — needs a green gate to land cleanly
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md high or ALL)`

#### CQ3. Split `vendure_client.dart` (702 LOC) under the 600-LOC ceiling — High
- **Classification**: `real-defect`
- **Severity**: `high`
- **Auto-file**: `no (on-demand: high)`
- **Pillar / Lens**: `architecture` · `L15` (`ARCH:Complexity & readability` — file-ceiling breach)
- **Score impact (solo fix)**: `pillar +1.8` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore", "high"]`
- **Location**: `lib/src/v8/vendure_client.dart:1-702` @ `22f6108`
- **Defective code**: `wc -l lib/src/v8/vendure_client.dart` → `702` (fleet default ceiling 600; the repo's own epic #74 enforces ≤600 on the four files it names, which excludes this one).
- **Architectural diagnosis & proof**: The file mixes two axes of change: (1) the HTTP `execute`/`_send`/`_read`/`_statusFailure`/`_raceWithCancellation` transport path (`:115-138`, `:362-561`) and (2) the WebSocket subscription pool (`subscribe`, `_connectionKey`, `_decrementing`, `_pool`, `_PooledSubscription`, `PooledSubscriptionPort`, `:140-283`, `:563-702`). The subscription axis alone is ≈ 220 LOC and is where open #134/#135 land their fixes — exactly the churn that will push the file further over. A clean split is `vendure_client.dart` (transport + facade, ≈ 480 LOC) and a `part` `vendure_client_subscriptions.dart` (pool + wrapper, ≈ 220 LOC), following the repo's own `*_operation/` part-split precedent (#69–#72).
- **Sibling check**: `vendure_commerce_documents/` parts (506/473/400 LOC) are all under the ceiling; this is the only hand-written file over it (the generated `get_products_operation.dart` at 565 is under too).
- **Scope boundary**:
  - **In scope (ONLY touch)**: `lib/src/v8/vendure_client.dart`; new `lib/src/v8/vendure_client_subscriptions.dart` (`part of`); `test/v8/vendure_client_test.dart` (only if a private symbol is referenced — it should not need changes).
  - **Out of scope (DO NOT touch)**: `PooledSubscriptionPort`'s public shape, `api.txt` (no public symbol changes), `vendure_module.dart`, unrelated files, the #134/#135 behavior changes (land those first or after — never mixed in).
- **Implementation plan (execute exactly)**:
  1. Add `part 'vendure_client_subscriptions.dart';` to `vendure_client.dart` after the imports.
  2. Move `_singlePortKey`, `_singlePortContext`, `_pool`, `_subscriptionPortFactory`, `subscribe(...)`, `subscriptionConnectionParams()`, `_connectionKey`, `_decrementing`, `_PooledSubscription`, and `PooledSubscriptionPort` into the part file under `part of 'vendure_client.dart';`. Keep `dispose()` and `activeSubscriptionCount` on the main class (they read both axes).
  3. Verify `wc -l` of both files ≤ 600 and `dart analyze --fatal-infos` clean.
- **Test / Mask plan**: behavior-neutral refactor; the 30 client tests are the regression net. No new test required.
- **Acceptance criteria**:
  - [ ] `wc -l lib/src/v8/vendure_client.dart lib/src/v8/vendure_client_subscriptions.dart` both ≤ 600
  - [ ] `dart test -j 2 test/v8/vendure_client_test.dart` exits `0` with all 30 tests passing unchanged
  - [ ] `dart analyze --fatal-infos` and `dart format --set-exit-if-changed` exit `0`; `api_summary --check` unchanged
  - [ ] Diff is limited to the **In scope** files
- **Depends on**: `CQ1` (#148)
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md high or ALL)`

#### CQ5. The commerce tests seed lean-cart mutations with the full `Order` wire, so document↔payload drift is invisible — High
- **Classification**: `real-defect`
- **Severity**: `high`
- **Auto-file**: `no (on-demand: high)`
- **Pillar / Lens**: `tdd` · `L11` (`TDD:Masking & tautological tests`)
- **Score impact (solo fix)**: `pillar +2.1` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore", "high"]`
- **Location**: `test/v8/commerce/commerce_test.dart:410, 460`; `test/v8/commerce/commerce_domains_test.dart:45, 227-260` @ `22f6108`
- **Defective code**:
  ```dart
  client.server.set('addItemToOrder', VendureFixtures.orderWire());   // commerce_test.dart:410
  final wire = order.toWire();                                          // commerce_domains_test.dart:230
  for (final entry in operations.entries) { client.server.set(entry.key.rootField, wire); … }
  ```
- **Architectural diagnosis & proof**: The catalog runs `setCustomerForOrderCartMutation`/`*CartMutation`, whose `CartOrder` fragment (`cart_documents.dart:78-111`) selects ~25 fields and **never** selects `payments`, `refunds`, `fulfillments`, `history {`, `shippingAddress`, `promotions`, `facetValues`, `translations`, `assets {` (the list `order_mutation_documents_test.dart:33-47` pins as forbidden). `VendureFixtures.orderWire()` is the **full** `Order` wire — the shape the lean document cannot produce. The fake server serves any map under any root, so `cartOrderFromWire` is exercised against a payload the real server would never answer for that document. The only test that uses the document-exact shape is `order_mutation_documents_test.dart:57-150` (`cartOrderWire()`), and it covers `addVariant` only. Any future field the cart document *drops* (a `#94`-class drift) still passes these 10 mutations' tests because the full wire always has it.
- **Sibling check**: `commerce_test.dart:398` (`activeOrder`) and `:199` (`orderByCode`) seed the full wire **correctly** — those operations run the full `orderFragment`. Only the cart mutations are mis-seeded.
- **Scope boundary**:
  - **In scope (ONLY touch)**: `test/v8/commerce/commerce_test.dart`, `test/v8/commerce/commerce_domains_test.dart`; optionally promote `cartOrderWire()` from `order_mutation_documents_test.dart` into `lib/src/v8/testing/vendure_fixtures.dart` as `VendureFixtures.cartOrderWire()` (then also `vendure_fixtures.dart`).
  - **Out of scope (DO NOT touch)**: `lib/src/v8/commerce/*` production code, the documents, `api.txt` (unless the fixture is promoted, then regenerate).
- **Implementation plan (execute exactly)**:
  1. Promote `cartOrderWire()` (verbatim) into `VendureFixtures` as `static Map<String, Object?> cartOrderWire()` so one document-exact fixture serves every suite.
  2. In `commerce_test.dart:410` and `:460` replace `VendureFixtures.orderWire()` with `VendureFixtures.cartOrderWire()`.
  3. In `commerce_domains_test.dart:45` (`setCustomerForOrder`) and `:230` (`wire = order.toWire()` for the 10-mutation loop) use `VendureFixtures.cartOrderWire()`; keep `:199` (`orderByCode`) on `orderWire()`.
  4. Negative control: add `test('a full-Order wire is not accepted as a cart answer', …)` seeding `addItemToOrder` with `VendureFixtures.orderWire()..remove('lines')` → expect `VendureRejected` with `code == 'vendure.boundary'` (the cart decoder requires `lines`).
- **Test / Mask plan**: mask = *toy input* (a payload the document cannot yield). Mirrored paths `test/v8/commerce/commerce_test.dart`, `test/v8/commerce/commerce_domains_test.dart`.
- **Acceptance criteria**:
  - [ ] `grep -n "orderWire()" test/v8/commerce/commerce_test.dart test/v8/commerce/commerce_domains_test.dart` shows only the `activeOrder`/`orderByCode` sites
  - [ ] The new negative-control test passes
  - [ ] `dart test -j 2 test/v8/commerce` exits `0`
  - [ ] Diff is limited to the **In scope** files
- **Depends on**: `CQ1` (#148)
- **Unlocks**: `CQ6`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md high or ALL)`

#### CQ7. `_firstEvent` waits on a subscription with no deadline, so a silent source hangs `dispatch` forever — High
- **Classification**: `real-defect`
- **Severity**: `high`
- **Auto-file**: `no (on-demand: high)`
- **Pillar / Lens**: `architecture` · `L16` (`ARCH:State, immutability, async & lifecycle`)
- **Score impact (solo fix)**: `pillar +1.8` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["bug", "high"]`
- **Location**: `lib/src/v8/commerce/vendure_commerce_gateway.dart:218-239` (`_firstEvent`) @ `22f6108`
- **Defective code**:
  ```dart
  final events = await _port
      .subscribe(operation, variables: variables, context: context)
      .take(1)
      .toList();          // no timeout, no cancellation race
  ```
- **Architectural diagnosis & proof**: The HTTP path `_send` in `vendure_client.dart:363-409` races the request against `context.cancellation` and `config.timeout`; the subscription path has neither. **Probed**: a `GraphqlPort.subscribe` returning a never-emitting, never-closing stream makes `gateway.dispatch(...)` for a `VendureCommerceKind.subscription` intent never complete — my probe timed out at 4 s with no `Err`. (A source that *closes* empty correctly yields `vendure.subscription_empty`.) The gateway doc (`:24-26`) promises "cancellation, deadline and transport failures all cross the port as failures"; a deadline cannot cross here because none is applied. Reachable today via `VendureCustomOperations` with a subscription-kind intent, or any consumer intent with `kind: VendureCommerceKind.subscription`; the built-in catalog has no subscription operation, so blast radius is the escape hatch.
- **Sibling check**: `_send` (`:363`) and `_execute` (`:203-215`) both inherit the kernel's deadline through `context`/the port; `_firstEvent` is the only path that awaits an unbounded stream.
- **Scope boundary**:
  - **In scope (ONLY touch)**: `lib/src/v8/commerce/vendure_commerce_gateway.dart` (`_firstEvent` only); `test/v8/commerce/gateway_subscription_test.dart` (new).
  - **Out of scope (DO NOT touch)**: `VendureClient.subscribe`, the WS transport, `api.txt`, other gateway methods.
- **Implementation plan (execute exactly)**:
  1. Replace the body of `_firstEvent` with a single-subscription read that races the context's cancellation and applies a bounded first-event deadline:
     ```dart
     Future<Result<VendureCommercePayload, AppFailure>> _firstEvent(
       gql.GraphqlOperation<Map<String, Object?>, VendureCommercePayload> operation,
       Map<String, Object?> variables,
       ZfaContext context,
     ) async {
       final completer = Completer<Result<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>>();
       final subscription = _port
           .subscribe(operation, variables: variables, context: context)
           .listen(completer.complete, onError: completer.completeError, cancelOnError: true);
       try {
         final first = await completer.future.timeout(
           firstEventTimeout,
           onTimeout: () => Err<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>(
             AppFailure.timeout(message: 'The subscription emitted no event within ${firstEventTimeout.inSeconds}s'),
           ),
         );
         if (first is Err<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>) {
           return Err<VendureCommercePayload, AppFailure>(first.failure);
         }
         return (first as Ok<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>)
             .value.map((envelope) => envelope.data ?? const <String, Object?>{});
       } finally {
         await subscription.cancel();
       }
     }
     ```
     Add `final Duration firstEventTimeout;` to the private constructor and the factory (`this.firstEventTimeout = const Duration(seconds: 30)`), importing `dart:async`.
  2. Keep the existing `vendure.subscription_empty` code: when the source closes before any event, `completer.complete` is never called and `listen`'s `onDone` must complete with an `Err(AppFailure.unexpected(code: 'vendure.subscription_empty'))` — wire `onDone: () => completer.complete(Err(...subscription_empty...))` only `if (!completer.isCompleted)`.
  3. Tests in `test/v8/commerce/gateway_subscription_test.dart`: (a) never-emitting source → `Err(TimeoutFailure)` within the (short, injected) timeout; (b) empty-closing source → `code == 'vendure.subscription_empty'` (regression for the current behaviour); (c) an emitting source → `Ok` with the payload and the upstream subscription cancelled (assert a `onCancel` counter reached 1).
- **Test / Mask plan**: no test covers `_firstEvent` (the mutation gate's scope files exclude the gateway). Mirrored path `test/v8/commerce/gateway_subscription_test.dart` (new).
- **Acceptance criteria**:
  - [ ] `gateway_subscription_test.dart` cases (a)(b)(c) pass
  - [ ] `dart test -j 2 test/v8/commerce` exits `0`; `dart analyze --fatal-infos` exits `0`
  - [ ] `api.txt` unchanged (no public symbol change)
  - [ ] Diff is limited to the **In scope** files
- **Depends on**: `CQ1` (#148)
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md high or ALL)`

### Medium (on-demand — `oracle-create-issue <report> medium` or `ALL`)

#### CQ4. `VendureModule.stop()` never disposes the module-owned `VendureAuthSession`, leaving its broadcast controller open — Medium
- **Classification**: `real-defect`
- **Severity**: `medium`
- **Auto-file**: `no (on-demand: medium)`
- **Pillar / Lens**: `solid` · `L5` (`SOLID:DIP & lifecycle`)
- **Score impact (solo fix)**: `pillar +0.7` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore"]`
- **Location**: `lib/src/v8/vendure_module.dart:146-152` (`stop`); `lib/src/v8/commerce/vendure_auth_session.dart:18-19, 43-44` @ `22f6108`
- **Defective code**:
  ```dart
  Future<void> stop() async {
    final client = _client;
    _client = null;
    await client?.dispose();        // authSession.dispose() is never called
    await _releaseTransport();
  }
  ```
- **Architectural diagnosis & proof**: `VendureModule` owns `authSession` (`vendure_module.dart:48`, created when none is injected). `VendureAuthSession` allocates a `StreamController<String?>.broadcast()` at `:18` and exposes `dispose() => _changes.close()` at `:44`. The only caller of `dispose()` in the whole repo is the example (`example/bin/src/req_commerce.dart:1578`). After `stop()`, `module.authSession.changes` keeps accepting listeners that will never see `done`; a module that is stopped and restarted (M3 is idempotent; M6 rebuilds) leaks one controller per owned session when the caller discards the module. Severity medium: a broadcast controller with no listeners is small, and the module keeps the token by design (`:43`), so the observable cost is the never-closed stream, not memory growth on a hot path. Related but distinct from #135 (which resets *client* single-port state on `dispose()`); #133 (stop() must not throw) must land first or the dispose call must be guarded.
- **Sibling check**: `VendureClient.dispose()` closes every pooled port (`:632-648`); `VendureStoreRepository` holds no controllers; `watchAsStream`/`watch` close their controllers on cancel. The session is the only owned resource `stop()` forgets.
- **Scope boundary**:
  - **In scope (ONLY touch)**: `lib/src/v8/vendure_module.dart` (`stop` and the failed-`start` branch only); `test/v8/vendure_module_test.dart`.
  - **Out of scope (DO NOT touch)**: `vendure_auth_session.dart`, `vendure_client.dart`, the #133 try/catch shape (coordinate: dispose the session *inside* the non-throwing block #133 introduces), `api.txt`.
- **Implementation plan (execute exactly)**:
  1. In `stop()` (and in the failed-restore branch of `start()`), after `_client = null` and before/after `client?.dispose()`, add `if (_ownsAuthSession) await authSession.dispose();` — guard with a new `final bool _ownsAuthSession` set in the private constructor from `authSession == null` (only a module-created session is the module's to close; an injected one stays caller-owned, mirroring `_ownsHttpClient`).
  2. Test `M12: stop() closes a module-owned authSession` — build without `authSession:`, `start()`, attach `module.authSession.changes.listen((_) {})` and a `done` listener, `stop()`, assert `done` fired. Negative control `M13: an injected authSession stays open after stop()`.
- **Test / Mask plan**: no test observes `authSession.changes` after `stop()`. Mirrored path `test/v8/vendure_module_test.dart`.
- **Acceptance criteria**:
  - [ ] `M12` and `M13` pass
  - [ ] `dart test -j 2 test/v8/vendure_module_test.dart` exits `0`; `dart analyze --fatal-infos` exits `0`
  - [ ] Diff is limited to the **In scope** files
- **Depends on**: `arrrrny/zuraffa_vendure#133` (`[issueClosed]`)
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md medium or ALL)`

#### CQ6. `FakeGraphqlPort`/`InMemoryVendureServer` never validate a seeded payload against the document that requests it — Medium
- **Classification**: `real-defect`
- **Severity**: `medium`
- **Auto-file**: `no (on-demand: medium)`
- **Pillar / Lens**: `tdd` · `L11` (`TDD:Masking tests` — the fake is the mask)
- **Score impact (solo fix)**: `pillar +1.8` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore"]`
- **Location**: `lib/src/v8/testing/in_memory_vendure_server.dart:37-52` (`handle`); `lib/src/v8/testing/fake_graphql_port.dart:120-219` (`_run`) @ `22f6108`
- **Defective code**:
  ```dart
  return <String, Object?>{rootField: _data[rootField]};   // in_memory_vendure_server.dart:51
  ```
- **Architectural diagnosis & proof**: The fake answers any root field with any map, regardless of what the operation's document selects. This is the mechanism that let the tracked `#94` (`rate` vs `value`) and `#96` (bare `true` vs `{success}`) bugs pass the suite: the fake served the shape the *decoder* wanted, not the shape the *document* produces. `rootFieldOf(document)` (`fake_graphql_port.dart:228`) already parses the document's root field; the harness stops one step short of checking the seeded map's keys against the selection set. #118 proposes a full document↔schema↔decoder conformance gate over the committed SDL; this finding is the narrow, in-repo version: make the fake refuse a seed whose keys the document does not select (for the commerce layer's own documents, which are all in this repo).
- **Sibling check**: `FakeGraphqlPort.enqueue` (scripted path) and `handler` fallback share the gap; `VendureFixtures` hand-composes every mutation wire (the fixture doc at `:14-17` admits it).
- **Scope boundary**:
  - **In scope (ONLY touch)**: `lib/src/v8/testing/in_memory_vendure_server.dart`, `lib/src/v8/testing/fake_graphql_port.dart` (add a `validateAgainstDocument` flag defaulting to `true`), `test/v8/commerce/commerce_test.dart` (the fake-port group only), `test/v8/testing/` (new tests).
  - **Out of scope (DO NOT touch)**: production `lib/src/v8/commerce/*`, documents, `api.txt` (the new flag is public on the harness — regenerate), the SDL-based #118 gate.
- **Implementation plan (execute exactly)**:
  1. In `FakeGraphqlPort._run`, after `rootField` is resolved and before returning the decoded envelope, when `validateAgainstDocument` is true and the scripted/seeded payload is a `Map`, compute the document's top-level selection for `rootField` (reuse `GraphqlDocumentParser.parse(document)` from `zuraffa_codegen`, already a dev dependency used by 3 tests) and return `Err(AppFailure.unexpected(message: 'FakeGraphqlPort: seed for "$rootField" carries keys the document does not select: …', code: 'vendure.fake_document_drift'))` when the seed has a top-level key the selection lacks.
  2. Re-seed the suites `CQ5` names so they pass under validation (that is `CQ5`'s work — land `CQ5` first).
  3. Tests: (a) seeding `addItemToOrder` with a full-Order wire under the cart document → `vendure.fake_document_drift`; (b) seeding with `cartOrderWire()` → `Ok`.
- **Test / Mask plan**: the fake *is* the mask; repairing it turns `CQ5`'s seeds red until corrected. Mirrored path `test/v8/testing/fake_document_validation_test.dart` (new).
- **Acceptance criteria**:
  - [ ] (a) and (b) pass
  - [ ] `dart test -j 2` exits `0` with validation on by default
  - [ ] `dart analyze --fatal-infos` and `api_summary --check` (after regenerating) exit `0`
  - [ ] Diff is limited to the **In scope** files
- **Depends on**: `CQ5`
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md medium or ALL)`

#### CQ8. `setCustomerForOrderMutation` spreads `... on GuestCheckoutError` twice in one selection set — Medium
- **Classification**: `real-defect`
- **Severity**: `medium`
- **Auto-file**: `no (on-demand: medium)`
- **Pillar / Lens**: `dry` · `L6` (`DRY:Knowledge duplication` — same branch encoded twice in one document)
- **Score impact (solo fix)**: `pillar +0.7` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore"]`
- **Location**: `lib/src/v8/commerce/vendure_commerce_documents/order_operations.dart:226-230` and `:235-239` @ `22f6108`; mirrored into `lib/src/domain/entities/operations/set_customer_for_order_operation.dart:21` and `api.txt`.
- **Defective code**:
  ```graphql
  ... on GuestCheckoutError { errorCode errorDetail message }   # 226-230
  ... on NoActiveOrderError { errorCode message }                # 231-234
  ... on GuestCheckoutError { errorCode errorDetail message }   # 235-239  ← duplicate
  ```
- **Architectural diagnosis & proof**: Probed count: the generated operation spreads `GuestCheckoutError` **2×**; the cart variant (`cart_documents.dart:268-299`, the one the commerce catalog actually runs at `vendure_commerce_operation.dart:153`) spreads it **1×**. Under the GraphQL spec (§5.1 Field Selection Merging / `OverlappingFieldsCanBeMerged`) two identical inline fragments on the same type condition with identical sub-selections are **merged, not rejected**, so the document is valid-but-redundant: every `SetCustomerForOrder` request carries the branch twice, and the redundancy is baked into the generated descriptor and the `api.txt` golden. `git log -S` shows both spreads came in with the #69 part-file split (`76224b3`), i.e. it is a copy artefact, not a Chesterton fence. Severity medium (document hygiene with golden blast radius), not the "guaranteed server rejection" a first read suggests — corrected in the ledger.
- **Sibling check**: `setCustomerForOrderCartMutation` is clean; no other document in the 47 carries a duplicate inline fragment (`grep -c "... on GuestCheckoutError"` across `vendure_commerce_documents/` → 1 + 2).
- **Scope boundary**:
  - **In scope (ONLY touch)**: `lib/src/v8/commerce/vendure_commerce_documents/order_operations.dart`; `tool/generate_shop_api.dart` (no change — rerun); regenerated `lib/src/domain/entities/operations/set_customer_for_order_operation.dart` + its `.zorphy.dart`; `api.txt` (via `api_summary --write`).
  - **Out of scope (DO NOT touch)**: `cart_documents.dart`, the cart operation, other documents, hand-edits to any generated file.
- **Implementation plan (execute exactly)**:
  1. Delete lines `235-239` of `order_operations.dart` (the second `... on GuestCheckoutError { … }` block), keeping `NoActiveOrderError` as the last branch before `}`.
  2. Regenerate: `dart run tool/generate_shop_api.dart && dart run build_runner build --delete-conflicting-outputs && dart run zuraffa_ci:api_summary --write`.
  3. Add to `test/v8/commerce/order_mutation_documents_test.dart`: `test('no document spreads the same inline fragment twice', () { for (final doc in <String>[setCustomerForOrderMutation, setCustomerForOrderCartMutation]) { expect('... on GuestCheckoutError'.allMatches(doc).length, 1); } })`.
- **Test / Mask plan**: `entity_operation_descriptor_test.dart:87-94` parses the document and passes — the parser has no duplicate-spread rule, so nothing catches it. Mirrored path `test/v8/commerce/order_mutation_documents_test.dart`.
- **Acceptance criteria**:
  - [ ] The new no-duplicate-spread test passes; the generated operation and `api.txt` show one spread
  - [ ] `dart test -j 2` exits `0`; `dart analyze --fatal-infos` exits `0`; `api_summary --check` exits `0`
  - [ ] Diff is limited to the **In scope** files + the two regenerated artifacts
- **Depends on**: `CQ1` (#148) — the golden must be green to regenerate cleanly
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md medium or ALL)`

#### CQ9. `AGENTS.md` is titled for a different repository (`zuraffa_intents`) and the constitution is an unfilled template — Medium
- **Classification**: `real-defect`
- **Severity**: `medium`
- **Auto-file**: `no (on-demand: medium)`
- **Pillar / Lens**: `dry` · `L8` (`DRY:Config, constant & doc drift`)
- **Score impact (solo fix)**: `pillar +0.6` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore"]`
- **Location**: `AGENTS.md:18` (`# Agent Guidelines for zuraffa_intents`); `.specify/memory/constitution.md:1-50` @ `22f6108`
- **Defective code**:
  ```markdown
  # Agent Guidelines for zuraffa_intents        ← AGENTS.md:18
  # [PROJECT_NAME] Constitution                 ← constitution.md:1
  ### [PRINCIPLE_1_NAME]  [PRINCIPLE_1_DESCRIPTION]   ← constitution.md:6-8
  ```
- **Architectural diagnosis & proof**: The repo rules file names another package in its only repo-specific heading; every rule body below it is fleet boilerplate, so an agent reading "Guidelines for zuraffa_intents" in the `zuraffa_vendure` checkout has a false anchor. The constitution is the untouched `constitution-template.md` (placeholders `[PROJECT_NAME]`, `[PRINCIPLE_1_NAME]`, `[CONSTITUTION_VERSION]`), so `speckit`'s "cite the constitution" gate cites nothing. #143 tracks stale claims in `MIGRATION-V8.md`/`CHANGELOG.md`/`specs/001` but names neither file. Severity medium per `L8` (doc drift on the rules file an agent must trust), low blast radius.
- **Sibling check**: `example/README.md`, `README.md`, `PUBLISH.md` name the repo correctly.
- **Scope boundary**:
  - **In scope (ONLY touch)**: `AGENTS.md` (line 18 only), `.specify/memory/constitution.md` (fill the template with the repo's actual principles: Result-channel discipline, document↔decoder agreement, generated-file immutability, test concurrency 2).
  - **Out of scope (DO NOT touch)**: the fleet pointer block (`AGENTS.md:1-16`), the misfire/pool/dependency/tmp-clone/test-concurrency/bump sections (fleet-owned), `MIGRATION-V8.md`/`CHANGELOG.md` (#143).
- **Implementation plan (execute exactly)**:
  1. Change `AGENTS.md:18` to `# Agent Guidelines for zuraffa_vendure`.
  2. Replace `.specify/memory/constitution.md` with a filled constitution: version `1.0.0`, ratified `2026-12-31`, five principles drawn from the code's own invariants (I. Typed failures only — every failure crosses a port as `AppFailure` in `Err`; II. Document↔decoder agreement — every document field must exist on the entity the decoder reads; III. Generated artifacts are immutable — `*.zorphy.dart`/`api.txt` only via their tools; IV. Test concurrency 2; V. Read-only audits, TDD-gated changes).
  3. No test needed; `dart analyze` unaffected.
- **Test / Mask plan**: n/a (documentation). Verify with `grep -n zuraffa_intents AGENTS.md` → no hits, and `grep -c '\[PROJECT_NAME\]' .specify/memory/constitution.md` → `0`.
- **Acceptance criteria**:
  - [ ] `grep -c "zuraffa_intents" AGENTS.md` prints `0`
  - [ ] `grep -c "\[PROJECT_NAME\]\|\[PRINCIPLE_1_NAME\]" .specify/memory/constitution.md` prints `0`
  - [ ] Diff is limited to the **In scope** files
- **Depends on**: `none`
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md medium or ALL)`

#### CQ10. `VendureStoreRepository._put` retargets every registered singleton slot to any written entity, so two slots of one entity type collapse — Medium
- **Classification**: `real-defect`
- **Severity**: `medium`
- **Auto-file**: `no (on-demand: medium)`
- **Pillar / Lens**: `architecture` · `L16` (`ARCH:State & lifecycle` — shared mutable state)
- **Score impact (solo fix)**: `pillar +0.5` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["bug"]`
- **Location**: `lib/src/v8/commerce/vendure_store_repository.dart:51-56` (`_put`), `:157-164` (`_readThrough`) @ `22f6108`
- **Defective code**:
  ```dart
  void _put(T entity) {
    store.upsert(descriptor, entity);
    for (final key in _slots.keys) { _slots[key] = entity; }   // every slot ← this entity
  }
  ```
- **Architectural diagnosis & proof**: **Probed**: register `slot-1` → product `a`, then `slot-2` → product `b`; *before any `put`*, both slots already read `b` (the second `readThroughSingleton`'s `_put(value)` at `:160` retargeted `slot-1`); after one `put(c)`, both read `c`. The repository doc (`:33-35`) says "Only keys registered by a singleton read-through live here: a list page or a keyed entity write never retargets them" — true for `putAll`, but *any* `put` and *any* singleton *fetch* retarget *every* slot. Today each `VendureStoreRepository<T>` is constructed once per entity type and registers exactly one slot (`active-order`, `active-customer`, `current-user`, `active-channel`), so no live caller is bitten; the invariant is latent and breaks the moment a second singleton key is registered on one repository (e.g. a `watchActiveCustomer`-style second consumer key). Distinct from #111, which is about the `_singletonKeys.add` *registration* mutant on `refreshThroughSingleton` (`:139-146`), not the cross-slot write.
- **Sibling check**: `putAll` deliberately leaves slots alone (`:65-74`); `_readThrough` then re-writes `_slots[key] = value` at `:162` only for `key` — i.e. the code *intends* per-key targeting and `_put` defeats it.
- **Scope boundary**:
  - **In scope (ONLY touch)**: `lib/src/v8/commerce/vendure_store_repository.dart` (`_put` and its two callers), `test/v8/commerce/commerce_test.dart` (`group('store repository')`).
  - **Out of scope (DO NOT touch)**: `ZfaStore`, the cached use cases, `api.txt`, #111's test additions.
- **Implementation plan (execute exactly)**:
  1. Change `_put` to upsert only: `void _put(T entity) => store.upsert(descriptor, entity);`.
  2. In `put(T entity, ZfaContext context)`: after `_put(entity)`, retarget **only** the slots whose registered key this entity is the latest instance of. Since the public contract today is "a keyed `put` refreshes the active slot", keep that for the single-slot case explicitly: `for (final key in _singletonKeys) { _slots[key] = entity; }` is the *current* behaviour — so to fix the collapse without changing the single-slot contract, store the slot's *own* entity on registration and only retarget a slot when the written entity is that slot's logical successor. Minimal correct shape:
     ```dart
     void _put(T entity, {Object? forSlot}) {
       store.upsert(descriptor, entity);
       if (forSlot != null && _singletonKeys.contains(forSlot)) _slots[forSlot] = entity;
     }
     ```
     `_readThrough` calls `_put(value, forSlot: key)`; `put(entity)` calls `_put(entity)` then, to preserve "a mutation result refreshes the active slot" for the *one* registered slot, `if (_singletonKeys.length == 1) _slots[_singletonKeys.single] = entity;` (documented as the single-active-slot invariant).
  3. Tests in `commerce_test.dart` store-repository group: (a) two singleton keys keep distinct entities across each other's fetch and across a later `put`; (b) the existing `:761`/`:792` tests still pass (single-slot retargeting preserved); (c) negative control from #111 (`refreshThrough` registers no slot) still passes.
- **Test / Mask plan**: `commerce_test.dart:761-816` test only single-slot behaviour — the collapse is unobservable there. Mirrored path `test/v8/commerce/commerce_test.dart`.
- **Acceptance criteria**:
  - [ ] Test (a) passes: two slots stay distinct after fetch and `put`
  - [ ] Existing `:717`, `:738`, `:761`, `:792` tests pass unchanged
  - [ ] `dart test -j 2 test/v8/commerce` exits `0`; `dart analyze --fatal-infos` exits `0`
  - [ ] Diff is limited to the **In scope** files
- **Depends on**: `none` (coordinate with #111's test additions in the same group)
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md medium or ALL)`

#### CQ11. Two `.workarounds/` records are stale: the upstream fixes (#96, #1983) have landed and their probes now assert fixed behaviour — Medium
- **Classification**: `real-defect`
- **Severity**: `medium`
- **Auto-file**: `no (on-demand: medium)`
- **Pillar / Lens**: `architecture` · `L18` (`ARCH:Package hygiene` — stale workaround records)
- **Score impact (solo fix)**: `pillar +0.5` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore"]`
- **Location**: `.workarounds/bool-decode-of-object-envelope/workaround.md` (status `active`, `issue_number: 96`); `.workarounds/union-root-data-object-mock/workaround.md` + `.workarounds/json-scalar-object-mock/workaround.md` (status `active`, `issue_number: 1983`); example markers at `example/bin/src/req_commerce.dart:1831, 2004`, `req_domain_ops.dart:44, 105, 466, 692, 783, 1090, 1513, 1771` @ `22f6108`
- **Defective code**:
  ```yaml
  status: "active"           # bool-decode-of-object-envelope/workaround.md:3
  issue_number: 96           # yet customer_auth_documents_test.dart:75-111 asserts the fixed decoder
  ```
- **Architectural diagnosis & proof**: `test/v8/commerce/customer_auth_documents_test.dart:75-153` asserts `logout`/`deleteAddress` decode `{'success': true}` → `true` and the malformed envelope → `vendure.boundary` — i.e. the #96 fix (`vendure_auth.dart:61-74`, `vendure_customer.dart:78-86`) is on `master`. `test/add_item_to_order_union_regression_test.dart:10-28` asserts `AddItemToOrderDataMockData.single()` seeds and decodes the sealed union — i.e. the #1983 union-root fix is in `zuraffa_codegen@dev.72`, which this repo resolves. The three records still say `status: active` and their drift probes in the example still assert the *broken* behaviour (they will fail once the markers are removed without updating the probe, or — worse — keep passing while asserting a bug). Per the repo's misfire rule, a landed fix must be followed by `/skill:workaround-whole <slug>`. Open #140 (the #96 revert) and #141 (the #1983 revert) already exist; this finding is **covered** by them and is recorded here for the score, not filed.
- **Sibling check**: `catalog-product-by-id-refresh` (#95) and `tax-rates-query-rate-field` (#94) records — #145 tracks both reverts (their fixes also landed: `vendure_catalog.dart:201-208` forwards `refresh`, the tax document selects `value`).
- **Scope boundary**:
  - **In scope (ONLY touch)**: the three `workaround.md` records + their `.workarounds/<slug>/` siblings; the 12 example marker/probe sites listed above.
  - **Out of scope (DO NOT touch)**: `lib/`, `test/`, generated files.
- **Implementation plan (execute exactly)**: run `/skill:workaround-whole bool-decode-of-object-envelope`, `… union-root-data-object-mock`, `… json-scalar-object-mock` (and `catalog-product-by-id-refresh`, `tax-rates-query-rate-field` for #145) — each removes the markers and drift probes, asserts the fixed behaviour, and closes its record. Owned by #140/#141/#145.
- **Test / Mask plan**: the drift probes are *asserts-the-bug* masks (`oracle` §7) — they pin behaviour that is already fixed. Mirrored path: the example runner itself (`cd example && dart run`).
- **Acceptance criteria**:
  - [ ] `grep -rn "WORKAROUND(" example/ lib/ test/` prints only the `example/README.md` documentation lines
  - [ ] Every `.workarounds/*/workaround.md` has `status: reverted` and a `reverted_at`
  - [ ] `cd example && dart run` exits `0`
- **Depends on**: `arrrrny/zuraffa_vendure#140, #141, #145`
- **Unlocks**: `none`
- **Filed as**: `covered by #140/#141/#145` *(existing issues; not re-filed)*

#### CQ12. `scripts/local_ci.sh` pins `zuraffa_ci ^1.4.0` while `pubspec.yaml` requires `^1.5.14` and CI runs v1.5.7 — Medium
- **Classification**: `real-defect`
- **Severity**: `medium`
- **Auto-file**: `no (on-demand: medium)`
- **Pillar / Lens**: `dry` · `L8` (`DRY:Config drift`)
- **Score impact (solo fix)**: `pillar +1.8` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore"]`
- **Location**: `scripts/local_ci.sh:9` (`ZURAFFA_CI_VERSION:=^1.4.0`); `pubspec.yaml:31` (`zuraffa_ci: ^1.5.14`); `.github/workflows/ci.yaml:34` (v1.5.7) @ `22f6108`
- **Defective code**:
  ```sh
  : "${ZURAFFA_CI_VERSION:=^1.4.0}"      # local_ci.sh:9
  zuraffa_ci: ^1.5.14                     # pubspec.yaml:31
  ```
- **Architectural diagnosis & proof**: The local gate and the hosted gate can run different engine majors. `zci_engine_guard` only checks the *activated global* satisfies `^1.4.0`, so a developer on 1.4.x passes locally while CI (1.5.7) enforces whatever 1.5 added (the `manifest-profile: app` input at `ci.yaml:36` is a 1.5 feature). Open #119 names "align local_ci.sh's zuraffa_ci pin with pubspec (^1.5.8)" as one of six items; the pubspec floor has since moved to `^1.5.14`, so #119's target is itself stale. This finding pins the current numbers.
- **Sibling check**: `scripts/zci_engine.sh:27` defaults to `^1.4.0` too (the library's own default — fine, the adapter is what must pin).
- **Scope boundary**:
  - **In scope (ONLY touch)**: `scripts/local_ci.sh:9`.
  - **Out of scope (DO NOT touch)**: `zci_engine.sh`, CI workflow pins, `pubspec.yaml`, the other #119 items.
- **Implementation plan (execute exactly)**: set `: "${ZURAFFA_CI_VERSION:=^1.5.14}"` (match the pubspec floor), update the header comment on `:3` from `^1.4.0` to `^1.5.14`.
- **Test / Mask plan**: run `sh scripts/local_ci.sh --help` → the guard activates 1.5.x if needed and the engine answers.
- **Acceptance criteria**:
  - [ ] `grep -n 'ZURAFFA_CI_VERSION:=' scripts/local_ci.sh` shows `^1.5.14`
  - [ ] `sh scripts/local_ci.sh version` exits `0`
  - [ ] Diff is limited to `scripts/local_ci.sh`
- **Depends on**: `none` (fold into #119 if it is still open when this is executed)
- **Unlocks**: `none`
- **Filed as**: `covered by #119` *(existing issue names this exact alignment; recorded for the score)*

### Low (on-demand — `oracle-create-issue <report> low` or `ALL`)

#### CQ13. `VendureAuthSession.rotate` compares tokens with `identical || ==` — redundant identity check — Low
- **Classification**: `real-defect`
- **Severity**: `low`
- **Auto-file**: `no (on-demand: low)`
- **Pillar / Lens**: `architecture` · `L13` (`ARCH:Mathematical simplification`)
- **Score impact (solo fix)**: `pillar +0.5` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore"]`
- **Location**: `lib/src/v8/commerce/vendure_auth_session.dart:35` @ `22f6108`
- **Defective code**:
  ```dart
  if (identical(next, _token) || next == _token) return;   // == already covers identical
  ```
- **Architectural diagnosis & proof**: `String.==` is value equality and reflexive; `identical(a, b)` implies `a == b`, so the `identical` clause is dead. Harmless but it is the kind of micro-noise a reader has to reason about; and the method's doc (`:30-33`) explains rotation as a value swap, which `==` alone expresses. Severity low (hygiene).
- **Sibling check**: `VendureSessionInterceptor.capture` (`:113`) uses plain `token == authToken` — the simpler form already in the codebase.
- **Scope boundary**:
  - **In scope (ONLY touch)**: `lib/src/v8/commerce/vendure_auth_session.dart:35`.
  - **Out of scope (DO NOT touch)**: everything else.
- **Implementation plan (execute exactly)**: `if (next == _token) return;`.
- **Test / Mask plan**: existing `vendure_session_interceptor_test.dart` S17 covers rotation; no new test.
- **Acceptance criteria**:
  - [ ] `dart test -j 2 test/v8/vendure_session_interceptor_test.dart` exits `0`
  - [ ] `dart analyze --fatal-infos` exits `0`
- **Depends on**: `none`
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md low or ALL)`

#### CQ14. `vendureLanguageCodeFor` recompiles nothing but normalizes via `StringBuffer` per call; `_letters`/`_digits` are already hoisted — Low
- **Classification**: `real-defect`
- **Severity**: `low`
- **Auto-file**: `no (on-demand: low)`
- **Pillar / Lens**: `architecture` · `L18` (`ARCH:Performance` — minor, measured not needed)
- **Score impact (solo fix)**: `pillar +0.5` · `overall +0.0` *(raw `+0.0`)* · `score_in_telemetry: false`
- **Labels**: `["chore"]`
- **Location**: `lib/src/v8/vendure_config.dart:112-134` (`_normalizeBcp47`) @ `22f6108`
- **Defective code**:
  ```dart
  final parts = tag.trim().replaceAll('_', '-').split('-');   // 3 allocations for the common single-subtag case
  ```
- **Architectural diagnosis & proof**: `endpointFor` and `variablesFor` call this on **every** request (`vendure_config.dart:207-222`, `vendure_channel_interceptor.dart:85`). The common tag (`en`, `tr`, `de`) allocates a trimmed copy, a replaced copy, a split list and a `StringBuffer` to return itself. Severity low — the cost is nanoseconds per request, but it is on the hot path and a `if (!tag.contains('_') && tag == tag.toLowerCase()) return tag;` fast path is a one-liner with zero risk. Recorded as a Low, not an optimization theatre finding, because the fast path is strictly simpler than the current code.
- **Sibling check**: none (single implementation).
- **Scope boundary**:
  - **In scope (ONLY touch)**: `lib/src/v8/vendure_config.dart` (`_normalizeBcp47` first line).
  - **Out of scope (DO NOT touch)**: everything else.
- **Implementation plan (execute exactly)**: prepend `if (!tag.contains('_') && !tag.contains(' ') && tag == tag.toLowerCase()) return tag;` to `_normalizeBcp47`.
- **Test / Mask plan**: `test/v8/vendure_language_code_test.dart` already covers all branches; add one case `vendureLanguageCodeFor('en') == 'en'` is already covered by `'tr'`.
- **Acceptance criteria**:
  - [ ] `dart test -j 2 test/v8/vendure_language_code_test.dart` exits `0`
  - [ ] `dart analyze --fatal-infos` exits `0`
- **Depends on**: `none`
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md low or ALL)`

## 3. Advisory notes (non-defect — `0.0` pts, NEVER filed, excluded from ALL)
- **ADV1** (`lib/src/v8/commerce/vendure_commerce_operation.dart:95-406`, `architecture`): `VendureCommerceOperation` is a 47-value enhanced enum with per-value document strings — a data-driven registry, exactly the shape `L2` wants; the `switch` over `effectiveKind` in the gateway (`:160-167`) is exhaustive over a 4-value enum. No OCP violation.
- **ADV2** (`lib/src/v8/commerce/vendure_commerce_usecase.dart:175-203`, `architecture`): `watchAsStream` suppresses re-emission via `next == last` (entity equality) — a consumer writing an equal entity gets no event, which is the intended "no spurious recomputation" contract; not a defect.
- **ADV3** (`lib/src/v8/commerce/vendure_commerce_intent.dart:168-200`, `dry`): the commerce `GraphqlOperation<V,D>` and `zuraffa_graphql`'s `GraphqlOperation<TVariables,TData>` collide under `package:vendure/vendure.dart` — every test file writes `hide GraphqlOperation`. Owned by #115/#137; advisory here because the rename is an API change already specced.
- **ADV4** (`lib/src/v8/vendure_client.dart:567-576`, `architecture`): `_connectionKey` joins with `\u0001` — fine for a map key; not serialized. No finding.
- **ADV5** (`test/v8/commerce/commerce_test.dart:29-41`, `tdd`): `_packageRoot()` walks up from `Directory.current` — the only `Directory.current` read in the suite, read-only, safe under `-j 2`. No isolation defect.

## 4. Not verified
- **Live Vendure server acceptance of the duplicate `GuestCheckoutError` spread** — no graphql-js/node on this host to run `validate()`; classified from the spec's field-merging rule (`OverlappingFieldsCanBeMerged` merges identical inline fragments on the same type condition). If a server rejects it, `CQ8` rises to High; the fix is identical.
- **Nightly Mutation gate survivors beyond #111** — the gate has been red since Dec 22; this run did not execute the 6-hour sweep (`zuraffa_mutation_gate` over 9 files). `mutation-scope.xml`'s 9/33 hand-written-file denominator is recorded in the TDD report (`TDD4`).
- **`WsGraphqlTransport` reconnect behaviour under a token rotation while a subscription is mid-flight** — exercised by M7/M9 with a loopback server; the real transport's backoff is in `zuraffa_graphql`, not read here beyond the `GraphqlPort` contract.
- **Coverage floor measurement under the fresh resolve** — `dart test --coverage` was still running at report time (instrumented JIT of a 650-file package); the floor (`57.81`) is compared against the *last certified* number in the TDD report's inventory.

## 5. Disproved hypotheses
- **H1**: `_changes` broadcast controller is never closed → **DISPROVED as stated** — `VendureAuthSession.dispose()` closes it (probed: a listener receives `done`). The surviving finding is the narrower `CQ4` (nothing in `stop()` *calls* `dispose`).
- **H2**: `ZfaPipeline.run` in `dev.73` would also swallow the decode-Error test's `StateError` → **DISPROVED** — decode runs in `.flatMap` *after* the pipeline (`vendure_client.dart:137`); test `:606-626` passes.
- **H3**: the duplicate `GuestCheckoutError` spread is a guaranteed GraphQL validation error → **DISPROVED** — identical inline fragments on one type condition are merged by `OverlappingFieldsCanBeMerged`; downgraded to Medium hygiene (`CQ8`).
- **H4**: `_decrementing` leaks `activeCount` when the returned stream is never listened to → **DISPROVED as a new finding** — `activeCount++` at `:202` precedes `_decrementing`, and a never-listened controller never runs `onListen`, so the count is incremented without a matching decrement; but open #135 ("count factory subscriptions on listen") owns exactly this line and fix. `covered by #135`.
- **H5**: `subscriptionConnectionParams` misreports "the most recent pooled subscription" because `_pool.values.last` is insertion order → **DISPROVED** — the doc at `:261-267` says "the latest subscription's market wins for the connection as a whole from then on", and each pooled transport has its own provider (`:187-194`) that reads *its own* `context`; the public method is a diagnostic that reports the last-inserted key, which is what its doc says it does. No finding.
- **H6**: `VendureChannelInterceptor.variablesFor` matches `$languageCode` by substring (would also match `$languageCodeX`) → **DISPROVED as new** — owned by #117 (`covered by #117`).
- **H7**: the `vendure_client.dart` `on Exception` clause at `:403` is dead under `dev.73` → **DISPROVED** — `http.ClientException` and `TimeoutException` are caught earlier by name, and a non-HTTP *Exception* from the transport still reaches `:403` because the pipeline only wraps `handler` (the whole `_send` future) — i.e. `_send`'s own catch clauses run first. Only `Error` subtypes now bypass `_send` (they propagate out of `_send` into the pipeline's `on Object`), which is the #148 contract.
- **H8**: `dart format --output=none --set-exit-if-changed .` would flag the generated tree → **DISPROVED** — 647 files, 0 changed.
- **H9**: the repo enforces 1:1 mirrored test pairing → **DISPROVED** — no `check_test_pairing.sh`, no `test-pairing-baseline.txt`; behavior-named suites are the repo's convention (no telemetry penalty applied).

## 6. Metrics & validation run

### Gate & telemetry results
| Check | Pillar | Result | Penalty | Linked `CQ` | Notes |
| --- | --- | --- | ---: | --- | --- |
| `dart analyze --fatal-infos` | `architecture` | `pass` | `0.0` | `—` | No issues found (Dart 3.14.0) |
| `dart format --output=none --set-exit-if-changed .` | `architecture` | `pass` | `0.0` | `—` | 647 files, 0 changed |
| `dart test -j 2` | `tdd` | **`fail`** | `18.0` | `CQ1` | `+187 -2` on fresh `dev.73` resolve; both owned by #148 |
| Mirrored test pairing | `tdd` | `0/37 (0%)` | `0.0` | `—` | Repo does not enforce 1:1 (no script/baseline); behavior-named suites — recorded in TDD report `TDD6`, no penalty |
| Coverage vs `coverage-floor.txt` | `tdd` | `measuring` | `0.0` | `—` | Instrumented run in progress at report time; floor `57.81` |
| Strict modes (`casts/inference/raw-types`) | `architecture` | `3/3` | `0.0` | `—` | `analysis_options.yaml:11-14` |
| `api.txt` / codegen / golden drift | `architecture` | **`fail`** | `6.0` | `CQ1` | `ZfaWatch` moved to `zfa_watch.dart` in `dev.73`; `api_summary --check` exits 1 |
| Uncertified HEAD | `tdd` | `cancelled` | `5.0` | `CQ1` | HEAD `22f6108`'s only CI run is `cancelled`; last completed `success` @ `7bc29e5` (Dec 30) |
| Last completed CI run (`CI` workflow) | `tdd` | `success` @ `7bc29e5` | `0.0` | `—` | Nightly `Mutation gate` separately `failure` since Dec 22 (#125) |

### Structural metrics
- **Effective LOC (`lib/` + `bin/`, non-generated `*.dart`)**: `23641` (`23.641` KLOC, `S = 2.107`); hand-written `lib/src/v8` subset ≈ 5.5 KLOC across 38 files.
- **Files over ceiling (>600 LOC, non-generated)**: `1` — `lib/src/v8/vendure_client.dart` (702) → `CQ3`.
- **`// ignore:` / `// ignore_for_file:` (prod)**: `0`.
- **`dynamic` / `as T` / `dart:mirrors` (prod)**: `1` (`dynamic` in a generated operation descriptor; hand-written code: 0).
- **`late` declarations (prod)**: `1` (`vendure_commerce_usecase.dart:176`, `late final StreamController` — initialized before use in the same expression; safe).
- **`TODO` / `FIXME` / `WORKAROUND(`**: `0` in `lib/`; `12` `WORKAROUND(` markers in `example/`, all 5 records tracked → `CQ11` (stale, covered by #140/#141/#145).
- **`dependency_overrides:`**: `none`.
- **Import cycles**: `0` (DFS over 38 hand-written `lib/src/v8` files).
- **Layer violations**: `0` (`package:vendure/src/` imported only by 10 test files, never by `lib/` or `example/`).
- **TDD commit-order check**: `zfa tdd verify --branch` → `PASS (0/0 lib file(s) test-first, base origin/HEAD, head 22f6108)` — HEAD is the base tip.
- **Tree status**: `git status --porcelain` clean (only `.dart_tool/`, an ignored lock and the ignored `coverage/` touched; `example/pubspec.lock` restored).

## Appendix A: Refutation ledger
```text
H1:  _changes broadcast controller never closed → DISPROVED (as stated) — VendureAuthSession.dispose() closes it (probed: listener receives done). Survivor: CQ4 (stop() never calls dispose).
H2:  dev.73 pipeline also swallows the decode-Error test's StateError → DISPROVED — decode runs in .flatMap after the pipeline (vendure_client.dart:137); test :606-626 passes.
H3:  duplicate GuestCheckoutError spread is a guaranteed validation error → DISPROVED — OverlappingFieldsCanBeMerged merges identical inline fragments; downgraded to CQ8 (Medium).
H4:  _decrementing leaks activeCount when never listened → covered by #135 — activeCount++ at :202 precedes onListen; #135 owns the fix.
H5:  subscriptionConnectionParams misreports recency via _pool.values.last → DISPROVED — each pooled transport reads its own context (:187-194); the method's doc states insertion-order semantics.
H6:  variablesFor matches $languageCode by substring → covered by #117.
H7:  vendure_client.dart:403 on Exception is dead under dev.73 → DISPROVED — _send's own catch clauses run before the pipeline wraps the handler future; only Error subtypes reach the pipeline's on Object (#148).
H8:  dart format would flag the generated tree → DISPROVED — 647 files, 0 changed.
H9:  repo enforces 1:1 mirrored test pairing → DISPROVED — no check_test_pairing.sh / test-pairing-baseline.txt; behavior-named suites (no telemetry penalty).
H10: VendureStoreRepository._put collapses singleton slots → VERIFIED (CQ10) — probed: slot-1 and slot-2 both read b before any put; both read c after one put.
H11: _firstEvent hangs on a silent-never-closing source → VERIFIED (CQ7) — probed: dispatch never completed within 4s; empty-closing source correctly yields vendure.subscription_empty.
H12: vendure_client.dart exceeds the 600-LOC ceiling → VERIFIED (CQ3) — wc -l = 702.
H13: two _Wire copies have diverged → VERIFIED (CQ2) — order copy: number/strings/currencyCode; catalog copy: read/languageCode/optionalLanguageCode/optionalString.
H14: setCustomerForOrderMutation spreads GuestCheckoutError twice → VERIFIED (CQ8) — probed count generated=2, cart=1.
H15: stop() never disposes authSession → VERIFIED (CQ4) — only caller of dispose() is example/bin/src/req_commerce.dart:1578.
H16: test :628-643 pins the pre-dev.73 kernel contract → VERIFIED (CQ1, fold-in #148) — emitted Err(UnexpectedFailure('Bad state: transport bug')); dev.70→dev.73 diff adds on Object at zfa_middleware.dart:112-113.
H17: api.txt golden drifts under dev.73 → VERIFIED (CQ1, fold-in #148) — api_summary --check @@ line 45847 @@ moves ZfaWatch to zfa_watch.dart.
H18: commerce tests seed cart mutations with the full Order wire → VERIFIED (CQ5) — commerce_test.dart:410,460; commerce_domains_test.dart:45,230 vs cart_documents.dart:78-111.
H19: FakeGraphqlPort/InMemoryVendureServer never validate seed vs document → VERIFIED (CQ6) — in_memory_vendure_server.dart:51 answers any map; the #94/#96 bugs passed through it.
H20: stale .workarounds records (#96, #1983) → VERIFIED (CQ11, covered by #140/#141/#145) — customer_auth_documents_test.dart:75-153 and add_item_to_order_union_regression_test.dart:10-28 assert the fixed behaviour.
H21: AGENTS.md titled zuraffa_intents; constitution unfilled → VERIFIED (CQ9) — AGENTS.md:18; constitution.md:1-50 placeholders.
H22: local_ci.sh pins ^1.4.0 vs pubspec ^1.5.14 → VERIFIED (CQ12, covered by #119) — local_ci.sh:9; pubspec.yaml:31.
H23: _decrementing activeCount increments at subscribe time → covered by #135.
H24: VendureAuthSession.rotate identical||== redundant → VERIFIED (CQ13) — vendure_auth_session.dart:35.
H25: _normalizeBcp47 allocates on the per-request hot path → VERIFIED (CQ14) — vendure_config.dart:113, called from endpointFor/variablesFor per request.
```

## Appendix B: Direct-run filing index (for `oracle-create-issue` & `oracle-cq-score/v1`)

| Key | Severity | Pillar | Lens | Auto-file | Δ Raw | Title | Labels | Depends on | Status | Issue |
| --- | --- | --- | --- | :---: | ---: | --- | --- | --- | --- | --- |
| `CQ1` | `urgent` | `tdd` | `L13` | `yes` | `+18.4` | A fresh `dart pub get` is base-red on `zuraffa_core dev.73` | `bug, high` | `none` | `fold-in` | `#148` |
| `CQ2` | `high` | `dry` | `L7` | `no` | `+0.0` | Consolidate the two diverging `_Wire` JSON readers | `chore, high` | `CQ1` | `pending` | `—` |
| `CQ3` | `high` | `architecture` | `L15` | `no` | `+0.0` | Split `vendure_client.dart` (702 LOC) under the ceiling | `chore, high` | `CQ1` | `pending` | `—` |
| `CQ5` | `high` | `tdd` | `L11` | `no` | `+0.0` | Cart mutations are seeded with the full Order wire | `chore, high` | `CQ1` | `pending` | `—` |
| `CQ7` | `high` | `architecture` | `L16` | `no` | `+0.0` | `_firstEvent` waits with no deadline (silent-source hang) | `bug, high` | `CQ1` | `pending` | `—` |
| `CQ4` | `medium` | `solid` | `L5` | `no` | `+0.0` | `stop()` never disposes the module-owned `authSession` | `chore` | `#133` | `pending` | `—` |
| `CQ6` | `medium` | `tdd` | `L11` | `no` | `+0.0` | The fake port never validates a seed against the document | `chore` | `CQ5` | `pending` | `—` |
| `CQ8` | `medium` | `dry` | `L6` | `no` | `+0.0` | `setCustomerForOrderMutation` spreads `GuestCheckoutError` twice | `chore` | `CQ1` | `pending` | `—` |
| `CQ9` | `medium` | `dry` | `L8` | `no` | `+0.0` | `AGENTS.md` titled `zuraffa_intents`; constitution unfilled | `chore` | `none` | `pending` | `—` |
| `CQ10` | `medium` | `architecture` | `L16` | `no` | `+0.0` | `_put` retargets every singleton slot (two slots collapse) | `bug` | `none` | `pending` | `—` |
| `CQ11` | `medium` | `architecture` | `L18` | `no` | `+0.0` | Stale `.workarounds/` records (#96, #1983) | `chore` | `#140, #141, #145` | `covered` | `#140/#141/#145` |
| `CQ12` | `medium` | `dry` | `L8` | `no` | `+0.0` | `local_ci.sh` pins `^1.4.0` vs pubspec `^1.5.14` | `chore` | `none` | `covered` | `#119` |
| `CQ13` | `low` | `architecture` | `L13` | `no` | `+0.0` | `rotate`'s redundant `identical || ==` | `chore` | `none` | `pending` | `—` |
| `CQ14` | `low` | `architecture` | `L18` | `no` | `+0.0` | `_normalizeBcp47` allocates on the per-request path | `chore` | `none` | `pending` | `—` |

```json
{
  "schema": "oracle-code-quality-index/v1",
  "scoring_schema": "oracle-cq-score/v1",
  "repo": "arrrrny/zuraffa_vendure",
  "head": "22f6108af15d8a3af6e49a4c78852b465dcc03cd",
  "date": "2026-12-31",
  "flavor": "dart",
  "effective_loc": 23641,
  "effective_kloc": 23.641,
  "size_factor_S": 2.107,
  "report": "CODE_QUALITY_REPORT_2026-12-31.md",
  "score": {
    "pillars": {
      "solid": {"score": 99.3, "grade": "A+", "defect_penalty": 0.66, "gate_penalty": 0.0},
      "dry": {"score": 97.2, "grade": "A+", "defect_penalty": 2.83, "gate_penalty": 0.0},
      "tdd": {"score": 68.4, "grade": "D", "defect_penalty": 8.63, "gate_penalty": 23.0},
      "architecture": {"score": 88.8, "grade": "B+", "defect_penalty": 5.24, "gate_penalty": 6.0}
    },
    "raw_overall": 87.0,
    "overall": 74.0,
    "grade": "C",
    "capped_by_urgent": true,
    "projected": {"after_urgent": 92.4, "after_high": 96.8, "after_medium": 99.4, "after_all": 100.0}
  },
  "telemetry": [
    {"check": "dart test -j 2 (fresh dev.73 resolve)", "pillar": "tdd", "penalty": 18.0, "linked_cq": "CQ1"},
    {"check": "api.txt golden drift (ZfaWatch moved)", "pillar": "architecture", "penalty": 6.0, "linked_cq": "CQ1"},
    {"check": "uncertified HEAD (only cancelled CI run)", "pillar": "tdd", "penalty": 5.0, "linked_cq": "CQ1"}
  ],
  "findings": [
    {"key": "CQ1", "severity": "urgent", "classification": "real-defect", "auto_file": true, "pillar": "tdd", "lens": "L13", "score_in_telemetry": true, "title": "A fresh dart pub get is base-red on zuraffa_core dev.73", "labels": ["bug", "high"], "anchors": ["test/v8/vendure_client_test.dart:628-643", "api.txt:45845-45849", "pubspec.yaml:20"], "in_scope": ["pubspec.yaml", "api.txt", "test/v8/vendure_client_test.dart", "CHANGELOG.md"], "depends_on": [], "status": "fold-in", "issue_number": 148, "issue_url": "https://github.com/arrrrny/zuraffa_vendure/issues/148"},
    {"key": "CQ2", "severity": "high", "classification": "real-defect", "auto_file": false, "pillar": "dry", "lens": "L7", "score_in_telemetry": false, "title": "Consolidate the two diverging _Wire JSON readers", "labels": ["chore", "high"], "anchors": ["lib/src/v8/commerce/vendure_catalog_mapping.dart:130-227", "lib/src/v8/commerce/vendure_order_mapping.dart:302-400"], "in_scope": ["lib/src/v8/commerce/vendure_commerce_decode.dart", "lib/src/v8/commerce/vendure_catalog_mapping.dart", "lib/src/v8/commerce/vendure_order_mapping.dart", "lib/src/v8/commerce/vendure_search_mapping.dart", "test/v8/commerce/commerce_wire_test.dart"], "depends_on": ["CQ1"], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ3", "severity": "high", "classification": "real-defect", "auto_file": false, "pillar": "architecture", "lens": "L15", "score_in_telemetry": false, "title": "Split vendure_client.dart (702 LOC) under the ceiling", "labels": ["chore", "high"], "anchors": ["lib/src/v8/vendure_client.dart:1-702"], "in_scope": ["lib/src/v8/vendure_client.dart", "lib/src/v8/vendure_client_subscriptions.dart"], "depends_on": ["CQ1"], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ5", "severity": "high", "classification": "real-defect", "auto_file": false, "pillar": "tdd", "lens": "L11", "score_in_telemetry": false, "title": "Cart mutations are seeded with the full Order wire", "labels": ["chore", "high"], "anchors": ["test/v8/commerce/commerce_test.dart:410", "test/v8/commerce/commerce_test.dart:460", "test/v8/commerce/commerce_domains_test.dart:45", "test/v8/commerce/commerce_domains_test.dart:227-260"], "in_scope": ["test/v8/commerce/commerce_test.dart", "test/v8/commerce/commerce_domains_test.dart", "lib/src/v8/testing/vendure_fixtures.dart"], "depends_on": ["CQ1"], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ7", "severity": "high", "classification": "real-defect", "auto_file": false, "pillar": "architecture", "lens": "L16", "score_in_telemetry": false, "title": "_firstEvent waits with no deadline (silent-source hang)", "labels": ["bug", "high"], "anchors": ["lib/src/v8/commerce/vendure_commerce_gateway.dart:218-239"], "in_scope": ["lib/src/v8/commerce/vendure_commerce_gateway.dart", "test/v8/commerce/gateway_subscription_test.dart"], "depends_on": ["CQ1"], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ4", "severity": "medium", "classification": "real-defect", "auto_file": false, "pillar": "solid", "lens": "L5", "score_in_telemetry": false, "title": "stop() never disposes the module-owned authSession", "labels": ["chore"], "anchors": ["lib/src/v8/vendure_module.dart:146-152", "lib/src/v8/commerce/vendure_auth_session.dart:18-19"], "in_scope": ["lib/src/v8/vendure_module.dart", "test/v8/vendure_module_test.dart"], "depends_on": ["arrrrny/zuraffa_vendure#133"], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ6", "severity": "medium", "classification": "real-defect", "auto_file": false, "pillar": "tdd", "lens": "L11", "score_in_telemetry": false, "title": "The fake port never validates a seed against the document", "labels": ["chore"], "anchors": ["lib/src/v8/testing/in_memory_vendure_server.dart:37-52", "lib/src/v8/testing/fake_graphql_port.dart:120-219"], "in_scope": ["lib/src/v8/testing/in_memory_vendure_server.dart", "lib/src/v8/testing/fake_graphql_port.dart", "test/v8/testing/fake_document_validation_test.dart"], "depends_on": ["CQ5"], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ8", "severity": "medium", "classification": "real-defect", "auto_file": false, "pillar": "dry", "lens": "L6", "score_in_telemetry": false, "title": "setCustomerForOrderMutation spreads GuestCheckoutError twice", "labels": ["chore"], "anchors": ["lib/src/v8/commerce/vendure_commerce_documents/order_operations.dart:226-239"], "in_scope": ["lib/src/v8/commerce/vendure_commerce_documents/order_operations.dart", "lib/src/domain/entities/operations/set_customer_for_order_operation.dart", "api.txt", "test/v8/commerce/order_mutation_documents_test.dart"], "depends_on": ["CQ1"], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ9", "severity": "medium", "classification": "real-defect", "auto_file": false, "pillar": "dry", "lens": "L8", "score_in_telemetry": false, "title": "AGENTS.md titled zuraffa_intents; constitution unfilled", "labels": ["chore"], "anchors": ["AGENTS.md:18", ".specify/memory/constitution.md:1-50"], "in_scope": ["AGENTS.md", ".specify/memory/constitution.md"], "depends_on": [], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ10", "severity": "medium", "classification": "real-defect", "auto_file": false, "pillar": "architecture", "lens": "L16", "score_in_telemetry": false, "title": "_put retargets every singleton slot (two slots collapse)", "labels": ["bug"], "anchors": ["lib/src/v8/commerce/vendure_store_repository.dart:51-56", "lib/src/v8/commerce/vendure_store_repository.dart:157-164"], "in_scope": ["lib/src/v8/commerce/vendure_store_repository.dart", "test/v8/commerce/commerce_test.dart"], "depends_on": [], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ11", "severity": "medium", "classification": "real-defect", "auto_file": false, "pillar": "architecture", "lens": "L18", "score_in_telemetry": false, "title": "Stale .workarounds/ records (#96, #1983)", "labels": ["chore"], "anchors": [".workarounds/bool-decode-of-object-envelope/workaround.md:3", ".workarounds/union-root-data-object-mock/workaround.md:3"], "in_scope": [], "depends_on": ["arrrrny/zuraffa_vendure#140", "arrrrny/zuraffa_vendure#141", "arrrrny/zuraffa_vendure#145"], "status": "covered", "issue_number": 140, "issue_url": "https://github.com/arrrrny/zuraffa_vendure/issues/140"},
    {"key": "CQ12", "severity": "medium", "classification": "real-defect", "auto_file": false, "pillar": "dry", "lens": "L8", "score_in_telemetry": false, "title": "local_ci.sh pins ^1.4.0 vs pubspec ^1.5.14", "labels": ["chore"], "anchors": ["scripts/local_ci.sh:9", "pubspec.yaml:31"], "in_scope": ["scripts/local_ci.sh"], "depends_on": [], "status": "covered", "issue_number": 119, "issue_url": "https://github.com/arrrrny/zuraffa_vendure/issues/119"},
    {"key": "CQ13", "severity": "low", "classification": "real-defect", "auto_file": false, "pillar": "architecture", "lens": "L13", "score_in_telemetry": false, "title": "rotate's redundant identical || ==", "labels": ["chore"], "anchors": ["lib/src/v8/commerce/vendure_auth_session.dart:35"], "in_scope": ["lib/src/v8/commerce/vendure_auth_session.dart"], "depends_on": [], "status": "pending", "issue_number": null, "issue_url": null},
    {"key": "CQ14", "severity": "low", "classification": "real-defect", "auto_file": false, "pillar": "architecture", "lens": "L18", "score_in_telemetry": false, "title": "_normalizeBcp47 allocates on the per-request path", "labels": ["chore"], "anchors": ["lib/src/v8/vendure_config.dart:112-134"], "in_scope": ["lib/src/v8/vendure_config.dart"], "depends_on": [], "status": "pending", "issue_number": null, "issue_url": null}
  ]
}
```
