# Verification — union-root revert (#1983, vendure issue #141)

Date: 2027-01-02. All commands run in the task clone
(`/var/tmp/issue-141-f8811c91-3ec9-41b9-aad9-f290243a5184`).

## Issue #141 acceptance — evidence

- AC1 `grep -rn "WORKAROUND(union-root-data-object-mock)\|Drift probe (#1983): the generated mock cannot seed an Object root" example lib test` → no matches (exit 1).
- AC2 `grep -rn "WORKAROUND(json-scalar-object-mock)" example` → 2 markers remain (`req_domain_ops.dart:670`, `:1601`).
- AC3 `cd example && dart analyze --fatal-infos` → `No issues found!`
- AC5 (slice) `dart test -j 2 test/add_item_to_order_union_regression_test.dart` → `+2 All tests passed!`; `dart format --output=none --set-exit-if-changed example/bin/src/req_domain_ops.dart` → clean (0 changed).
- Behavior fail-then-pass (the brief's fail-then-pass): BEFORE the revert, an isolated runner for REQ-12..15 failed on all four with the stale `untypedRoot` assumption —
  `FAIL REQ-12: … addItemToOrder untyped root accepts any non-null value … expected Map<String, Object?>, got int ("12345")` (and likewise REQ-13/14/15).
  AFTER the revert, the same runner prints `PASS REQ-12/13/14/15` (exit 0).

## Deliberately NOT run / deferred (per brief §5 + forklift#1184)

- Full repo `dart test -j 2`: this task touches no `lib/`/`test/`/`tool/`, so the
  vendure suite cannot regress from this diff; the merge task is the only
  whole-suite owner. Deferred to the merge gate.
- Full `cd example && dart run` → ALL CHECKS PASSED: blocked by pre-existing,
  out-of-scope items (see below). NOT fixed (out of scope; do not weaken gates).

## Disclosed pre-existing blockers (NOT #141, NOT fixed)

1. REQ-02 (`example/bin/src/reqs_runtime.dart:248`, "malformed error list
   handled cleanly") fails on current master at zuraffa_core dev.74 AND dev.75 —
   a pre-existing example failure unrelated to #1983 (union root) or #96 (bool
   envelope); #140 (PR #196) does not touch it either. Fixing it is out of #141
   scope.
2. AC4 also requires #140 (PR #196, the #96 bool-envelope revert in
   `req_commerce.dart`) to land first; it is OPEN, not merged.
3. The committed `example/pubspec.lock` pins zuraffa_core dev.72 while the
   `vendure` path dependency requires `^8.0.0-dev.74`; a fresh resolve picks
   dev.75. Pre-existing inconsistency; the lock is not in #141 scope and was
   not modified (verification used a dev.74 resolution in the working tree).

## Scope of the diff

`example/bin/src/req_domain_ops.dart`, `EXAMPLE_PLAN.md`,
`.workarounds/union-root-data-object-mock/{assessment,revert,verify}.md` and the
`workaround.md` status update. No `lib/`/`test/`/generated/CI/pubspec changes.
