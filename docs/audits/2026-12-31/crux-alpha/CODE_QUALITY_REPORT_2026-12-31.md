# Code Quality Audit Report — `arrrrny/zuraffa_vendure` (hand-written Dart surface) @ `22f6108`

- **Repo / HEAD**: `arrrrny/zuraffa_vendure` @ `22f6108af15d8a3af6e49a4c78852b465dcc03cd` (base `master`)
- **Date**: 2026-12-31 · **Flavor / Layout**: Pure Dart SDK (no Flutter) · single package + `example/` path package
- **Mode**: `oracle-whole` (reuses Step 0/1 reads, pins and Phase-2b gates)
- **Inventory**: primary read **39/39 `lib/src/v8` core files + all 23 tests + harness + tool/scripts**; the 301 domain declaration shells were covered by a parallel slice agent and targeted reads. **Effective LOC = 23,641** non-generated `lib/**.dart` (`eKLOC 23.641`, size factor **S = 2.107**). Generated `*.zorphy.dart`/`*.g.dart` (272 files, 622,633 lines) excluded.
- **Dependency pins**: Dart 3.14.0 · `zuraffa_core 8.0.0-dev.73` fresh / dev.72 train · `zuraffa_graphql dev.72` · `zuraffa_codegen dev.72` · `zorphy(_annotation) 3.11.8` · `lints 6.0.0`.
- **Excluded open issues**: #74, #100, #106–#145 (Phase-0 snapshot), concurrent #149, this run's #148/#150.
- **Scoring schema**: `oracle-cq-score/v1` — computed by the canonical Python calculator (`score.json`), **blind, before opening any prior `CODE_QUALITY_REPORT_*.md`** (none exists in-tree; PR #146 carries oracle reports only).
- **Issue policy**: only `real-defect` entries score; **Urgent** auto-files (here the urgent gate is the same root cause as oracle G1 → **#148**, already filed); High/Medium/Low stay `pending` and are owned by the cited open issues.

> **Score: raw 75.8 → capped 74.0 (`C`)** because an Urgent base-red gate exists. The cap is a gate signal, not a quality collapse: SOLID is **93.2 (A)** and DRY **88.6 (B+)**; the TDD pillar (**51.8 F**) carries the base-red telemetry (−18 test, −5 uncertified HEAD) plus the mask-heavy test findings, and Architecture is **76.9 C+** (api golden drift −6 + lifecycle/cast findings). Removing the urgent gate lifts the score to **84.2**; landing the already-open High issues lifts it to **93.6**.

## 1. Executive scorecard & projected trajectory

### Pillar scores (`eKLOC 23.641`, `S 2.107`)

| Pillar (weight) | Score | Grade | Defect pen. | Gate pen. | U | H | M | L | Summary |
| --- | ---: | :---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| SOLID L1–L5 (25%) | 93.2 | A | −6.79 | 0 | 0 | 1 | 1 | 0 | Strong SRP in domains; one 702-LOC client god-class and the operation-name collision. |
| DRY L6–L8 (20%) | 88.6 | B+ | −11.44 | 0 | 0 | 1 | 1 | 1 | Duplicated `_Wire`/`_decodeNullable` and three error vocabularies; stale docs/pins. |
| TDD L9–L13 (30%) | 51.8 | F | −25.18 | −23.0 | 1* | 6 | 6 | 1 | Base-red gate + uncertified HEAD telemetry; many full-mock masks; 0 skips, strong cart/auth tests. |
| Architecture L14–L18 (25%) | 76.9 | C+ | −17.09 | −6.0 | 1* | 1 | 6 | 1 | api golden drift; cast/lifecycle/subscription defects; clean layering and 0 prod ignores/dynamic. |
| **Overall** | **74.0** (raw **75.8**) | **C** | — | — | **2** | **9** | **14** | **3** | Capped at 74 by the Urgent base-red (#148). |

\* The two Urgent CQ entries (CQ1 test gate, CQ2 golden) are the same root cause and are flagged `score_in_telemetry: true` so they trigger the cap without being double-subtracted as defect counts.

### Projected score after fixes (deterministic)

| Milestone | SOLID | DRY | TDD | Arch | Overall (raw) | Δ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| **Current** | 93.2 | 88.6 | 51.8 | 76.9 | **74.0** (75.8) | — |
| After Urgent (#148) | 93.2 | 88.6 | 74.8 | 82.9 | **84.2** (84.2) | +10.2 |
| After Urgent + High (#107–#136 set) | 97.8 | 93.2 | 92.4 | 91.2 | **93.6** | +19.6 |
| After + Medium (#111–#126, #134/#135, …) | 100.0 | 98.8 | 99.3 | 99.3 | **99.4** | +25.4 |
| After ALL (incl. Low + telemetry cleared) | 100.0 | 100.0 | 100.0 | 100.0 | **100.0 A+** | +26.0 |

*Solo overall Δ is 0.0 for non-urgent findings while the Urgent cap is active; their raw/pillar contribution is the defect-penalty column above and becomes visible after #148 lands.*

### Strengths (proven)

- **Strict analysis enabled and green**: `strict-casts`, `strict-inference`, `strict-raw-types` (`analysis_options.yaml:16-18`), `lints/recommended`, plus `unawaited_futures`/`cancel_subscriptions`; `dart analyze --fatal-infos` → No issues.
- **Zero `dynamic` and zero `// ignore:` in production**; only 5 typed `as Type` casts and 3 `late` declarations in 23.6K LOC.
- **Clean layering**: commerce → gateway → `GraphqlPort`; no `dart:io`/Flutter in domain/commerce; the only HTTP dependency is the client composition root.
- **Immutability discipline**: requests/errors/responses are `@immutable` with `copyWith`; entities use zorphy `fromTrusted` shells; no global mutable singleton (module/client are instance-scoped).
- **Async hygiene**: subscriptions use controllers with `onCancel` detach; the one listener-leak defect (#134) is the exception, not the pattern.

### Systemic weaknesses

- **Mask-heavy tests** (CQ4–CQ9): green tests seed full entities where the document selects a lean shape, so decoder defects ship (#127–#131).
- **Duplicated boundary helpers** (CQ11/CQ13/CQ14): the same wire/error rules copied across siblings and already drifting.
- **Dev-train dependency policy contradiction** (CQ24/#122/#148): exact-pin comments over caret constraints with no committed lock.

### Top 3 moves

1. **Land #148** (dev.73 alignment) — clears the cap and the −23 gate penalty (**+10.2**).
2. **Land the decoder-mask High set #127–#131 + #120** — replaces full-mock tests with document-exact wires (largest TDD pillar recovery).
3. **Land #121 + #122** (shared `_Wire` + single error table) — removes the DRY duplication and the three-way classifier drift.

## 2. Verified real defects (issue-eligible)

### Urgent (auto-filed)

#### CQ1. Clean-checkout `dart test` is red on the freshly resolved dev.73 kernel — Urgent · `tdd` L9/L13 · `score_in_telemetry` — **Filed as #148**
- **Location**: `test/v8/vendure_client_test.dart:628-643`; root cause `zuraffa_core dev.73 zfa_middleware.dart:112-114`; gate log `+187 -2`.
- **Diagnosis**: base-red on a clean resolve; the #90 test pins Error propagation that the new kernel boundary intentionally normalizes.
- **Fix / acceptance**: the exact blueprint is **#148** (adopt dev.73, regenerate golden, reconcile the one test). `dart test -j 2` + `api_summary --check` exit 0.

#### CQ2. `api.txt` golden drifts under the fresh dev.73 resolve — Urgent · `architecture` L18 · `score_in_telemetry` — **Filed as #148**
- **Location**: `api.txt:45845-45849` (`ZfaWatch` moved to `zfa_watch.dart`).
- **Fix**: `dart run zuraffa_ci:api_summary --write` as part of #148; never hand-edit `api.txt`.

### High (pending — canonical open issues carry the worker specs)

| CQ | Pillar/Lens | Location | Defect | Canonical issue |
| --- | --- | --- | --- | --- |
| CQ3 | arch L17 | `vendure_client.dart:491,496`, `vendure_exchange.dart:70` | Unguarded `errors`/`path`/`code` casts + first-error-only classification | #112/#132 |
| CQ4 | tdd L11 | `commerce_domains_test.dart:196,227,322`, `commerce_test.dart:395` | Full-order mocks mask `Order.fromWire` detail/history decode | #128 |
| CQ5 | tdd L11 | `catalog_summary_test.dart:179`, `commerce_domains_test.dart:173` | Full product/facet mocks mask detail decoders | #129 |
| CQ6 | tdd L11 | `commerce_domains_test.dart:271,291,322,391` | Full customer/address/country wires mask fragment-shape decoders | #130 |
| CQ7 | tdd L11 | `vendure_order.dart:63-80`; no quote tests | Quote methods decode full entities; zero direct tests | #108/#131 |
| CQ8 | tdd L11 | `commerce_domains_test.dart:30,41-43`; `customer_auth_documents.dart:225` | resetPassword fictional typename + unknown spread + missing permissions | #107/#127 |
| CQ9 | tdd L11 | `in_memory_vendure_server.dart:47-52` | Unseeded root `null` is a false empty-success | #120 |
| CQ10 | arch L16 | `vendure_module.dart:147-160,138-141` | `stop()` can throw and skips HTTP-client release when dispose throws | #133 |
| CQ11 | dry L6 | `vendure_commerce_decode.dart:53-141`, `vendure_client.dart:346-360`, `vendure_session_interceptor.dart:162-164` | Three drifting copies of the error vocabulary/classification | #122/#132 |
| CQ12 | solid L1 | `vendure_client.dart` (702 LOC) | God class: HTTP send + cancellation race + envelope parse + error map + WS pool + params | #74 |

### Medium (pending)

| CQ | Pillar/Lens | Location | Defect | Issue |
| --- | --- | --- | --- | --- |
| CQ13 | dry L7 | `vendure_order_mapping.dart:302-400` ↔ `vendure_catalog_mapping.dart:130-227` | Duplicated `_Wire` readers drifting in member sets | #121 |
| CQ14 | dry L6 | `vendure_order.dart:353-371` ↔ `vendure_customer.dart` `_decodeNullable` | Duplicated nullable-root decoder | #121 |
| CQ15 | arch L16 | `vendure_client.dart:424-430` | Per-request `onCancel.then` closure never detached | #134 |
| CQ16 | arch L16 | `vendure_client.dart:202,632-656` | Factory count before listen; single-port state survives dispose | #135 |
| CQ17 | arch L16 | `vendure_order_outbox.dart:127-179` | No dead-letter; permanent unknown op blocks in-order batch (behavior test-pinned) | engine SPEC1 (this report) |
| CQ18 | tdd L9 | `example/bin/src/req_commerce.dart:789,1837,2173`; `req_domain_ops.dart` | Example drift probes assert pre-fix bugs; example not in CI | #140/#141/#145/#142 |
| CQ19 | tdd L12 | `mutation-scope.xml`; `vendure_store_repository.dart:144` | Surviving mutant; 9-file scope vs 343 primary files | #111 |
| CQ20 | tdd L10 | `entity_operation_descriptor_test.dart:87` | Parse/contains-only document tests; no SDL conformance gate | #118/#144 |
| CQ21 | solid L2 | `vendure_commerce_intent.dart:168` | `GraphqlOperation` name collision with the transport type; 4 `hide` | #115/#137 |
| CQ22 | arch L14 | `lib/vendure.dart` → `domain/entities/exports.dart` | Admin plugin vocabulary exported through the shop barrel | #124 |
| CQ23 | tdd L13 | `commerce_test.dart:737`; client params/pooled tests | Missing post-cancel event, `watchAll`, `watchAsStream` dedup, params fallback, `PooledSubscriptionPort.execute` | #126 |
| CQ24 | dry L8 | `README.md:64-78`; `pubspec.yaml:21-24,35-38`; docs | README sample uses nonexistent API; exact-pin comments over carets; stale docs | **#150** + #122/#143/#119 |
| CQ25 | arch L15 | `vendure_client_test.dart` 1002, `commerce_test.dart` 958, `req_commerce.dart` 2827, `req_domain_ops.dart` 2157 | Test/example monoliths over the 600-LOC ceiling | #74 |

### Low (pending)

| CQ | Pillar/Lens | Location | Defect | Issue |
| --- | --- | --- | --- | --- |
| CQ26 | dry L8 | `vendure_commerce_decode.dart:68,78,79` | Three phantom error typenames absent from SDL | #122 |
| CQ27 | arch L18 | `tool/check_coverage.dart` (commerce aggregate) | 660-LOC testing harness folded into the commerce 80% ratio | #126 |
| CQ28 | tdd L11 | `commerce_domains_test.dart:227`; union regression tests | Id-only / `isNotNull` assertions on 10 mutations and union roots | this report (test hardening) |
| CQ29 | dry L8 | `coverage-floor.txt:3-5`, `ci.yaml:6-9`, `scripts/local_ci.sh` | Stale floor header commit/Dart, timeout rationale, `zuraffa_ci ^1.4.0` default | #119/#126 |

## 3. Advisory notes (0 pts, never filed)

- **ADV1** (`vendure_store_repository.dart:51-56`, SOLID/encapsulation): `_put` retargets every slot; safe today because each repository owns one singleton key, but a second slot would make a keyed write cross-retarget. Revisit when a second singleton is added.
- **ADV2** (`vendure_config.dart:207-222`): `endpointFor` appends `languageCode` to the query string even for the admin endpoint; Vendure ignores unknown query params, so harmless today — gate on shop endpoint if admin calls ever break.
- **ADV3** (import graph): 13 cycles exist among generated-adjacent entity shells; legal Dart and schema-inherent; not a v8 layering cycle.
- **ADV4** (`vendure_auth_session.dart:18-44`): broadcast `changes` has no replay; new listeners read `token` directly, so this is intentional.

## 4. Not verified

- A prior `CODE_QUALITY_REPORT_*.md` baseline (none in tree; PR #146 is oracle-only) — §1b omitted (first CQ report).
- Live `dart pub outdated` upgrade chore beyond the dev.73 resolution (the dependency-bump chore is already represented by #122/#106).

## 5. Disproved hypotheses

- "Strict analyzer flags the generated tree" — false: analysis excludes nothing problematic and reports 0 issues.
- "The 702-LOC client is multiple unrelated responsibilities" — partially: it is one transport/port implementation; the WS pooling is the only separable axis (already isolated behind `_PooledSubscription`/`PooledSubscriptionPort`), so CQ12 is a size/SRP watch item, not a god-object rewrite.
- "Tests rely on real network/time" — false: 0 `Future.delayed`, 0 `DateTime.now`, MockClient/loopback `HttpServer` with ephemeral ports only.

## 6. Metrics & validation run

### Gate & telemetry

| Check | Pillar | Result | Penalty | Linked |
| --- | --- | --- | ---: | --- |
| `dart test -j 2` (fresh dev.73) | tdd | **fail** `+187 -2` | −18.0 | CQ1/#148 |
| HEAD CI certification | tdd | only run cancelled; last success parent `7bc29e5` | −5.0 | CQ1 |
| `api_summary --check` | arch | **fail** (golden drift) | −6.0 | CQ2/#148 |
| `dart analyze --fatal-infos` | arch | pass | 0 | — |
| `dart format --set-exit-if-changed` | arch | pass | 0 | — |
| Strict modes casts/inference/raw | arch | 3/3 | 0 | — |
| Untracked `dependency_overrides` | arch | none in audit clone | 0 | — |
| Mirrored test pairing | tdd | 0/335 paths, but feature layout + no pairing script/baseline → penalty not applied | 0 | — |
| Coverage vs floor | tdd | **58.22% measured ≥ 57.81 floor** (dev.72 run) | 0 | — |

### Structural metrics

- Effective LOC: **23,641** (`eKLOC 23.641`, S 2.107). Files >600 LOC (hand-written lib): **1** (`vendure_client.dart` 702). Tests >600: `vendure_client_test.dart` 1002, `commerce_test.dart` 958, `vendure_module_test.dart` 602. Example monoliths: `req_commerce.dart` 2827, `req_domain_ops.dart` 2157, `reqs_runtime.dart` 621.
- Prod `// ignore:` **0** · `dynamic` **0** · typed `as` casts **5** · `late` **3** · TODO/FIXME **0** · prod `WORKAROUND(` markers **0** (all 12 markers are in `example/`).
- `.workarounds/`: 5 slugs + README; 4 strands stale pending #140/#141/#145, 1 (`json-scalar-object-mock`) still genuinely required.
- Import cycles: 13, all generated-entity relation cycles; **0** v8 runtime cycles.
- Tree status: audit clone clean of tracked edits (only gitignored `.dart_tool/`, `pubspec.lock`, `coverage/`).

## Appendix A: refutation ledger

```text
H1 Base-red is a code-quality regression → DISPROVED (dependency drift; #148).
H2 Client is an unfocused god class → PARTIAL (one port impl; WS axis isolated) → CQ12 medium/high watch.
H3 Tests are network/time dependent → DISPROVED (MockClient, ephemeral loopback, virtual clock).
H4 Mirrored-pairing 0% is a TDD violation → NOT APPLIED as penalty (repo uses feature layout; no check_test_pairing/baseline law); recorded as CQ20/TDD pairing observation.
H5 Coverage floor is failing → DISPROVED (58.22 ≥ 57.81).
H6 Admin barrel export is accidental → VERIFIED design debt (#124), not a bug.
H7 _Wire copies have already diverged → VERIFIED (#121c) → CQ13.
```

## Appendix B: index (machine JSON is `score.json`; findings list mirrors `cq_input.json`)

| Key | Sev | Pillar | Lens | Auto | Status | Issue |
| --- | --- | --- | --- | :---: | --- | --- |
| CQ1 | urgent | tdd | L9/L13 | yes | filed | #148 |
| CQ2 | urgent | arch | L18 | yes | filed | #148 |
| CQ3–CQ12 | high | mixed | L17/L11/L16/L6/L1 | no | pending (canonical issues open) | #112/#132, #128–#133, #122, #74 |
| CQ13–CQ25 | medium | mixed | L7/L6/L16/L9/L12/L10/L2/L14/L13/L8/L15 | no | pending | #121, #134, #135, #140–#145, #111, #118, #115, #137, #124, #126, #150, #119 |
| CQ26–CQ29 | low | dry/arch/tdd | L8/L18/L11 | no | pending | #122, #126, this report, #119 |
