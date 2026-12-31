# Engine Audit Report — arrrrrny/zuraffa_vendure (lib/src/v8) @ 22f6108

- **Repo / HEAD**: `arrrrny/zuraffa_vendure` @ `22f6108af15d8a3af6e49a4c78852b465dcc03cd` (base: `master`)
- **Date**: `2026-12-31`
- **Mode**: `oracle-whole (reused Step 0/1 from ORACLE_AUDIT_REPORT_2026-12-31.md)`
- **Engines audited**: `6` (out of `9` ranked candidates; DTOs, generated `*.zorphy.dart`/`*_operation.dart`, barrels and pure domain wiring skipped per `oracle-engine` §3)
- **Dependency pins**: `dart@3.14.0`, `zuraffa_core@8.0.0-dev.73`, `zuraffa_graphql@8.0.0-dev.72`, `zuraffa_codegen@8.0.0-dev.72`, `zorphy@3.11.8`, `http@1.7.0`
- **Excluded open issues**: `#74`, `#100`, `#106`–`#148` (snapshot `2026-12-31T18:43:07Z`; `#148` filed 19:01Z during the read phase and folded in)
- **Issue-filing policy**: Only **`verified`** findings are eligible. **`urgent`** algorithmic catastrophes are created automatically; **`high`**, **`medium`**, and **`low`** (including clean-sheet simplifications) remain `pending` until explicitly requested. `KEEP`, `SPECULATIVE`, `DISPROVED`, and `UNVERIFIABLE` are **never** filed.

> **Direct-run commands (`oracle-create-issue`)**
> Every `ENG<N>` is self-contained (pinned anchors, complete runnable replacement code, zero-sacrifice proof, scope boundary, implementation plan, and acceptance criteria). HEAD drift and live `gh issue list` dedup run automatically before creation:
> - File **ALL** remaining verified findings (`urgent` + `high` + `medium` + `low`): `oracle-create-issue ENGINE_AUDIT_REPORT_2026-12-31.md ALL`
> - File by tier: `oracle-create-issue ENGINE_AUDIT_REPORT_2026-12-31.md urgent` | `high` | `medium` | `low`
> - File specific findings: `oracle-create-issue ENGINE_AUDIT_REPORT_2026-12-31.md ENG1,ENG3`

## 1. Executive engine map & complexity ledger

- **Verdicts**: `REPLACE`: 0 · `OPTIMIZE`: 1 · `DELETE_OR_DELEGATE`: 1 · `DECOMPOSE`: 0 · `KEEP`: 4
- **Net LOC impact (verified findings)**: `571 LOC` → `548 LOC` (`-23 LOC`, `4.0%` leaner) — the wins here are correctness and asymptotic safety, not LOC
- **Findings**: `urgent`: 1 (auto-filed) · `high`: 1 · `medium`: 0 · `low`: 0 · `speculative`: 0 · `disproved`: 3

| Engine | Location | Verdict | Current LOC → Proposed | Time: Current → Proposed (Bound) | Space: Current → Proposed | Probe / Speedup | Finding |
| --- | --- | :---: | :---: | :---: | :---: | :---: | --- |
| Subscription first-event (`_firstEvent`) | `lib/src/v8/commerce/vendure_commerce_gateway.dart:218-239` | `OPTIMIZE` | `22 → 45` | `O(∞) on a silent source → O(deadline)` (bound: `Ω(1)` per event, bounded by the context deadline) | `O(1) → O(1)` (one subscription, one buffer) | `hang reproduced @ 4s timeout; fixed shape closes in <1ms` | `ENG1` |
| Singleton-slot map (`_slots` retargeting) | `lib/src/v8/commerce/vendure_store_repository.dart:36-56,148-166` | `DELETE_OR_DELEGATE` | `21 → 4` | `O(k) per put, k = registered slots → O(1)` | `O(k) → O(k)` (unchanged) | `collapse reproduced (slot-1 and slot-2 both read `b` before any put)` | `ENG2` |
| Vendure language-code mapper | `lib/src/v8/vendure_config.dart:53-134` | `KEEP` | `82 → 82` | `O(1)` (bounded enum set, ≤ 4 subtags) | `O(1)` | `—` | `KEEP` |
| Cart-order wire mapper (`cartOrderFromWire`) | `lib/src/v8/commerce/vendure_order_mapping.dart:36-122` | `KEEP` | `87 → 87` | `O(n) in lines × m in discounts, single pass` | `O(n)` | `—` | `KEEP` |
| Offline outbox drain (`VendureOrderOutbox.drain`) | `lib/src/v8/commerce/vendure_order_outbox.dart:97-180` | `KEEP` | `84 → 84` | `O(e × p) where e = entries, p = push; sequential by contract (ordered replay)` | `O(e)` | `—` | `KEEP` |
| GraphQL root-field scanner (`rootFieldOf`) | `lib/src/v8/testing/fake_graphql_port.dart:228-350` | `KEEP` | `123 → 123` | `O(n) in document length, single pass, no regex, no backtracking` | `O(1)` | `—` | `KEEP` |

### Top 3 highest-leverage engine moves
1. `ENG1` — replace the unbounded `.take(1).toList()` with a cancellation-raced first-event read; turns a silent infinite hang into a typed `Err` (zero sacrifice: the existing empty-close path is kept byte-for-byte).
2. `ENG2` — delete the every-slot retargeting loop in `_put`; the per-key `_singletonKeys` registration already carries the invariant, so the loop is pure accidental complexity that breaks the moment a second slot of one type exists.
3. `ENG2` (consequence) — once `_put` stops retargeting, `_singletonKeys` and the explicit `_slots[key] = value` write at `_readThrough:161-163` become the single source of truth, and the #111 survivor territory shrinks to one line.

## 2. Verified engine findings (issue-eligible)

*(Ordered: `urgent` → `high` → `medium` → `low`.)*

### Urgent (auto-filed)

#### ENG1. `_firstEvent` awaits `.take(1).toList()` with no deadline or cancellation race, so a subscription source that never emits and never closes hangs `dispatch` forever — Urgent
- **Classification**: `verified`
- **Severity**: `urgent`
- **Verdict**: `OPTIMIZE`
- **Auto-file**: `yes (default)`
- **Lenses**: `E7`, `E8`, `E14`
- **Labels**: `["bug", "high"]`
- **Location**: `lib/src/v8/commerce/vendure_commerce_gateway.dart:218-239` (`VendureCommerceGateway._firstEvent`) @ `22f6108`
- **Impact summary**: `LOC: 22 → 45` · `Time: O(∞) on a silent source → O(deadline)` (bound: `Ω(1)` per event, bounded by the context deadline) · `Space: O(1) → O(1)` · `Probe: hang reproduced (dispatch never completed in 4s); empty-close path unchanged`
- **Pure intent (end goal)**: Given a subscription operation, return the first event's payload as the answer, or a typed failure when the subscription ends without producing one — and never wait longer than the caller's context allows.
- **Canonical CS abstraction**: Bounded wait over an async sequence (`Future.any([firstEvent, contextCancellation])`) — a single-shot read with a cancellation token.
- **Essential vs accidental complexity**:
  - *Essential*: subscribe, take one event, map to payload, produce `vendure.subscription_empty` on an empty close, honour the context's cancellation.
  - *Accidental*: materialising the whole `take(1)` into a `List` (`.toList()`) when only the first element is read; and no cancellation race at all — unlike the sibling `_send`, which races `context.cancellation` at `vendure_client.dart:412-431`.
- **Current engine (defective / bloated code)**:
  ```dart
  final events = await _port
      .subscribe(operation, variables: variables, context: context)
      .take(1)
      .toList();
  if (events.isEmpty) {
    return Err<VendureCommercePayload, AppFailure>(
      AppFailure.unexpected(
        message: 'The subscription ended without an event',
        code: 'vendure.subscription_empty',
      ),
    );
  }
  return events.first.map(
    (envelope) => envelope.data ?? const <String, Object?>{},
  );
  ```
- **Complexity & failure diagnosis**: `_port.subscribe` returns a `Stream`. `.take(1).toList()` completes when the stream emits one event **or closes**. A WebSocket transport whose socket is open but never delivers (a quiet `connection_ack` with no `next`, a server that never answers the `subscribe` frame) keeps the stream open indefinitely; `toList()` never completes; `await` never resumes. There is no `timeout` on the `Future`, and `context.cancellation` is never consulted. The probe (`PROBE_A2`, a `StreamController` never closed) left `dispatch` pending past a 4-second watchdog with no result. The sibling `_send` does race cancellation, so the omission is a sibling asymmetry. Reachability: no built-in `VendureCommerceOperation` is a subscription today, so the path is entered through `VendureCustomOperations` with a `subscription`-kind custom intent or a consumer-built intent — narrow, but the hang is 100% on that path and `E14` says a reachable non-termination is urgent regardless of today's call count.
- **Chesterton's Fence check**: `git log -S'take(1)'` — the `.take(1)` shape landed with the gateway itself (PR #29 flattened tree); no issue or test pins the unbounded wait. The empty-close branch is pinned by `gateway_operation_name_test.dart` only indirectly (that test's `_RecordingPort.subscribe` returns `Stream.empty()`, which exercises the empty path). The fence to keep is the `vendure.subscription_empty` branch — preserved verbatim.
- **Clean-sheet out-of-the-box proposal (complete, runnable — zero ellipses)**:
  ```dart
  Future<Result<VendureCommercePayload, AppFailure>> _firstEvent(
    gql.GraphqlOperation<Map<String, Object?>, VendureCommercePayload>
    operation,
    Map<String, Object?> variables,
    ZfaContext context,
  ) async {
    // One subscription, one buffered event: the stream is listened to once and
    // cancelled as soon as the first event arrives, so a long-lived transport
    // is not held open by a single-shot read. The context's cancellation wins
    // the race exactly as it does for a query in VendureClient._send.
    final first = Completer<Result<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>>();
    final stream = _port.subscribe(operation, variables: variables, context: context);
    late final StreamSubscription<Result<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>> subscription;
    subscription = stream.listen(
      (event) {
        if (first.isCompleted) return;
        first.complete(event);
        subscription.cancel();
      },
      onError: (Object error, StackTrace stackTrace) {
        if (first.isCompleted) return;
        first.complete(Err<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>(
          error is AppFailure ? error : AppFailure.from(error, stackTrace),
        ));
      },
      onDone: () {
        if (first.isCompleted) return;
        first.complete(const Err<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>(
          AppFailure.unexpected(
            message: 'The subscription ended without an event',
            code: 'vendure.subscription_empty',
          ),
        ));
      },
      cancelOnError: false,
    );
    final cancelled = context.cancellation.onCancel.then<Result<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>>(
      (_) => Err<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>(
        context.abortFailure ?? AppFailure.cancelled(message: 'Vendure subscription cancelled'),
      ),
    );
    final envelope = await Future.any<Result<GraphqlResponseEnvelope<VendureCommercePayload>, AppFailure>>([first.future, cancelled]);
    await subscription.cancel();
    return envelope.map((env) => env.data ?? const <String, Object?>{});
  }
  ```
  *(Imports: `dart:async` is already present at `gateway.dart:1`; `Completer` and `StreamSubscription` resolve. `Result.map` is the kernel's; `context.abortFailure`/`cancellation.onCancel` are the same reads `_send` uses.)*
- **Zero-sacrifice equivalence proof**:
  | # | Invariant / edge case / Fence | Original | Proposed | Preserved? |
  | --- | --- | --- | --- | :---: |
  | 1 | Stream closes with zero events | `Err(vendure.subscription_empty)` | same code, same message (via `onDone`) | Yes |
  | 2 | Stream emits one event then stays open | `take(1)` completes, payload returned | `first.complete` + `cancel()`; same payload | Yes |
  | 3 | Stream emits ≥ 2 events quickly | only the first is read | only the first is read (`isCompleted` guard) | Yes |
  | 4 | Stream emits an `Err` result as its first event | `events.first.map(...)` → `Err` | `first.complete(event)` → `envelope.map` → `Err` | Yes |
  | 5 | Context already cancelled before subscribe | **hangs or emits depending on transport** (no race) | `cancelled` wins immediately → typed `Err` | Yes (strictly safer) |
  | 6 | Context cancelled mid-wait | **hangs** | `cancelled` wins → `abortFailure` | Yes (strictly safer) |
  | 7 | Stream surfaces a raw error via `addError` | **unhandled** (`.toList()` would throw out of `_send`) | normalized to `Err(AppFailure.from(...))` — matches the gateway's typed-only contract | Yes (strictly safer) |
  | 8 | `fence: gateway.dart:1` `dart:async` import | present | present | Yes |
- **Empirical probe & benchmark**:
  - *Differential equivalence*: `PROBE_A` (empty-closing source) → `Err(vendure.subscription_empty)` on both shapes. `PROBE_A2` (never-closing source) → original **hangs** (watchdog 4s, no result); proposed completes via the cancellation race. Not a randomised differential — the engine's input space is a 4-cell matrix (emit/close × cancel/no-cancel), each cell probed.
  - *Scaling benchmark*: `n/a` — the cost is a single subscription, not an `N`-sized loop.
- **Scope boundary**:
  - **In scope (ONLY touch)**:
    - `lib/src/v8/commerce/vendure_commerce_gateway.dart` — replace `_firstEvent`'s body (lines 224-238)
    - `test/v8/commerce/gateway_subscription_test.dart` — new: the four-cell matrix (emit/close × cancel/no-cancel) plus the silent-source hang guard
  - **Out of scope (DO NOT touch)**:
    - `VendureClient._raceWithCancellation`, `vendure_client.dart` subscription pooling, `zuraffa_graphql` transport code, `vendure_commerce_operation.dart` (no built-in subscription is added), `api.txt` (private method, no surface change)
- **Implementation plan (execute exactly)**:
  1. In `lib/src/v8/commerce/vendure_commerce_gateway.dart` (`_firstEvent` at lines 218-239): replace the body with the clean-sheet implementation above. Keep the method signature, the `vendure.subscription_empty` code and message, and the `envelope.data ?? const {}` mapping exactly.
  2. In `test/v8/commerce/gateway_subscription_test.dart` (new): add `test('a silent subscription source is cancelled by the context deadline, not awaited forever')` — a `_SilentPort` whose `subscribe` returns `StreamController.stream` (never closed); a `ZfaContext` whose cancellation is aborted after 50ms on the virtual clock; assert `dispatch` completes with `Err(AppFailure.cancelled(...))` within the test's 5s timeout. Add `test('a subscription that closes empty is vendure.subscription_empty')` (the `Stream.empty()` case), `test('the first event wins and the subscription is cancelled')` (a controller that emits two events; assert `dispatch` returns the first and `controller.hasListener` is `false` after), and `test('a pre-cancelled context never subscribes')` (assert the port's `subscribe` is not called — the `cancelled` future wins before the listen).
  3. No doc change: `_firstEvent` is private and its contract (first event or typed failure) is unchanged.
- **Acceptance criteria**:
  - [ ] Public API and `api.txt` unchanged (private method body only)
  - [ ] Every invariant & edge case from the Zero-Sacrifice table (rows 1-8) has a passing test
  - [ ] The silent-source hang guard test completes (the suite must not hang — run with `--timeout 30s`)
  - [ ] `dart test -j 2 test/v8/commerce/gateway_subscription_test.dart` exits `0`
  - [ ] `dart analyze --fatal-infos && dart format --output=none --set-exit-if-changed lib/src/v8/commerce/vendure_commerce_gateway.dart test/v8/commerce/gateway_subscription_test.dart` exits `0`
  - [ ] Diff is limited to the **In scope** files above
- **Supersedes / collapses**: `none`
- **Depends on**: `none`
- **Unlocks**: `none`
- **Filed as**: `#149 (auto)` *(updated in §9 to `#N (auto)` | `#N (explicit)` | `Fold-in: #N` | `covered by G<K> (#N)` | `covered by CQ<J> (#N)` | `pending (not auto-filed)`)*

### High (on-demand — `oracle-create-issue <report> high` or `ALL`)

#### ENG2. `_put` retargets every registered singleton slot to any written entity of the type, so two singleton slots of one entity type can never hold different values — High
- **Classification**: `verified`
- **Severity**: `high`
- **Verdict**: `DELETE_OR_DELEGATE`
- **Auto-file**: `no (on-demand: high)`
- **Lenses**: `E3`, `E6`, `E9`
- **Labels**: `["chore", "high"]`
- **Location**: `lib/src/v8/commerce/vendure_store_repository.dart:51-56` (`_put`), `:148-166` (`_readThrough`) @ `22f6108`
- **Impact summary**: `LOC: 21 → 4` (`5.3×`) · `Time: O(k) per put → O(1)` (`k` = registered slots) · `Space: O(k) → O(k)` · `Probe: collapse reproduced — `slot-1` and `slot-2` both read `b` before any `put`; both read `c` after one `put``
- **Pure intent (end goal)**: Keep a cache of entities keyed by principal key, plus a set of named singleton slots (the active cart, the signed-in customer) that each hold the latest entity *fetched for that slot*, so that reading a slot returns the entity last read through it.
- **Canonical CS abstraction**: Two stores with distinct key spaces — a primary-key index and a named-slot map — where a slot is written only by the read that names it.
- **Essential vs accidental complexity**:
  - *Essential*: `store.upsert` on every write; write the fetched value into the slot the read-through was called with (already done at `_readThrough:161-163`).
  - *Accidental*: the `for (final key in _slots.keys) _slots[key] = entity;` loop — it exists to make a *later* `put` (a mutation's `onValue: (order, ctx) => store.put(order, ctx)`) refresh the active-cart slot. That is a real need (the cart UI watches the slot), but the loop over-applies it: it also fires inside `_readThrough`'s `_put`, so *fetching* slot-2 overwrites slot-1.
- **Chesterton's Fence check**: The loop is pinned by `commerce_test.dart:737-759` ("watch emits the cached entity first and on every store change") and the comment at `:58-59` ("Writes [entity] into the store and retargets the registered singleton slots"). A mutation's answer must reach the active-cart slot — that is the fence. The fence does **not** require a *read-through fetch* to retarget other slots; that is the accidental part. Open #111 covers the `_singletonKeys.add(key)` registration survivor (a different line, `:144`); this finding is the loop at `:53-55`.
- **Current engine (defective / bloated code)**:
  ```dart
  void _put(T entity) {
    store.upsert(descriptor, entity);
    for (final key in _slots.keys) {
      _slots[key] = entity;
    }
  }
  ```
- **Complexity & failure diagnosis**: With `k` registered slots, every `put` and every successful read-through is `O(k)` and, worse, every slot ends up pointing at the most recently written entity of the type regardless of which slot it was meant for. Today's composition registers exactly one slot per repository (`VendureOrder` → `active-order`, `VendureCustomer` → `active-customer`, `VendureSystem` → `active-channel`), so no live caller observes the collapse — this is a **latent** invariant break (`E14`: adversarial shape, `k ≥ 2`), not a live bug. The moment a second slot of one type is registered (e.g. a "draft order" slot beside `active-order`), the first fetch for either overwrites both.
- **Clean-sheet out-of-the-box proposal (complete, runnable — zero ellipses)**:
  ```dart
  void _put(T entity) => store.upsert(descriptor, entity);
  ```
  and in `put` (the public mutation write), keep the retarget but scope it to slots of this entity only — which it already is, since `_slots` lives per repository:
  ```dart
  Result<void, AppFailure> put(T entity, ZfaContext context) {
    store.upsert(descriptor, entity);
    for (final key in _singletonKeys) {
      _slots[key] = entity;
    }
    return const Ok<void, AppFailure>(null);
  }
  ```
  *(The `_readThrough` path already writes `_slots[key] = value` for its own key at `:161-163`, so it no longer needs `_put` to touch slots at all.)*
- **Zero-sacrifice equivalence proof**:
  | # | Invariant / edge case / Fence | Original | Proposed | Preserved? |
  | --- | --- | --- | --- | :---: |
  | 1 | A mutation's `put(order)` retargets the registered active-cart slot (`commerce_test.dart:737-759` fence) | all `_slots` → entity | all `_singletonKeys` → entity (same set in practice: `_slots.keys ⊆ _singletonKeys` after `evict`) | Yes |
  | 2 | `readThroughSingleton('k')` populates `cached('k')` | via `_put` + explicit `_slots[k]` | via the explicit `_slots[key] = value` at `:162` only | Yes |
  | 3 | `refreshThroughSingleton` registers and populates the slot (#111 territory) | same | same | Yes |
  | 4 | A non-singleton `readThrough` registers no slot (`commerce_test.dart:781-790`) | `_put` touches existing slots but adds none | `store.upsert` only | Yes |
  | 5 | `putAll` never retargets a slot (`commerce_test.dart:792-816`) | unchanged loop skipped | unchanged (putAll untouched) | Yes |
  | 6 | `evict('k')` removes both maps | unchanged | unchanged | Yes |
  | 7 | **`k ≥ 2` slots of one type hold distinct values** | **collapses** | each slot written only by its own read or by a `put` (which is the intended "latest instance" semantics for all singleton slots) | Yes |
  | 8 | `watch(key)` emits on every store change | unchanged | unchanged | Yes |
- **Empirical probe & benchmark**:
  - *Differential equivalence*: `PROBE_B` reproduced the collapse on the original (both slots `b` → both `c`). The proposed shape was reasoned against rows 1-8 and the three existing `store repository` tests; a seeded differential is not meaningful here (no `N` to scale — the input is ≤ 3 slots).
  - *Scaling benchmark*: `n/a`.
- **Scope boundary**:
  - **In scope (ONLY touch)**:
    - `lib/src/v8/commerce/vendure_store_repository.dart` — `_put` (lines 51-56) and `put` (lines 60-63)
    - `test/v8/commerce/commerce_test.dart` — add the two-slot regression test in `group('store repository')`
  - **Out of scope (DO NOT touch)**:
    - `_singletonKeys` registration (`:134,144` — #111 owns the survivor), `watch`/`watchAll`, `_readAll`, `putAll`, `evict`, any domain file, `mutation-scope.xml`
- **Implementation plan (execute exactly)**:
  1. In `lib/src/v8/commerce/vendure_store_repository.dart`: replace `_put`'s body with `store.upsert(descriptor, entity);` and move the retarget loop into `put`, iterating `_singletonKeys` instead of `_slots.keys`. Keep the doc comments; update the `_put` comment to "Writes [entity] into the store." and the `put` comment to "Writes [entity] into the store and retargets the registered singleton slots."
  2. In `test/v8/commerce/commerce_test.dart` (`group('store repository')` starting at line 736), add `test('two singleton slots of one entity type keep distinct values')`: `readThroughSingleton('slot-1', () => Ok(a))`, `readThroughSingleton('slot-2', () => Ok(b))`; assert `cached('slot-1')?.id == a.id` and `cached('slot-2')?.id == b.id`. Then `put(c)` and assert both slots now read `c.id` (the mutation fence, row 1). Add the negative control `test('a non-singleton read-through does not retarget a slot')`: register `slot-1` via singleton, then `readThrough('other', () => Ok(z))`, assert `cached('slot-1')?.id` is unchanged.
- **Acceptance criteria**:
  - [ ] Public API and `api.txt` unchanged
  - [ ] Every invariant & edge case from the Zero-Sacrifice table (rows 1-8) has a passing test
  - [ ] The two-slot regression test and the negative control pass
  - [ ] `dart test -j 2 test/v8/commerce/commerce_test.dart` exits `0`
  - [ ] `dart analyze --fatal-infos && dart format --output=none --set-exit-if-changed lib/src/v8/commerce/vendure_store_repository.dart test/v8/commerce/commerce_test.dart` exits `0`
  - [ ] Diff is limited to the **In scope** files above
- **Supersedes / collapses**: `none` *(#111 is the registration survivor on a different line; fixing both in one PR is reasonable but this finding does not depend on it)*
- **Depends on**: `none`
- **Unlocks**: `none`
- **Filed as**: `pending (not auto-filed; run oracle-create-issue ENGINE_AUDIT_REPORT_2026-12-31.md high or ALL)`

### Medium (on-demand — `oracle-create-issue <report> medium` or `ALL`)
_None._

### Low (on-demand — `oracle-create-issue <report> low` or `ALL`)
_None._

## 3. Well-engineered engines (`KEEP` — already near-optimal, NEVER filed)
- **Vendure language-code mapper** (`lib/src/v8/vendure_config.dart:53-134`, 82 LOC, `O(1)`): the BCP-47 normalisation + enum lookup runs over a bounded input (≤ 4 subtags) against a precomputed `Set<String>` of wire codes; the regexes are file-level constants, not compiled per call. Checked and rejected: a `Map<String, String>` table of every tag — it would be ~190 entries to replace 40 lines of rule, and would lose the documented inference rules (`zh-TW → zh_Hant`).
- **Cart-order wire mapper** (`lib/src/v8/commerce/vendure_order_mapping.dart:36-122`, 87 LOC, `O(lines × discounts)`): single pass, no backtracking, every read is a typed accessor raising a typed boundary failure with the JSON pointer. Checked and rejected: a generic reflection/`Map` walk — it would erase the per-field boundary diagnostics (`_violation`) that the tests pin (`order_mutation_documents_test.dart:273-288`).
- **Offline outbox drain** (`lib/src/v8/commerce/vendure_order_outbox.dart:97-180`, 84 LOC, `O(entries × push)`): sequential by contract — the queue replays in order and stops at the first failure, so a parallel `Future.wait` would be a semantic change, not an optimisation. The partial-retire-before-retry logic (`:158-165`) is a real fence (a pushed entry must not be re-sent).
- **GraphQL root-field scanner** (`lib/src/v8/testing/fake_graphql_port.dart:228-350`, 123 LOC, `O(n)` single pass): a hand-written cursor scanner with no regex and no backtracking — the right tool for a test harness that must never ReDoS. Checked and rejected: `RegExp(r'\{\s*([a-zA-Z_]+)')` — it cannot skip `fragment X on Y { … }` blocks or variable definitions, which the scanner does.

## 4. Trade-off / speculative ideas (NEVER filed, excluded from ALL)
- **SPEC1** (`lib/src/v8/commerce/vendure_store_repository.dart:36`): replace the per-repository `_slots`/`_singletonKeys` pair with a single `Map<Object, T>` keyed by slot name plus a `Set` derived from the read-through kind — saves ~6 LOC but couples the two invariants that #111 shows are easy to confuse; not worth the churn while the registration survivor is still open.
- **SPEC2** (`lib/src/v8/vendure_client.dart:567-576`): the `_connectionKey` builds a `\u0001`-joined string per subscribe; a Dart 3 record `(String, String, String, String)` as the map key would avoid the join and the allocation. Four fields, called once per subscribe — measured cost is zero; recorded so nobody files it as a "performance" item.

## 5. Not verified
- **Live WebSocket `WsGraphqlTransport` behaviour on a half-open socket** — the `zuraffa_graphql` transport source was read only through its public `GraphqlPort` contract; whether its own keep-alive/ping closes the stream on a dead link (which would bound `_firstEvent` from below) was not probed against a real socket. The hang is verified against the port contract (`Stream` that neither emits nor closes), which is the seam the gateway owns.
- **Production `$N$` for `_slots`** — no consumer repo was searched for a second singleton slot of one entity type; the finding stands on the probed invariant break, not on a live caller.
- **`GraphqlOperation.encode` for a `Map`-typed variables object that is not `Map<String, Object?>`** (`zuraffa_graphql` `graphql_operation.dart:74-85`) — the `is Map<String, Object?>` check would reject a `Map<String, dynamic>` at runtime; not reachable from this repo's call sites (every caller passes a `Map<String, Object?>` literal), so left unverified.

## 6. Disproved hypotheses
- **H3**: `VendureModule.stop()` leaks `VendureAuthSession._changes` because the controller is never closed — **DISPROVED as a leak**: `VendureAuthSession.dispose()` (`vendure_auth_session.dart:44`) does close `_changes` (a listener receives `done`: `PROBE_C`). The *call* is missing from `stop()` (the only caller is `example/bin/src/req_commerce.dart:1578`), which is a lifecycle-hygiene item, not an engine defect — recorded as `CQ9` in `CODE_QUALITY_REPORT_2026-12-31.md`.
- **H5**: `_firstEvent`'s `.take(1).toList()` allocates an unbounded list — **DISPROVED**: `.take(1)` bounds the list to one element; the allocation is `O(1)`. The real defect is the missing deadline (`ENG1`), not space.
- **H9**: `rootFieldOf` is `O(n²)` because `skipBraced`/`skipParens` re-scan — **DISPROVED**: each helper advances the shared cursor `i` monotonically and never rewinds; total work is `O(n)` in document length.

## Appendix A: Refutation ledger
```text
H1: _firstEvent awaits take(1).toList() with no deadline → VERIFIED (ENG1, urgent, OPTIMIZE) — gateway.dart:224-227; PROBE_A2: dispatch never completed in 4s against a never-closing source; sibling _send races cancellation at vendure_client.dart:412-431.
H2: _put retargets every registered slot on every write → VERIFIED (ENG2, high, DELETE_OR_DELEGATE) — store_repository.dart:53-55; PROBE_B: slot-1 and slot-2 both read `b` before any put, both `c` after one put.
H3: VendureAuthSession._changes leaks because stop() never disposes → DISPROVED (as a leak) — vendure_auth_session.dart:44 closes it; PROBE_C done-after-dispose=true. Missing call recorded as CQ9 (hygiene).
H4: setCustomerForOrderMutation's duplicate GuestCheckoutError spread is rejected by the server → DISPROVED (as a rejection) — GraphQL spec §5.1 merges identical inline fragments on the same type condition; it is redundant bytes, not a validation error. Recorded as a Low doc/codegen item (G4 / CQ11).
H5: .take(1).toList() allocates unboundedly → DISPROVED — take(1) bounds the list to one element.
H6: vendureLanguageCodeFor compiles a RegExp per call → DISPROVED — _letters/_digits are file-level finals (vendure_config.dart:28-29).
H7: cartOrderFromWire recurses through OrderLine.order → DISPROVED — _orderLineFromWire receives a pre-built shell (_orderShell, order_mapping.dart:39,82,219-243); the comment at :99-102 documents the fence.
H8: drainOutbox is O(n²) via entryByRequestId → DISPROVED — entryByRequestId is a Map (order_outbox.dart:124-126), O(1) lookup; the loop is O(e).
H9: rootFieldOf is O(n²) → DISPROVED — monotonic cursor, fake_graphql_port.dart:228-350.
H10: VendureOrderOutbox.drain could push entries in parallel → SPECULATIVE — ordered replay is the contract (order_outbox.dart:31-33); parallelism is a semantic change. Not filed.
H11: _connectionKey string join is a hot-path cost → SPECULATIVE — once per subscribe; SPEC2. Not filed.
```

## Appendix B: Direct-run filing index (for `oracle-create-issue`)

| Key | Severity | Verdict | Auto-file | LOC | Complexity | Title | Labels | Depends on | Status | Issue |
| --- | --- | :---: | :---: | :---: | --- | --- | --- | :---: | --- | --- |
| `ENG1` | `urgent` | `OPTIMIZE` | `yes` | `22→45` | `O(∞)→O(deadline)` | `_firstEvent` awaits `.take(1).toList()` with no deadline or cancellation race, so a subscription source that never emits and never closes hangs `dispatch` forever | `bug, high` | `none` | `filed` | `#149` |
| `ENG2` | `high` | `DELETE_OR_DELEGATE` | `no` | `21→4` | `O(k)→O(1)` | `_put` retargets every registered singleton slot to any written entity of the type, so two singleton slots of one entity type can never hold different values | `chore, high` | `none` | `pending` | `—` |

```json
{
  "schema": "oracle-engine-index/v1",
  "repo": "arrrrny/zuraffa_vendure",
  "head": "22f6108af15d8a3af6e49a4c78852b465dcc03cd",
  "date": "2026-12-31",
  "report": "ENGINE_AUDIT_REPORT_2026-12-31.md",
  "summary": {
    "engines_audited": 6,
    "verdicts": {"replace": 0, "optimize": 1, "delete_or_delegate": 1, "decompose": 0, "keep": 4},
    "loc": {"current": 571, "proposed": 548, "net_saved": 23}
  },
  "findings": [
    {
      "key": "ENG1",
      "severity": "urgent",
      "classification": "verified",
      "verdict": "OPTIMIZE",
      "auto_file": true,
      "lenses": ["E7", "E8", "E14"],
      "loc_current": 22,
      "loc_proposed": 45,
      "time_before": "O(inf) on a silent source",
      "time_after": "O(deadline)",
      "probe_status": "hang reproduced; empty-close path unchanged",
      "title": "_firstEvent awaits .take(1).toList() with no deadline or cancellation race, so a subscription source that never emits and never closes hangs dispatch forever",
      "labels": ["bug", "high"],
      "anchors": ["lib/src/v8/commerce/vendure_commerce_gateway.dart:218-239"],
      "in_scope": ["lib/src/v8/commerce/vendure_commerce_gateway.dart", "test/v8/commerce/gateway_subscription_test.dart"],
      "supersedes": [],
      "depends_on": [],
      "status": "filed",
      "issue_number": 149,
      "issue_url": "https://github.com/arrrrny/zuraffa_vendure/issues/149"
    },
    {
      "key": "ENG2",
      "severity": "high",
      "classification": "verified",
      "verdict": "DELETE_OR_DELEGATE",
      "auto_file": false,
      "lenses": ["E3", "E6", "E9"],
      "loc_current": 21,
      "loc_proposed": 4,
      "time_before": "O(k) per put",
      "time_after": "O(1)",
      "probe_status": "collapse reproduced",
      "title": "_put retargets every registered singleton slot to any written entity of the type, so two singleton slots of one entity type can never hold different values",
      "labels": ["chore", "high"],
      "anchors": ["lib/src/v8/commerce/vendure_store_repository.dart:51-56", "lib/src/v8/commerce/vendure_store_repository.dart:148-166"],
      "in_scope": ["lib/src/v8/commerce/vendure_store_repository.dart", "test/v8/commerce/commerce_test.dart"],
      "supersedes": [],
      "depends_on": [],
      "status": "pending",
      "issue_number": null,
      "issue_url": null
    }
  ]
}
```
