# SWOT Analysis — `arrrrny/zuraffa_vendure` @ `22f6108`

- **Audit date**: 2026-12-31 · **HEAD**: `22f6108af15d8a3af6e49a4c78852b465dcc03cd` (master)
- **Inventory proof** (`git ls-files | wc -l`): **812 tracked files**; **647 Dart** (272 generated / 375 hand-written). Hand-written `lib/` **343 files / 23,641 LOC**; tests **23 / 5,323 LOC / 186 cases**; example **6 / 6,534 LOC**; tool **3 / 418 LOC**.
- **Dependency pins**: `zuraffa_core 8.0.0-dev.73` (fresh resolve; dev.72 is the declared train), `zuraffa_graphql dev.72`, `zuraffa_codegen dev.72`, `zorphy(_annotation) 3.11.8`, `zuraffa_ci 1.5.14`, `zuraffa_mutation_gate 0.20.2`, Dart 3.14.0.
- **Last completed CI on master**: success `7bc29e5` (2026-12-30 14:20Z); HEAD `22f6108`'s only run (2026-12-31 06:29Z) was **cancelled**; dev.73 published 15:44Z.
- **Sibling reports**: [ORACLE_AUDIT_REPORT_2026-12-31.md](ORACLE_AUDIT_REPORT_2026-12-31.md) · [CODE_QUALITY_REPORT_2026-12-31.md](CODE_QUALITY_REPORT_2026-12-31.md) (**74.0/100 C**, raw 75.8) · [ENGINE_AUDIT_REPORT_2026-12-31.md](ENGINE_AUDIT_REPORT_2026-12-31.md) (8 engines, 6 KEEP / 2 covered OPTIMIZE) · [TDD_AUDIT_REPORT_2026-12-31.md](TDD_AUDIT_REPORT_2026-12-31.md) (**74.0/100 C**, raw 82.9).
- **Concurrent run note**: a second oracle-whole run operated in the live checkout during this audit and filed **#149**; this run filed **#148**, **#150** and upstream **arrrrny/zorphy#1719**. No duplicate issues were opened against the 39-issue Phase-0 snapshot.

## Strengths (S)

1. **Coherent v8 architecture with one network seam.** `VendureClient` (GraphqlPort) → `VendureCommerceGateway` (breaker/idempotency/recorder) → single-use-case classes → typed `Result`; no static state, instance-scoped channels/markets (`vendure_client.dart`, `vendure_commerce_gateway.dart`).
2. **Strong static hygiene.** `strict-casts/inference/raw-types` + recommended lints + `unawaited_futures`/`cancel_subscriptions`; `dart analyze --fatal-infos` clean; **0 `dynamic`, 0 prod `// ignore:`, 0 TODO** in 23.6K LOC.
3. **Deterministic, fast tests.** 186 cases / 530 expectations, **0 skips, 0 `DateTime.now()`, 0 `Future.delayed`, 0 temp leaks**, virtual clock and ephemeral loopback ports; concurrency-safe at `-j 2`.
4. **Genuinely strong document/mapper tests on the cart path** (`order_mutation_documents_test.dart`: fragment inclusion, forbidden full-graph spreads, complexity budget, ~25 field assertions) and a document-exact search test (`search_boundary_test.dart`).
5. **Offline-first core with a real outbox.** Idempotency-keyed cumulative entries, two-phase retire-before-retry accounting, virtual-clock backoff, and tests for partial drain, digest identity and retry stamps (`vendure_order_outbox.dart`, `commerce_test.dart:820-925`).
6. **Correct money and locale primitives.** Minor-unit `ZfaMoney` bridge rejecting fractional input (`vendure_money.dart`); a well-tested BCP-47→Vendure `LanguageCode` resolver (`vendure_config.dart:53-134`, 6 tests).
7. **Fail-closed coverage gates that actually pass.** lib 58.22% ≥ 57.81 floor; commerce 87.6% ≥ 80; the floor/commerce tools fail on missing/empty lcov.
8. **Generated/hand-written boundary is respected.** No hand edits to `*.zorphy.dart`; regeneration is scripted (`tool/generate_shop_api.dart` + build_runner) and the API golden is enforced.

## Weaknesses (W)

1. **Dependency-train fragility (the headline).** Caret constraints over fast-moving `8.0.0-dev.N` kernels with an ignored lockfile let a same-day kernel release redden a fresh checkout; HEAD was never CI-certified (#148; #122 pin-policy).
2. **Lean-document vs full-entity decode mismatch.** Detail reads still call strict `Entity.fromWire` on fragment selections, guaranteeing `BoundaryErr` on real servers for order/product/customer/quote/auth flows — masked by full-entity mocks (#107/#108/#127–#131, epic #123).
3. **Mask-heavy tests.** Many green tests seed the buggy/full shape or assert id-only/`isNotNull`, so they cannot catch the decoder defects; the fake server's unseeded-null behavior adds a false pass (#120; TDD2–TDD7).
4. **Three drifting error classifications** and duplicated `_Wire`/`_decodeNullable` helpers (#121/#122/#132; CQ11/CQ13/CQ14).
5. **Lifecycle/resource defects in the client/module**: cancellation listener leak (#134), subscription count/reset (#135), throwing `stop()` + HTTP-client leak (#133), malformed-envelope casts (#112/#132), 5xx misclassified offline (#114), drain miscounts error-union rejections (#113).
6. **The self-verifying example is red and outside CI**, with stale drift probes asserting pre-fix bugs (#140/#141/#145/#142); its runner aborts all REQs at the first throw.
7. **Mutation gate pressure is narrow and currently red** (9/343 files; one survivor #111; nightly failures untracked until #125).
8. **Public-surface hygiene**: admin plugin vocabulary in the shop barrel (#124), the `GraphqlOperation` name collision (#115/#137), 51/60 descriptor registration (#116), and a README sample that does not compile (#150).
9. **Generated enum wire gap for Dart-keyword members** (`as$`/`is$`) — owned upstream (zorphy#1719).

## Opportunities (O)

1. **Land #148 then the decoder-mapper wave (#127–#131, #120)** — clears the urgent cap and the largest anti-mask cluster; projected TDD 74→92 and CQ 74→94.
2. **Execute epic #123 (selection DTOs)** — replaces `fromTrusted` shells and hand mappers with generated per-document DTOs, deleting the shell/`_Wire` duplication and the masks in one architectural move (depends on #118/#108).
3. **Add the document↔SDL conformance gate (#118/#144)** — one test file prevents the entire unknown-type/field class (it already would have caught #107 and the `taxRates.rate` drift).
4. **Harden the dependency contract** — exact-pin the dev train or commit a lockfile/CI cache keyed to it (#122), and add the nightly mutation auto-issue (#125); consider a "fresh-resolve" CI job that deletes the lock to catch dev drift before it reaches master.
5. **Unify the error table and wire reader (#121/#122)** — ~120 LOC deletion and one behavior matrix (fleet behavior-contract rule).
6. **Bring the example into CI (#142) after the three reverts (#140/#141/#145)** — turns the runnable example into a second, end-to-end gate.
7. **Upstream zorphy wire-aware enum codecs (zorphy#1719)** — fixes the keyword-locale class for every consumer, then regenerate.

## Threats (T)

1. **Silent master redness from dev-kernel drift** — realized today (#148); without a fresh-resolve gate and completed HEAD CI, more kernel changes (the dev.73 `on Object` boundary already invalidated one pinned test) will land between runs.
2. **Real-server incompatibility hidden by mocks** — the open #127–#131 set means the SDK's headline commerce flows can fail against a real Vendure while CI is green; this is the largest adoption/reputation risk.
3. **Offline queue data-loss semantics** — #113 retires server-rejected edits as pushed (silent cart-edit loss); #114 re-queues deterministic 5xx forever; together they can lose or endlessly replay user cart mutations.
4. **Nightly mutation gate red for 8+ nights without a tracked issue** (#111/#125) — the gate's signal is being ignored; survivors are untested branches in the offline/cache core.
5. **Concurrent audit/issue duplication** — two oracle runs operated simultaneously this session; the body-level pre-create dedup and #149 fold-in mitigated it, but parallel runs remain a process risk (the skill's stop-sign protocol is the control).
6. **Generated/hand-written drift** — the hand-split operation part directories cannot be reproduced by the flat generator (#106/EX11); regeneration could orphan parts or reintroduce drift.

## Gap → issue index

| Key | Source | Sev | Finding (one line) | Mask / evidence | Home |
| --- | --- | --- | --- | --- | --- |
| G1/CQ1/CQ2/TDD1 | oracle+CQ+TDD | High/Urgent | Fresh resolve dev.73 base-red (golden + Error test) | gate logs `+187 -2`, api hunk | **#148** |
| G2/CQ24 | oracle | Med | README sample uses nonexistent `client.query/mutate(parse:)` | test-private helper only | **#150** |
| G3 | oracle | Med | Keyword enum `as$`/`is$` name-based codec break | 51 call sites; emitter pinned | **zorphy#1719** |
| G4 | oracle | Med | `_firstEvent` no deadline/cancel race | gateway:224-227 | **#149** (concurrent run) |
| G5 | oracle | High | resetPassword schema/decoder + permissions | fictional typename test | #107/#127 |
| G6 | oracle | High | Shipping/payment quote full-entity decode | zero quote tests | #108/#131 |
| G7 | oracle | High | Logout leaves identity slots | token-only assertion | #110 |
| G8/TDD6 | oracle/TDD | Med | Mutation survivor refreshThroughSingleton | nightly red | #111 |
| G9/CQ3/TDD? | oracle/CQ | High | Malformed envelope casts + first-error code | K8 only | #112/#132 |
| G10 | oracle | High | Drain counts error-union rejection pushed | success-only drain test | #113 |
| G11 | oracle | Med | 5xx queued as offline | no HTTP commerce test | #114 |
| G12/CQ21 | oracle/CQ | Med | GraphqlOperation name collision | 4 `hide` | #115/#137 |
| G13 | oracle | Med | Descriptors 51/60 | hand-copied test set | #116 |
| G14/CQ? | oracle | Med | Substring var match + empty currency/apiKey | C3/C4 only | #117/#136 |
| G15/TDD10 | oracle/TDD | Med | No SDL conformance gate | parse-only descriptor test | #118/#144 |
| G16 | oracle | Low | Stale v7 spec/.zfa.json/local_ci pin | dead config | #119 |
| G17/TDD5 | oracle/TDD | High | Unseeded fake root null false-pass | no seedNull | #120 |
| G18/CQ13/14/26 | oracle/CQ | Med | Duplicated helpers + lenient fallbacks + phantom typenames | sibling drift | #121 |
| G19/CQ11/24 | oracle/CQ | Med | Pin policy + docs + phantom codes + gate bump | caret-over-exact comment | #122 |
| G20 | oracle | High(epic) | Lean selections shelled onto full entities | shell fills pinned | #123 |
| G21/CQ22 | oracle/CQ | Med | Admin vocabulary in shop barrel | api.txt bloat | #124 |
| G22 | oracle | Med | Nightly mutation failure auto-issue absent | workflow permissions read-only | #125 |
| G23/CQ23/TDD8/17 | oracle/CQ/TDD | Med | Reactive/coverage gaps; floor 57.81 | missing watch/params tests | #126 |
| G24/TDD2 | oracle/TDD | High | Order detail document-shape mapper | full-order mock | #128 |
| G25/TDD3 | oracle/TDD | High | Product/facet detail mappers | full mocks | #129 |
| G26/TDD? | oracle/TDD | High | Customer/address/country/history mappers | full wires | #130 |
| G27/CQ10 | oracle/CQ | High | stop() throws + leaks HTTP client | M3 normal-close only | #133 |
| G28/CQ15 | oracle/CQ | Med | Cancellation listener leak | K10 fast-path only | #134 |
| G29/CQ16 | oracle/CQ | Med | Subscription count-on-listen + dispose reset | counts after listen | #135 |
| G30/CQ18 | oracle/CQ | High | Stale #96 example probes | example red REQ-08 | #140 |
| G31/CQ18 | oracle/CQ | High | Stale #1983 union example probes | example red REQ-12 | #141 |
| G32/TDD12 | oracle/TDD | Med | Example not in CI; no REQ isolation | ci.yaml no example | #142 |
| G33/CQ29 | oracle/CQ | Low | Stale architecture docs | extract_api phantom | #143 |
| G34/CQ18 | oracle/CQ | High | Stale #94/#95 example probes | example red REQ-05 | #145 |
| G35/CQ12/25 | oracle/CQ | Med | >600-LOC files (client/tests/example) | wc -l | #74 |
| G36 | oracle | Low | Codegen src imports + exact-pin drift | 5+3 src imports | #106 |
| ENG1 | engine | Low | Unify error classifier table | 3 copies | covered CQ11/#122/#132 |
| ENG2 | engine | Med | Merge duplicated `_Wire` readers | 2 copies | covered CQ13/#121 |
| SPEC1 | engine | Low | Outbox dead-letter after N attempts | no-drop contract pinned | not filed (roadmap) |
| TDD7/9/13/14/15/16 | TDD | Low-Med | Id-only assertions, custom.mutate gap, harness tests, union value asserts, fallback controls, CWD test | test-slice §4 | pending in TDD report |

**Completion audit**: every verified oracle gap maps to an open issue (#74/#100/#106–#145), a new issue (#148/#150), the concurrent canonical #149, an upstream kernel issue (zorphy#1719), a cross-report covered reference (ENG1/ENG2 → CQ11/CQ13), or an explicit `not filed` rationale (SPEC1 deliberate no-drop contract; TDD hardening items pending per the urgent-only auto-file policy). No verified gap is left without a home or a stated reason.
