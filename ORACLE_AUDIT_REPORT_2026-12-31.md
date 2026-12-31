# Vendure (whole repository) Audit Report — zuraffa_vendure @ 22f6108

Audited 792 files inventoried (one `find`); **read whole: 108** — every hand-written `lib/` file (40), every `test/` file (23), every config/CI/tooling/script/workaround file (45). Generated `*.zorphy.dart` parts (≈640) and the generated `*_operation.dart` descriptors were inventoried and header-checked, not read line-by-line. LOC: `effective_loc` = 23,641 across 343 non-generated `lib/` files (≈5.5K hand-written `lib/src/v8`); tests 5,323 LOC across 23 files.
Verified against `zuraffa_core@8.0.0-dev.73`, `zuraffa_graphql@8.0.0-dev.72`, `zuraffa_codegen@8.0.0-dev.72`, `zorphy@3.11.8`, `http@1.7.0`, `analyzer@14.8.0`, `lints@6.1.0`, Dart 3.14.0 (stable).
Excluded open issues (snapshot 2026-12-31T18:43:07Z): #74, #100, #106–#146. **Concurrent issue filed during this run: #148** (19:01:31Z) — read in full; owns both base-red findings.

Dependency pins were read after applying the stale-resolve trap: the gitignored `pubspec.lock` held `zuraffa_core@dev.70` / `zuraffa_codegen@dev.65` under `^dev.72` constraints; deleting it and re-resolving moved `zuraffa_core` to **dev.73** and `zuraffa_codegen` to **dev.72**. The tracked `example/pubspec.lock` the resolve touched was restored; `git status` is clean.

## 0. Gates (Phase 2b — executed as CI does)

| Gate | Result |
| --- | --- |
| `dart analyze --fatal-infos` | **pass** — No issues found |
| `dart format --output=none --set-exit-if-changed .` | **pass** — 647 files, 0 changed |
| `cd example && dart analyze` | **pass** |
| `dart test -j 2` (300s timeout) | **BASE-RED — `+187 -2`** (see G6, G7) |
| `dart run zuraffa_ci:api_summary --check` | **BASE-RED** (via `api_surface_test`; see G7) |
| Coverage floor (`coverage-floor.txt` 57.81) / commerce 80% | see §5 — lcov could not be produced by the CI command order while the suite is red |
| Last completed CI run on `master` | `success` @ `7bc29e5` (2026-12-30T14:20:23Z). **The CI run for HEAD `22f6108` was `cancelled`** — HEAD has never been certified by a hosted run, and dev.73 was published after `7bc29e5`'s run. |
| Nightly Mutation gate | `failure` every night since 2026-12-22 (tracked: #111, #125) |

A red gate on a clean checkout is the first finding. Both red gates trace to one cause — dependency drift through caret constraints on the dev train — and are owned by the concurrent issue **#148**; they are recorded here as fold-ins, not re-filed.

## 1. Architectural strengths & design weaknesses (SWOT input)

### Strengths
- **Typed-failure discipline end to end.** Every decode raises `AppFailure` (`vendure_commerce_decode.dart:7-50`), the gateway's `_decode` converts any decoder throw into `Err(AppFailure.from(...))` (`vendure_commerce_gateway.dart:105-123`), and the vendure client's `_read` classifies by HTTP status *before and after* JSON parsing (`vendure_client.dart:434-527`, `_statusFailure:536-558`) so a 401/5xx with an HTML body still maps correctly. Pinned by `commerce_test.dart:422-443`, `:655-664`.
- **No static state; isolation is structural.** Two `VendureModule`s are two clients (`vendure_module_test.dart:174-199` M5); pooled per-key WebSocket transports carry their own immutable context and `connectionParamsProvider` (`vendure_client.dart:178-209`), pinned by M9/M10. Interceptor headers are resolved per call from `ZfaContext`, never stored (`vendure_channel_interceptor.dart:43-67`, C6).
- **Lean cart documents with a pinned complexity budget.** `order_mutation_documents_test.dart:180-191` asserts every cart mutation stays `< 2000` chars and never spreads the full `Order` graph (`:165-178`); the mapping layer (`vendure_order_mapping.dart:36-80`) fills unselected relations with honest empty values.
- **Deterministic test harness.** `FakeVendureClient` wires a virtual clock into both the kernel and the port's latency (`fake_vendure_client.dart:34-51`); zero `Future.delayed`, zero `DateTime.now()`, zero `Directory.current` in `test/` (probes). `markTestSkipped`/`skip:` count: 0.
- **Mutation scope is widening, not baseline.** `mutation-scope.xml:16-25` scopes the 9 hand-written core files with a documented 100%-clean entry rule.
- **Analyzer strict modes 3/3** (`analysis_options.yaml:18-21`: `strict-casts`, `strict-inference`, `strict-raw-types`); `unawaited_futures` + `cancel_subscriptions` on. Probe counters: 1 `dynamic`, 1 `late`, 1 `TODO`/`WORKAROUND` in production, 0 `dependency_overrides`, 0 import cycles (DFS over all 37 hand-written `lib/src/v8` files).

### Design weaknesses
- **Caret constraints on a fast-moving dev train make the fresh-resolve gate a moving target.** `pubspec.yaml:20,24,38` declare `^8.0.0-dev.7x` while the comment on `:22-24` says the port is pinned exactly — it is not (open #122). Two red gates today come entirely from this. The repo's own `isolated_clone_resolution_test.dart` guards *path* pins but nothing guards *version* drift.
- **The `ZfaStore`-backed repository conflates "a logical singleton slot" with "the latest entity of type T written through this repository".** `_put` (`vendure_store_repository.dart:51-56`) retargets **every** registered slot to **any** written entity — correct only while each entity type has at most one singleton key (G1).
- **The fake server answers any root field with whatever was seeded, so document ↔ payload agreement is untested by construction.** The suite seeds lean-document operations with full-schema wires (TDD2/TDD3) and the generated `*Data.fromWire` decoders with hand-built maps; the one real agreement test (`customer_auth_documents_test.dart`) exists only because #96 bit in production.
- **Engine surface is thin and mostly glue.** Of the 37 hand-written files, only four contain non-trivial algorithms (`vendure_language_code_for` BCP-47 mapping, `rootFieldOf` cursor lexer, `_read` status classification, the outbox drain loop); all are near-optimal — see `ENGINE_AUDIT_REPORT_2026-12-31.md`. The repo's complexity lives in its *documents and mappings*, which is where the defects are too.

## 2. Verified, high-confidence NEW gaps

### G1. `VendureStoreRepository._put` retargets every registered singleton slot on every write, so two singleton slots of one entity type collapse into one — Medium
- **Location**: `lib/src/v8/commerce/vendure_store_repository.dart:51-56` (`_put`), `:148-166` (`_readThrough`); sibling `:60-63` (`put`).
- **Defective code**:
  ```dart
  void _put(T entity) {
    store.upsert(descriptor, entity);
    for (final key in _slots.keys) {
      _slots[key] = entity;
    }
  }
  ```
- **Concrete failure scenario**: registering `slot-1` via `readThroughSingleton('slot-1', fetchA)` then `slot-2` via `readThroughSingleton('slot-2', fetchB)` — the second fetch's `_put(value)` (line 160) overwrites `_slots['slot-1']` with `B`. **Probed** (`PROBE_B`): before any `put`, both slots read `b`; after one `put(c)`, both read `c`. Any future second singleton key per entity type (e.g. a `VendureCustomer` with both `active-customer` and a `selected-customer`, or two `Order` slots) silently aliases. Today each `VendureStoreRepository<T>` is constructed with exactly one singleton key (`vendure_order.dart:54`, `vendure_customer.dart:32,44`, `vendure_system.dart:38`), so **no live caller is bitten** — this is a latent invariant break, not a live bug. Distinct from #111 (which is about the `_singletonKeys.add` *registration* survivor, lines 139-146).
- **Mask**: the three store-repository tests (`commerce_test.dart:737-816`) register exactly one slot per repository; no test registers two. The doc comment at `:27-35` describes the one-key design but nothing enforces it.
- **Single-PR fix**: make the slot write explicit — `_put` only upserts; `_readThrough` writes `_slots[key] = value` when `_singletonKeys.contains(key)` (it already does at 161-163, so delete lines 53-55 and keep the explicit write; `put` keeps retargeting by design per the doc comment "retargets the registered singleton slots" — if that behaviour is wanted, gate it on the entity's principal key matching the slot's current entity). Add the two-slot regression test from the probe.
- **Filed as**: `ENG2 pending (oracle-create-issue ENGINE_AUDIT_REPORT_2026-12-31.md high)` — the engine report carries the full clean-sheet fix; same lines (`_put` :51-56).


### G2. `VendureCommerceGateway._firstEvent` waits on `take(1).toList()` with no deadline and no cancellation race, so a subscription that neither emits nor closes hangs the dispatch forever — Medium
- **Location**: `lib/src/v8/commerce/vendure_commerce_gateway.dart:218-239` (`_firstEvent`), reached from `:160-167` (`_send` switch on `VendureCommerceKind.subscription`).
- **Defective code**:
  ```dart
  final events = await _port
      .subscribe(operation, variables: variables, context: context)
      .take(1)
      .toList();
  ```
- **Concrete failure scenario**: **Probed** (`PROBE_A2`): with a port whose `subscribe` returns a never-closing `StreamController` (a WebSocket that connected but the server never `next`s and never closes), `gateway.dispatch` did not complete within 4s and would not complete ever. The HTTP path `_send` in `vendure_client.dart:363-409` races `context.cancellation` and applies `config.timeout`; this path applies neither. Reachable today through `VendureCustomOperations.query/mutate` with a consumer intent whose `kind` is `subscription` (`vendure_custom_operations.dart:24-46` accepts any `kind`), and by any future subscription use case. The gateway doc at `:24-26` promises "cancellation, deadline and transport failures all cross the port as failures" — this path breaks that promise.
- **Mask**: `FakeGraphqlPort.subscribe` (`fake_graphql_port.dart:105-112`) is `async* { yield await _run(...); }` — it always emits exactly one event then closes, so no commerce test can reach the hang. No test covers `_firstEvent` with a silent source ("no test covers this").
- **Single-PR fix**: race the first event against the context's cancellation and the gateway's deadline the same way `VendureClient._send` does: `await Future.any([stream.take(1).toList(), context.cancellation.onCancel.then((_) => throw ...)])` with a timeout sourced from a `Duration firstEventTimeout` constructor parameter (default 30s), returning `AppFailure.timeout(code: 'vendure.subscription_timeout')`. Add a test with a `StreamController` that never closes and a cancelled context.
- **Filed as**: `#149 (auto, as ENG1 — ENGINE_AUDIT_REPORT_2026-12-31.md)`.


### G3. `vendure_client.dart` is 702 LOC, the only hand-written file over the 600-LOC ceiling — Low
- **Location**: `lib/src/v8/vendure_client.dart` (702 lines; `wc -l` probe).
- **Concrete failure scenario**: the file carries two axes of change — the HTTP request/response path (`_send`/`_read`/`_statusFailure`, lines 363-561) and the subscription pooling/decrementing machinery (`subscribe`/`_decrementing`/`dispose`, lines 140-256, 578-674). `#74`'s four >600-LOC files (`#69-#72`) are all generated operation descriptors and **do not include this file**, so the epic does not cover it. The repo has no explicit 600 rule in `AGENTS.md`; the fleet default ceiling applies. #112, #132, #134, #135 all touch this file — splitting first reduces their merge conflicts.
- **Mask**: n/a (structural).
- **Single-PR fix**: move `PooledSubscriptionPort`, `_PooledSubscription` and `_decrementing` into `vendure_client_subscriptions.dart` as a `part` (≈120 LOC), or split `_read`/`_statusFailure` into `vendure_http_response.dart`. Either lands the file under 600 with zero behaviour change; the `api.txt` golden is unaffected for the `part` route (no new public symbols).
- **Filed as**: `covered by #74` *(the EPIC's four files are a different set, but it is the repo's >600-LOC decomposition owner; vendure_client.dart should be appended to it)* — fold-in comment posted.


### G4. `setCustomerForOrderMutation` spreads `... on GuestCheckoutError` twice in one selection set — Low
- **Location**: `lib/src/v8/commerce/vendure_commerce_documents/order_operations.dart:226-230` and `:235-239`; propagated into the generated `lib/src/domain/entities/operations/set_customer_for_order_operation.dart:21` and `api.txt`.
- **Defective code** (both blocks identical):
  ```
  ... on GuestCheckoutError {
    errorCode
    errorDetail
    message
  }
  ```
- **Concrete failure scenario**: **Probed** (`PROBE_D`): 2 spreads in `setCustomerForOrderMutation`, 1 in the cart variant the commerce layer actually runs (`cart_documents.dart:285`, `vendure_commerce_operation.dart:153`). Per the GraphQL spec (§5.1 Field Selection Merging; graphql-js `OverlappingFieldsCanBeMerged`) two inline fragments with the same type condition and identical sub-selections are **merged, not rejected** — so this is redundancy, not a server error. Cost: every `SetCustomerForOrder` request through the generated descriptor carries the duplicated block; the golden and the generated file carry it too. Introduced by the `#69` part-file split (`76224b3`, 2026-12-26) — `git log -S` shows no purpose. Sibling check: the cart variant and `order_operations.dart`'s other 11 mutations each spread every error type exactly once.
- **Mask**: `entity_operation_descriptor_test.dart:87-94` parses all 47 documents for *operation count/name/kind* only; no test asserts a selection set is deduplicated. #118 (document↔schema↔decoder conformance gate) would catch it if it checks duplicates — note it there.
- **Single-PR fix**: delete lines 235-239 of `order_operations.dart`, regenerate (`dart run tool/generate_shop_api.dart && dart run build_runner build --delete-conflicting-outputs && dart run zuraffa_ci:api_summary --write`). **Depends on #148** for the `api.txt` regeneration slot to avoid a golden conflict.
- **Filed as**: `pending (not auto-filed; run oracle-create-issue TDD_AUDIT_REPORT_2026-12-31.md low — TDD12 carries the exact test + regeneration plan)`.


### G5. `VendureModule.stop()` never disposes the `VendureAuthSession` it owns, so `changes` listeners are never released — Low
- **Location**: `lib/src/v8/vendure_module.dart:146-152` (`stop`), `:42-48` (the module owns `authSession`); `lib/src/v8/commerce/vendure_auth_session.dart:17-19, 43-44`.
- **Concrete failure scenario**: `VendureAuthSession.dispose()` closes the broadcast controller (probed: a listener receives `done`), but the only caller in the repo is the example (`req_commerce.dart:1578`). `VendureModule.stop()` disposes the client and the HTTP client and leaves `_changes` open; a UI listening to `module.authSession.changes` never gets `done` and holds the subscription until the isolate dies. #133 (stop non-throwing) and #135 (single-port reset) both edit `stop()`/`dispose()` and do not mention `authSession`.
- **Mask**: `vendure_module_test.dart` M3 asserts only that `module.client` throws after stop; nothing asserts the session's stream closes.
- **Single-PR fix**: in `stop()` and the failed-`start` branch, call `await authSession.dispose()` only when the module created the session (`authSession == null` was passed — track `_ownsAuthSession` like `_ownsHttpClient`); an injected session stays caller-owned. Add an M-test asserting `module.authSession.changes` emits `done` after `stop()`.
- **Filed as**: `pending (not auto-filed; run oracle-create-issue CODE_QUALITY_REPORT_2026-12-31.md medium — CQ9)`.


### G6. *(fold-in → #148)* Base-red: `vendure_client_test.dart:628-643` pins the pre-dev.73 kernel contract
- **Location**: `test/v8/vendure_client_test.dart:628-643`; kernel contract `zuraffa_core-8.0.0-dev.73/lib/src/runtime/pipeline/zfa_middleware.dart:112-113` (diffed against dev.70: those two lines are the only change to `run`).
- **Mechanism**: `MockClient` throws `StateError('transport bug')` → `ZfaPipeline.run`'s new `on Object` catch converts it to `Err(UnexpectedFailure)` before `VendureClient._send` sees it → `throwsStateError` fails (`+187 -1`). The sibling tests at `:606-626` (decode) and `:645-670` (dispose) still pass because they throw outside the pipeline.
- **Filed as**: **Fold-in: #148** (filed 19:01:31Z during this run, same mechanism, same attribution proof; my independent dev.70↔dev.73 diff corroborates its root cause). Not re-filed.

### G7. *(fold-in → #148)* Base-red: `api.txt` golden drifts on the fresh resolve
- **Location**: `api.txt:45845-45849`; `test/api_surface_test.dart:7`.
- **Mechanism**: dev.73 moved `ZfaWatch` into `zfa_watch.dart`; the golden's "(referenced)" line moves. Public surface unchanged.
- **Filed as**: **Fold-in: #148**.

## 3. Not verified
- Whether graphql-js (Vendure's reference server) accepts the duplicate `GuestCheckoutError` spread — no local `graphql` npm package; classified from the spec text (§5.1 / `OverlappingFieldsCanBeMerged`) as merge-accepted. If a live Vendure rejects it, G4 rises to High.
- Coverage percentages under the fresh resolve: `dart test --coverage` exits 1 on the two red tests before `format_coverage` runs in the CI step order, so `coverage-floor.txt` (57.81) and the commerce 80% floor could not be measured *as CI measures them*. A full instrumented run was started separately; its result is in §5 if it completed.
- `vendure_codegen`'s `GraphqlDocumentParser` has no duplicate-selection rule (grep found none) — I did not read the parser whole.
- The example (`example/bin/src/*.dart`, 6.4K LOC) was inventoried and its workaround-marker lines read; it was not audited as production code (out of `lib/` scope per `oracle-code-quality` §1).
- `.zfa.json`, `build.yaml` interplay with `zfa` CLI generation — not exercised.

## 4. Disproved
- `VendureAuthSession.dispose()` leaves `_changes` open → **DISPROVED** by probe (`PROBE_C`: a listener receives `done` after `dispose()`). The surviving finding is that `stop()` never *calls* it (G5).
- `_firstEvent` hangs on a source that closes empty → **DISPROVED** by probe (`PROBE_A`: returns `vendure.subscription_empty` correctly). Only the never-closing source hangs (G2).
- `VendureChannelInterceptor`'s throwing-App-Check `Error` test (`C7`) is now red under dev.73 → **DISPROVED**: it calls `intercept` directly without a `ZfaPipeline`, so the new catch is not on its path; it passes.
- `logout`/`deleteCustomerAddress` still mis-decode the `{success}` envelope (tracked workaround `bool-decode-of-object-envelope`) → **DISPROVED** on master: `vendure_auth.dart:64-73` reads `['success']` and `customer_auth_documents_test.dart:74-153` asserts it. The workaround record is **stale** (revert tracked by #140).
- Union-root `*DataMockData.single()` throws (tracked workaround `union-root-data-object-mock`) → **DISPROVED** on dev.72: `add_item_to_order_union_regression_test.dart` passes. Record stale (revert tracked by #141).
- `_decrementing` leaks an `activeCount` when the returned stream is never listened → **DISPROVED as a new finding**: covered by #135 ("count factory subscriptions on listen").
- `subscriptionConnectionParams` reads `_pool.values.last` (insertion order, not recency) → **DISPROVED as a defect**: `_pool` is a `LinkedHashMap` keyed by connection key, entries are never re-inserted for an existing key (`vendure_client.dart:185-201`), so "last inserted key" is the intended "most recently *opened* transport"; the doc comment says exactly that. No finding.
- `vendureLanguageCodeFor` mis-maps `no-NO`/`zh-Hant-TW` → **DISPROVED**: `vendure_language_code_test.dart:6-45` pins every documented case; the function is a clean table-driven cascade (KEEP in the engine report).
- Import cycles in `lib/src/v8` → **DISPROVED**: DFS over all 37 files found 0 cycles.
- `pubspec.yaml` pins a sibling `path:` → **DISPROVED**: `isolated_clone_resolution_test.dart` guards it; `dependency_overrides` absent.

## 5. Validation run
```
dart analyze --fatal-infos                      → No issues found (exit 0)
dart format --output=none --set-exit-if-changed . → 647 files, 0 changed (exit 0)
(cd example && dart analyze)                    → No issues found (exit 0)
dart test -j 2 --timeout 300s                   → +187 -2  (exit 1)  [G6, G7 → #148]
dart run zuraffa_ci:api_summary --check         → mismatch at api.txt:45847 (exit 1)  [G7 → #148]
dart test --coverage (instrumented)             → see note in §3; floor check reports lcov missing under CI step order
zfa tdd verify --branch (origin/HEAD..22f6108)  → PASS (no lib/ behaviour changes on branch)
Probes (temp dir, deleted): PROBE_A/A2/B/C/D    → results cited inline above
git status --porcelain                          → clean (tracked example/pubspec.lock restored after the re-resolve)
```
CI on `master`: HEAD `22f6108` CI run **cancelled** (2026-12-31T06:29:11Z); last completed CI **success** @ `7bc29e5` (2026-12-30T14:20:23Z) — before dev.73 was published (15:44Z on 12-31). Nightly Mutation gate `failure` nightly since 2026-12-22 (#111/#125).

## Appendix: refutation ledger
```text
H1: _put retargets every singleton slot → VERIFIED (G1, medium) — store_repository.dart:51-56; PROBE_B: slot-1=b slot-2=b before put, both c after.
H2: _firstEvent hangs on a silent-then-closing source → DISPROVED — PROBE_A returns vendure.subscription_empty (gateway.dart:228-235).
H2b: _firstEvent hangs on a never-closing source → VERIFIED (G2, medium) — PROBE_A2 timeout 4s; gateway.dart:224-227 has no deadline/cancellation race.
H3: VendureAuthSession.dispose() leaves _changes open → DISPROVED — PROBE_C done=true after dispose (auth_session.dart:44).
H3b: VendureModule.stop() never calls authSession.dispose() → VERIFIED (G5, low) — module.dart:146-152; sole caller is example/req_commerce.dart:1578.
H4: setCustomerForOrderMutation spreads GuestCheckoutError twice → VERIFIED (G4, low) — PROBE_D generated=2 cart=1; order_operations.dart:226-239; introduced by 76224b3 (#69).
H4b: the duplicate spread is rejected by the GraphQL server → DISPROVED (spec §5.1 merges identical inline fragments) — left "not verified" against graphql-js in §3.
H5: vendure_client_test:628 fails because the test pins an old kernel contract → VERIFIED (G6) — dev.70↔dev.73 diff: zfa_middleware.dart:112-113 is the only change to run(); emitted Err(UnexpectedFailure 'transport bug'). Owned by #148.
H6: api.txt drift is a public-surface change → DISPROVED — the diff only moves ZfaWatch's "(referenced)" line into a new zfa_watch.dart block (G7, fold-in #148).
H7: logout/deleteAddress still mis-decode {success} → DISPROVED — vendure_auth.dart:64-73 reads ['success']; customer_auth_documents_test.dart:74-153 passes. Workaround record stale (#140).
H8: union-root *DataMockData throws → DISPROVED — add_item_to_order_union_regression_test.dart passes on codegen dev.72. Record stale (#141).
H9: vendure_client.dart over 600 LOC is covered by epic #74 → DISPROVED — #74 lists #69-#72 (generated operation files only). VERIFIED as G3 (low).
H10: _decrementing leaks activeCount on a never-listened stream → COVERED — #135.
H11: subscriptionConnectionParams reports the wrong market via _pool.values.last → DISPROVED — LinkedHashMap, no re-insert on existing key; doc comment matches (vendure_client.dart:178-201, 270-276).
H12: ChannelInterceptor C7 Error test goes red under dev.73 → DISPROVED — intercept() called directly, no pipeline on its path (channel_interceptor_test.dart:210-233 passes).
H13: import cycle in lib/src/v8 → DISPROVED — DFS 0 cycles over 37 files.
H14: coverage floor breached under fresh resolve → UNVERIFIABLE — lcov not produced while suite red; instrumented run pending at write time.
H15: vendureLanguageCodeFor mis-maps no-NO / zh-Hant-TW → DISPROVED — vendure_language_code_test.dart:6-45.
H16: the #96/#1983 tracked workarounds still describe live defects → DISPROVED (stale records, #140/#141 own the reverts).
H17: duplicate WORKAROUND markers untracked → DISPROVED — all 12 markers match 5 records; hygiene clean.
```
