# Engine Audit Report — `arrrrny/zuraffa_vendure` (commerce runtime engines) @ `22f6108`

- **Repo / HEAD**: `arrrrny/zuraffa_vendure` @ `22f6108af15d8a3af6e49a4c78852b465dcc03cd` (base `master`)
- **Date**: 2026-12-31 · **Mode**: `oracle-whole` (reuses Step 0/1 reads, pins and gates from `ORACLE_AUDIT_REPORT_2026-12-31.md`)
- **Engines audited**: 8 (the algorithmic/stateful cores under `lib/src/v8/`); ~30 thin use-case/DTO files and all 272 generated files skipped per `oracle-engine` §3.
- **Dependency pins**: Dart 3.14.0 · `zuraffa_core 8.0.0-dev.73` (fresh) / dev.72 (train) · `zuraffa_graphql dev.72` · `zorphy(_annotation) 3.11.8`.
- **Excluded open issues**: #74, #100, #106–#145 (Phase-0 snapshot) plus concurrent #149 and this run's #148/#150.
- **Filing policy**: only `verified` engine findings are eligible; **urgent** auto-file; high/medium/low stay `pending`. Same-line/same-fix overlaps with `CQ*`/`G*` are marked `covered by …` and are **not** re-filed.

> **Bottom line.** There are **no algorithmic catastrophes**: no unbounded `O(n²)`/`O(2ⁿ)` on a main path, no infinite loop, no ReDoS (the only regexes are short, linear and anchored on variable-name boundaries), no unbounded cache. The engines are deliberately small (most 50–250 LOC), deterministic (injected clock, no `DateTime.now()`), and carry their key invariants in tests. The two real simplification opportunities are **duplicated readers/classifiers already tracked by the code-quality report and open issues**; the one resilience enhancement (outbox dead-letter) is a deliberate no-drop trade-off pinned by a test, so it is recorded as `SPECULATIVE`, not a defect.

## 1. Executive engine map & complexity ledger

- **Verdicts**: `REPLACE` 0 · `OPTIMIZE` 2 (both `covered by CQ*`) · `DELETE_OR_DELEGATE` 0 · `DECOMPOSE` 0 · `KEEP` 6.
- **Standalone verified findings**: 0 urgent/high/medium/low requiring a new issue. **Cross-report covered optimizations**: ENG1→CQ11 (#122/#132), ENG2→CQ13 (#121).
- **Net LOC impact (verified simplifications, if the CQ issues land)**: ≈ **−120 LOC** (unify two `_Wire` readers ≈ −90; table-drive the error map ≈ −30), with no behavior change. No new dependency.

| Engine | Location | Verdict | Size | Time / Space (bound) | Finding |
| --- | --- | :---: | ---: | --- | --- |
| BCP-47→Vendure `LanguageCode` resolver | `vendure_config.dart:53-134` | **KEEP** | 82 | O(tags) / O(1); 6 tests | — |
| Offline outbox drain + retry state machine | `vendure_order_outbox.dart:97-180` + kernel `ZfaSyncOutbox` | **KEEP** (dead-letter = SPEC1) | 84 | O(entries) / O(entries) | SPEC1 |
| Singleton-slot read-through cache | `vendure_store_repository.dart:36-197` | **KEEP** | 162 | O(1) slots (≤3) / O(entities) | — |
| Subscription connection-key pool + decrementing relay | `vendure_client.dart:79-93,178-256,580-656` | **KEEP** (count/reset bug = #135) | ~180 | O(keys) / O(keys) | covered by G/#135 |
| Commerce error-union classifier | `vendure_commerce_decode.dart:53-154` | **OPTIMIZE** | 102 | O(1) / O(1) | **ENG1** covered by CQ11 (#122/#132) |
| Wire readers + cart/catalog/search mappers | `vendure_order_mapping.dart:302-400`, `vendure_catalog_mapping.dart:130-227` | **OPTIMIZE** | ~200 duplicated | O(fields) / O(1) | **ENG2** covered by CQ13 (#121) |
| Gateway pipeline + idempotent dispatch | `vendure_commerce_gateway.dart:31-239` | **KEEP** (first-event hang = #149) | 209 | O(1) / O(1) | covered by G4/#149 |
| Test GraphQL root-field scanner | `testing/fake_graphql_port.dart:228-349` | **KEEP** (fence: no parser in runtime deps) | 122 | O(document chars) / O(1) | — |

### Top 3 highest-leverage moves

1. Land **#121**'s shared `_Wire` reader — collapses two drifting copies (ENG2/CQ13), the highest-LOC engine cleanup.
2. Land **#122/#132**'s single error-code→failure table shared by client, gateway and session (ENG1/CQ11) — removes a three-way classification drift.
3. Decide the outbox **dead-letter-after-N** policy (SPEC1) as a kernel-level enhancement rather than a vendure-local hack.

## 2. Verified engine findings (issue-eligible)

### ENG1. Unify the three Vendure error classifiers into one table-driven map — Low (OPTIMIZE) — `covered by CQ11 / #122 / #132`

- **Classification**: verified · **Verdict**: OPTIMIZE · **Lenses**: E5 (reinvented mapping), E6 (table vs branch tree), E13 (duplicated branches).
- **Anchors**: `vendure_commerce_decode.dart:97-141` (`commerceUnionError` 35-line `switch` whose default and most cases all construct `AppFailure.unexpected`), `vendure_client.dart:346-360` (`_failureFor` 3-code switch over `errors.first.code`), `vendure_session_interceptor.dart:162-164` (`errors.any((e) => e.code == 'UNAUTHENTICATED')`), plus the typename set `vendure_commerce_decode.dart:53-80`.
- **Diagnosis**: the same closed vocabulary (Vendure `ErrorCode` strings + union typenames) is encoded three times with different completeness: the commerce mapper knows ~20 codes, the HTTP client knows 2 status-ish codes and only inspects the **first** error, the session interceptor scans **all**. #132 already pins the observable drift (first error code null + later `UNAUTHENTICATED` → misclassified).
- **Clean-sheet shape (target, owned by the #122/#132 PR)**: one `const Map<String, AppFailureKind>` (or a small `VendureErrorKind` enum + mapper) keyed by both `errorCode` and `__typename`, consumed by all three call sites; the client resolves the first non-null code across `errors` (the exact #132 step 3). Estimated **−30 LOC**, identical outputs for every currently-mapped code.
- **Zero-sacrifice proof (summary)**:

  | # | Invariant | Current | Unified table | Preserved |
  | --- | --- | --- | --- | :---: |
  | 1 | `UNAUTHENTICATED`/`INVALID_CREDENTIALS`/`NATIVE_AUTH_STRATEGY` → unauthenticated | `commerceUnionError` + `_failureFor` | same kind via table | Yes |
  | 2 | `FORBIDDEN` → policyDenied | both | table | Yes |
  | 3 | order/email/already-logged-in conflicts → conflict | commerce switch | table | Yes |
  | 4 | unknown code → unexpected carrying the raw code | default branch | default branch | Yes |
  | 5 | multiple errors: session expiry if ANY unauthenticated | `errors.any` | keep `any` in interceptor; client picks first non-null code (#132) | Yes |

- **Filed as**: `covered by CQ11` and the canonical issues **#122/#132**; not filed separately.

### ENG2. Merge the duplicated `_Wire` typed-reader/mapper helpers — Medium (OPTIMIZE) — `covered by CQ13 / #121`

- **Anchors**: `vendure_order_mapping.dart:302-400` and `vendure_catalog_mapping.dart:130-227` (byte-identical `string/int/number/bool/dateTime/object/optionalObject/objects/_violation`; the order copy adds `integer/strings/currencyCode`, the catalog copy adds its own extras).
- **Diagnosis**: two ~100-LOC copies of the same boundary reader already drift in member sets (the exact #121(c) observation). Every reader is O(1) per field; the cost is maintenance/drift, not runtime.
- **Clean-sheet shape**: one `VendureWireReader` (the #121 plan names it `vendure_wire_reader.dart`) carrying the shared readers, with domain-specific extensions for `currencyCode`/`languageCode`; both mapping files keep only their entity mappers. Estimated **−90 LOC**, no behavior change (the readers are already identical).
- **Zero-sacrifice proof**: same JSON-pointer messages (`Boundary decode failed at $path/$key: expected …, got …`), same strictness (missing/wrong-typed → `AppFailure.unexpected(code: vendure.boundary)`), same `Map` key stringification for `Map<dynamic,dynamic>`.
- **Filed as**: `covered by CQ13` and canonical **#121**; not filed separately.

## 3. Well-engineered engines (KEEP — never filed)

- **BCP-47 resolver** (`vendure_config.dart:53-134`): single-pass normalize → script/region extraction → zh-Hant/Hans inference → script/region/language fallback chain; deterministic, no regex backtracking, 6 pinned tests (`vendure_language_code_test.dart`). The `en` collapse and `xx→en` fallback are documented product decisions (Vendure's source catalog is English).
- **Outbox drain state machine** (`vendure_order_outbox.dart:97-180`): resolves due entries, reconstructs intents, retires the subset that landed **before** stamping retry (the comment at `:155-157` explains why — `recordAttempt` touches every pending entry), and returns the pushed count. The kernel outbox's no-drop guarantee and attempt/backoff fields are used correctly.
- **Singleton slot repository** (`vendure_store_repository.dart`): principal-key store + a tiny logical-slot map; `putAll` deliberately does not retarget slots (`:69-74`), and the retarget-on-`put` invariant is pinned by `commerce_test.dart:761,792`.
- **Subscription pool/relay** (`vendure_client.dart:178-256,580-656`): canonical keying, per-key immutable context, live-token provider, idempotent decrement guard, and isolated close with first-error rethrow. The remaining count/reset defect is **#135**, not an engine-design flaw.
- **Gateway composition** (`vendure_commerce_gateway.dart`): one pipeline (breaker + caller middleware), idempotent `executeOnce` only for keyed replay-safe intents, identity decode at the port and a total `on Object` commerce decode boundary. The missing first-event deadline is **#149**.
- **Root-field scanner** (`fake_graphql_port.dart:228-349`): a deliberate dependency-free cursor parser for the test harness; the real GraphQL parser is a **dev-only** dependency (`zuraffa_codegen`), so the shipped `lib/src/v8/testing` harness cannot import it — the fence is real. It correctly skips fragments/variable lists and is exercised by every fake test.

## 4. Trade-off / speculative ideas (never filed)

- **SPEC1 — Outbox dead-letter after N attempts / permanent-failure quarantine.** Today a permanently un-pushable entry (unknown operation name, or a payload that can never decode) is retried with backoff forever and, because the drain processes an ordered batch and returns on first failure, blocks entries behind it. This is the kernel's explicit "never lose a local edit" contract and the unknown-op branch is pinned by `commerce_test.dart:925`. A future enhancement: after `ZfaOutboxEntry.attemptCount` crosses a threshold (or on a permanent classification such as `vendure.outbox.unknown_operation` / a 4xx validation rejection), move the entry to a dead-letter list, invoke `onDeadLetter`, and continue the batch. This is a **kernel-level** policy (`ZfaSyncOutbox`/`ZfaSyncWorker`), not a vendure-local loop change; record here for the outbox roadmap. Not a current defect: no unbounded CPU/memory growth (backoff-capped timestamps, bounded queue) and no wrong answer.
- **SPEC2 — Table-drive `commerceUnionError` fully** (folded into ENG1; only worth doing with the cross-layer unification, not alone).

## 5. Not verified

- Differential fuzz/benchmark probes were **not run**: no engine showed an asymptotic or ≥2× material gain that justified a rewrite, and the host was concurrently running two coverage sweeps. Complexity claims are from direct loop/collection inspection; all inputs are bounded by a single GraphQL response/order cart (dozens, not 10⁴).
- The kernel `ZfaSyncOutbox` storage backends (JSONL/SQLite) were read only at the interface used; their compaction behavior was not audited (outside this repo).

## 6. Disproved hypotheses

- **H-E1**: "The slot repository does O(slots) work per `put` and is a bottleneck." — Slots are ≤3 per repository (active-order/customer/channel); the loop is constant-factor. KEEP.
- **H-E2**: "`rootFieldOf` should be replaced by the GraphQL parser for correctness." — The parser is a dev dependency unavailable to the shipped testing harness; the scanner handles every document shape the suite uses and is not on a production path. KEEP.
- **H-E3**: "The outbox drain can infinite-loop on a poison entry." — It stops at the first failure and stamps a future `nextRetryAtMillis`; the next drain only picks due entries. No tight loop; the trade-off is head-of-line blocking (SPEC1), not non-termination.
- **H-E4**: "`vendureLanguageCodeFor` can emit a value outside the Vendure enum." — The final fallback is the literal `'en'`, itself a member; every other return is checked against `_vendureLanguageCodes`. KEEP.

## Appendix A: refutation ledger

```text
H1 BCP mapper is fragile → KEEP — all returns enum-valid; 6 tests; linear.
H2 Outbox drain drops/duplicates edits → DISPROVED — two-phase retire + idempotency key; tests at commerce_test:820,859,879,903.
H3 Poison op crashes drain → DISPROVED — typed unknown_operation Err + retry, pinned :925; residual SPEC1.
H4 Slot retarget loop is O(n²) → DISPROVED — ≤3 slots.
H5 Subscription pool leaks sockets on close error → DISPROVED for the pool loop (isolated try/catch, firstError rethrow); module-level leak is #133.
H6 rootFieldOf reinvents an available runtime parser → DISPROVED fence — parser is dev-only.
H7 Error classifiers are identical → VERIFIED drift — ENG1 covered by CQ11/#122/#132.
H8 Two _Wire readers are identical → VERIFIED duplication with drift risk — ENG2 covered by CQ13/#121.
H9 Cart mapper is an engine with hidden O(n²) → DISPROVED — single pass over fields/lines.
```

## Appendix B: `oracle-engine-index/v1`

```json
{
  "schema": "oracle-engine-index/v1",
  "repo": "arrrrny/zuraffa_vendure",
  "head": "22f6108af15d8a3af6e49a4c78852b465dcc03cd",
  "date": "2026-12-31",
  "report": "ENGINE_AUDIT_REPORT_2026-12-31.md",
  "summary": {
    "engines_audited": 8,
    "verdicts": {"replace": 0, "optimize": 2, "delete_or_delegate": 0, "decompose": 0, "keep": 6},
    "loc": {"current": 0, "proposed": 0, "net_saved": 0},
    "note": "Both OPTIMIZE entries are cross-report covered (CQ11/CQ13) and not separately filed; ~-120 LOC if those land."
  },
  "findings": [
    {"key": "ENG1", "severity": "low", "classification": "verified", "verdict": "OPTIMIZE", "auto_file": false,
     "lenses": ["E5", "E6", "E13"], "title": "Unify three Vendure error classifiers into one table map",
     "labels": ["chore"], "anchors": ["lib/src/v8/commerce/vendure_commerce_decode.dart:97-141", "lib/src/v8/vendure_client.dart:346-360", "lib/src/v8/vendure_session_interceptor.dart:162-164"],
     "status": "covered by CQ11 / #122 / #132", "issue_number": null, "issue_url": null},
    {"key": "ENG2", "severity": "medium", "classification": "verified", "verdict": "OPTIMIZE", "auto_file": false,
     "lenses": ["E4", "E5", "E7"], "title": "Merge duplicated _Wire readers in order/catalog mappers",
     "labels": ["chore"], "anchors": ["lib/src/v8/commerce/vendure_order_mapping.dart:302-400", "lib/src/v8/commerce/vendure_catalog_mapping.dart:130-227"],
     "status": "covered by CQ13 / #121", "issue_number": null, "issue_url": null}
  ]
}
```
