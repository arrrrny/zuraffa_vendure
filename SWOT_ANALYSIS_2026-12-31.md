# SWOT Analysis — arrrrrny/zuraffa_vendure @ 22f6108

- **Repo / HEAD**: `arrrrny/zuraffa_vendure` @ `22f6108af15d8a3af6e49a4c78852b465dcc03cd` (`master`)
- **Audit date**: `2026-12-31` (oracle-whole run; label `oracle-whole`; snapshot `2026-12-31T18:43:07Z`)
- **Scope inventory** (`find . -type f -not -path './.git/*' -not -path '*/.dart_tool/*' -not -path './build/*' | wc -l`): `792` files — 343 non-generated production `*.dart` (`23,641` LOC, of which 33 files / ≈5.5K LOC are hand-written `lib/src/v8`), 23 test files (`5,323` LOC), the rest generated `*.zorphy.dart`/`*_operation.dart`, speckit extensions and example app
- **Dependency pins** (fresh resolve, lock deleted per the stale-resolve trap): `dart@3.14.0`, `zuraffa_core@8.0.0-dev.73`, `zuraffa_graphql@8.0.0-dev.72`, `zuraffa_codegen@8.0.0-dev.72`, `zorphy@3.11.8`, `http@1.7.0`
- **Last completed CI run on `master`**: `success` @ `7bc29e5` (`2026-12-30T14:20:23Z`, `CI` workflow). HEAD `22f6108`'s only `CI` run was `cancelled`; the nightly `Mutation gate` is `failure` every night Dec 22–31.
- **Companion reports**: `ORACLE_AUDIT_REPORT_2026-12-31.md` · `CODE_QUALITY_REPORT_2026-12-31.md` (**`74.0/100 (C)`**, raw `87.0`) · `ENGINE_AUDIT_REPORT_2026-12-31.md` (`6` engines, `-23 LOC`) · `TDD_AUDIT_REPORT_2026-12-31.md` (**`74.0/100 (C)`**, raw `87.3`)

## Strengths (S)

- **Strict analysis is fully on** — `analysis_options.yaml:10-14` sets `strict-casts`, `strict-inference`, `strict-raw-types`; `dart analyze --fatal-infos` is clean on 343 files (`lib/` has exactly one `dynamic` and one `late`, both justified). *Proof: Phase-2b gate, exit 0.*
- **Typed-failure discipline is real, not aspirational** — every public seam answers `Result<T, AppFailure>`; the wire readers (`_Wire` in both mapping files) raise a typed `AppFailure.unexpected(code: 'vendure.boundary')` naming the JSON pointer instead of a cast error; the gateway's `_decode` (`vendure_commerce_gateway.dart:105-123`) converts even a decoder `Error` into `Err`. *Proof: `order_mutation_documents_test.dart:273-288`, `gateway.dart:109-122`.*
- **Deterministic, zero-network test harness** — `FakeVendureClient` wires a virtual clock, an in-memory server, a store, an outbox and an idempotency store: `markTestSkipped` 0, `skip:` 0, `DateTime.now()` 0, `createTemp` 0, hardcoded version literals 0 across 23 test files. *Proof: Phase-2a probes, all zero.*
- **Document budgets are pinned by tests** — `order_mutation_documents_test.dart:51,165-191` asserts every cart mutation stays under 2000 characters and never spreads the full `Order` graph (the live server rejects it as too complex). *Proof: that test file, 4/4 green.*
- **Two-layer coverage floors with ratcheting** — `coverage-floor.txt` 57.81 (measured 58.22) and commerce 80 (measured 87.6), both enforced in `ci.yaml:53-63`. *Proof: Phase-2b coverage run.*
- **Workspace hygiene** — `isolated_clone_resolution_test.dart` pins that `pubspec.yaml` never carries a path pin and `.gitignore` keeps `pubspec_overrides.yaml` untracked; `dependency_overrides:` is `none` in the committed pubspec. *Proof: that test; Phase-2a probe.*
- **Zero import cycles** across the 33 hand-written `lib/src/v8` files (DFS over `import`/`export`/`part`). *Proof: Phase-2a cycle scan.*
- **`KEEP` engines** (from `ENGINE_AUDIT_REPORT_2026-12-31.md`): the BCP-47 → `LanguageCode` mapper (`vendure_config.dart:53-134`, bounded `O(1)`, file-level regexes), the cart-order wire mapper (single pass, per-field diagnostics), the outbox drain (sequential by contract, partial-retire fence), and the harness's root-field scanner (monotonic cursor, no regex, no ReDoS).
- **Session-expiry correctness under concurrency** — `vendure_session_interceptor_test.dart:289-318` (`S16`) proves two concurrent 401s notify the hook once; `S15` proves a failed keychain delete still publishes guest. *Proof: those tests.*

## Weaknesses (W)

- **The fake harness never checks document ↔ payload agreement** (`CQ2`, `TDD2`, `TDD3`; `#118` is the generic gate). Three tests seed the lean cart documents with the **full** `Order` wire (`commerce_test.dart:410,460`; `commerce_domains_test.dart:230,255`), and `InMemoryVendureServer` wraps any seeded shape (`in_memory_vendure_server.dart:51`). This is the exact mask class that let `#94` (tax `rate` vs `value`) and `#96` (`{success}` vs bare `true`) ship green.
- **An unseeded root is indistinguishable from a legitimate `null`** (`CQ6`/`TDD5` → `#120`; `in_memory_vendure_server.dart:51`): every `_decodeNullable` reads a forgotten seed as `vendure.empty`, so a test that forgot to seed passes with a false "signed out".
- **Mutation pressure covers 27% of the hand-written surface** (`CQ4`, `TDD8`, `TDD9`): `mutation-scope.xml` lists 9 of 33 files; `vendure_client.dart` (cancellation race, subscription pooling), both interceptors, `vendure_module.dart` and all three mapping files carry **0%**. The nightly gate has been red since Dec 22 (`#111` survivor; `#125` tracks the untracked red).
- **Two singleton slots of one entity type cannot coexist** (`G1`/`ENG2`; `vendure_store_repository.dart:51-56`): `_put` retargets *every* registered slot on *any* write; probed — `slot-1` and `slot-2` both read the same entity before any `put`. Latent today (one slot per repository), a 4-line fix.
- **A silent subscription source hangs the gateway forever** (`G2`/`ENG1` → **`#149`**; `vendure_commerce_gateway.dart:224-227`): `.take(1).toList()` with no deadline and no cancellation race, unlike the sibling `_send`. Probed: `dispatch` never completed in 4 s.
- **Base-red on a fresh resolve** (`G6`, `G7`, `CQ1`, `TDD1` → `#148`): the dev.73 kernel now normalizes handler `Error`s and moved `ZfaWatch`; HEAD's only CI run was `cancelled`, so no hosted run caught it. The gate is red *today* for anyone who clones.
- **Test organization is behavioural, not mirrored** (`TDD6`, `TDD7`): 0/37 hand-written files have a `test/<p>_test.dart` twin and no `check_test_pairing.sh`/baseline exists; `commerce_test.dart` alone covers 12 files. Ten `isOk`-only assertions (`TDD7`) unwrap on a *second* invocation (`commerce_test.dart:513-517`).
- **Dependency drift is structural, not accidental** (`#122`): three fleet packages ride caret constraints on a `dev.7x` train with an untracked root lock, so every fresh clone can resolve a different kernel than the one the golden was cut against. `local_ci.sh` additionally pins `^1.4.0` while CI uses v1.5.7 (`CQ8` → `#119`).
- **Lifecycle gap on the composition root** (`G5`/`CQ9`; `vendure_module.dart:147-152`): `stop()` never disposes the owned `VendureAuthSession`; its broadcast controller stays open. Low blast radius (one controller per module) but a real leak on restart-in-process.
- **Stale workaround records** (`CQ7` → `#140`, `#141`): the `#96` and `#1983` fixes have landed (their regression tests pass on `dev.72`) while three `.workarounds/` records still say `status: active` — the drift probes in the example will fail the next time it runs.
- **Docs drift** (`CQ11` → `#143`): `AGENTS.md:18` still titles the repo "zuraffa_intents"; `.specify/memory/constitution.md` is an unfilled `[PROJECT_NAME]` template; `MIGRATION-V8.md`/`CHANGELOG.md` carry the stale architecture claims `#143` enumerates.

## Opportunities (O)

- **Close the base-red and certify HEAD in one PR** — `#148` is fully specified (floor bump, `api_summary --write`, one test reconciliation). Unlocks a green `master` CI and unblocks every downstream PR; projected TDD `+16.9` → `90.9 (A)`, CQ `+18.4` → `92.4 (A)`.
- **Make the harness honest, then let it catch drift** — `TDD2` (document-exact `cartOrderWire()` as a shared fixture), `TDD3` (seed keys ⊆ fragment keys), `TDD5`/`#120` (`vendure.fake_unscripted` + `seedNull`), and `#118`'s SDL-backed conformance gate form one ladder: fixture → assertion → schema. Together they retire the mask class that produced `#94`, `#96`, `#107`, `#108`, `#127`–`#131`.
- **Ratchet mutation scope by risk order** — `TDD8` lists the 24 unscoped files in risk × LOC order with the rule "one file per PR after its sweep is clean"; `TDD4`/`#111` kills the current survivor first so the nightly gate can go green and `#125` can start filing real reds.
- **Fix the two engine invariants while they are cheap** — `ENG1` (`#149`) is a self-contained 45-line rewrite with an 8-row zero-sacrifice table; `ENG2` is a 4-line deletion. Both have complete runnable code in `ENGINE_AUDIT_REPORT_2026-12-31.md`.
- **Pin the fleet train** — `#122` extended to `zuraffa_core`/`zuraffa_codegen` plus `#106`'s codegen-barrel migration turns "fresh resolve is a coin flip" into a reproducible gate; `CQ8`/`#119` aligns the local CI pin with it.
- **Decompose the one oversized file** — `vendure_client.dart` (702 LOC) is a natural `part` split: HTTP send/decode (`_send`, `_read`, `_statusFailure`) vs subscription pooling (`subscribe`, `_decrementing`, `_pool`, `dispose`). Appended to `#74` by fold-in; `CQ12`.

## Threats (T)

- **Every fresh clone is red today** (`#148`): a new contributor, a new CI runner or a `dart pub upgrade` hits `+187 -2`. Until the floor is bumped and the golden regenerated, any PR's CI is untrustworthy as a signal. *Issue: `#148`.*
- **Caret constraints on a `dev` train with no tracked lock** (`#122`): the next `dev.74` can repeat today's drift at any time — a new kernel contract change lands silently and the next oracle (or the next release) discovers it. *Issue: `#122` (extend exact pins); `#106`.*
- **The nightly mutation gate is desensitized** (`#111`, `#125`): ten consecutive red nights mean the gate is currently *noise*; when a real survivor appears in one of the 24 unscoped files, nothing will distinguish it from the standing red. *Issues: `#111`, `#125`, `TDD8`.*
- **A silent WebSocket hangs a commerce `dispatch` indefinitely** (`#149`): a half-open socket (network switch, proxy idle-timeout) on the subscription path never returns and never cancels; the caller's UI spinner never resolves. Narrow reachability today (no built-in subscription operation), 100% on the path. *Issue: `#149`.*
- **The harness can hide the next document/decoder drift** (`CQ2`, `#118`): five of the last 40 issues (`#94`, `#96`, `#107`, `#108`, `#127`–`#131`) were document ↔ decoder disagreements that a green suite let through; without `TDD2`/`TDD3`/`#118` the sixth will ship the same way. *Issues: `TDD2`, `TDD3`, `#118`.*
- **Stale workaround drift probes will fail the example on its next run** (`#140`, `#141`, `#145`): the example asserts the *pre-fix* behaviour with `WORKAROUND(...)` markers; the fixes have landed, so `cd example && dart run` is now expected to fail until the reverts land. *Issues: `#140`, `#141`, `#145`.*
- **Coverage margin is 0.41 pt** — lib 58.22 vs floor 57.81: a single uncovered branch in a hand-written file drops the gate red. The floor should ratchet *up* to the measured value after `#148` lands (the ratchet-only rule in `coverage-floor.txt`). *Not filed as its own issue: it is the natural follow-up to `#148` and `TDD2/TDD3` (which add covered lines); recorded here so the next release ratchets instead of merely passing.*
- **Live `WsGraphqlTransport` close behaviour is unverified** — whether `zuraffa_graphql`'s own keep-alive bounds `_firstEvent` from below on a dead link was not probed against a real socket; if it does not, `#149` is the only guard. *Issue: `#149` (its acceptance test is specified against the port contract, which is the seam this repo owns).*

## Gap → issue index

| Key | Source | Severity | Finding (one line) | Mask | Issue # / status |
| --- | --- | --- | --- | --- | --- |
| `G1` | oracle | Medium | `_put` retargets every singleton slot on any write; two slots of one type collapse | no two-slot test (`commerce_test.dart:736-817`) | `ENG2` pending (`oracle-create-issue ENGINE_AUDIT_REPORT_2026-12-31.md high`) |
| `G2` | oracle | Medium | `_firstEvent` has no deadline/cancellation race; silent source hangs `dispatch` | only `Stream.empty()` cell tested (`gateway_operation_name_test.dart:49`) | **`#149`** (as `ENG1`, auto) |
| `G3` | oracle | Low | `vendure_client.dart` 702 LOC, only file over 600 | no file-length gate | fold-in `#74` (comment posted) |
| `G4` | oracle | Low | duplicate `GuestCheckoutError` spread in `setCustomerForOrderMutation` | `entity_operation_descriptor_test.dart:87-94` parses without counting | carried by `TDD12` pending (low) |
| `G5` | oracle | Low | `stop()` never disposes `VendureAuthSession` | no `changes` listener across `stop()` | carried by `CQ9` pending (medium) |
| `G6` | oracle | High | base-red: test pins pre-dev.73 pipeline contract | n/a (is the gate) | fold-in `#148` |
| `G7` | oracle | High | base-red: `api.txt` `ZfaWatch` drift | n/a (is the gate) | fold-in `#148` |
| `CQ1` | code-quality | Urgent | fresh resolve base-red (dev.73) | `score_in_telemetry` | fold-in `#148` |
| `CQ2` | code-quality | High | harness accepts any payload for any document | `commerce_test.dart:410,460`; `commerce_domains_test.dart:230,255` | pending high |
| `CQ3` | code-quality | High | two diverging `_Wire` copies | no cross-reader test | fold-in `#121` (comment posted) |
| `CQ4` | code-quality | High | mutation scope 9/33 files | 24 files 0% pressure | carried by `TDD8` pending (medium) |
| `CQ5`/`CQ9` | code-quality | Medium | `stop()` leaves `authSession.changes` open | see `G5` | pending medium |
| `CQ6` | code-quality | Medium | unseeded root → `{root: null}` → `vendure.empty` | `commerce_test.dart:509-518` passes unseeded | fold-in `#120` |
| `CQ7` | code-quality | Medium | stale `.workarounds/` records (`#96`, `#1983`) | n/a | fold-in `#140`/`#141` |
| `CQ8` | code-quality | Medium | `local_ci.sh` pins `^1.4.0` vs CI v1.5.7 | n/a | fold-in `#119` |
| `CQ10` | code-quality | Medium | duplicate spread bloats request + golden | parses without counting | pending medium |
| `CQ11` | code-quality | Low | `AGENTS.md` title / constitution template | n/a | fold-in `#143` (comment posted) |
| `CQ12` | code-quality | Low | 702-LOC file | no gate | fold-in `#74` |
| `ENG1` | engine | Urgent | silent-source hang (`O(∞)` → `O(deadline)`) | only empty cell tested | **`#149`** |
| `ENG2` | engine | High | every-slot retarget (`O(k)` → `O(1)`) | no two-slot test | pending high |
| `TDD1` | tdd | Urgent | base-red suite | n/a | fold-in `#148` |
| `TDD2` | tdd | High | cart tests seed full-`Order` wire | `:410,460`; `:230,255` | pending high |
| `TDD3` | tdd | High | no document↔payload conformance assertion | no seed-vs-fragment test | pending high |
| `TDD4` | tdd | High | `refreshThroughSingleton` slot survivor | `:717,761,792` cache-first only | fold-in `#111` |
| `TDD5` | tdd | Medium | unseeded root fail-closed | `in_memory_vendure_server.dart:51` | fold-in `#120` |
| `TDD6` | tdd | Medium | `_firstEvent` matrix + never-listened count | `Stream.empty` only; no never-listened test | pending medium (ships with `#149`, `#135`) |
| `TDD7` | tdd | Medium | `isOk`-only assertions | `commerce_test.dart:513-517` | pending medium |
| `TDD8` | tdd | Medium | widen `mutation-scope.xml` (24 files) | 0% pressure | pending medium |
| `TDD9` | tdd | Medium | adversarial rows on `_Wire` readers | happy shapes only | pending medium |
| `TDD10` | tdd | Low | fake-port fallback asserts type only | `commerce_domains_test.dart:444` | pending low |
| `TDD11` | tdd | Low | `M10` 500 ms wall-clock sleep | `vendure_module_test.dart:532` | pending low |
| `TDD12` | tdd | Low | pin duplicate-spread count | parses without counting | pending low (carries `G4`) |

*Every actionable weakness and threat above maps to an issue number, a fold-in, or an explicit `pending (run oracle-create-issue <report> <tier>)` line plus an `ISSUES.json` entry with `status: "not-filed"`.*
