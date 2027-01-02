# Workaround Revert: `logout`/`deleteCustomerAddress` bool-envelope decoders (#96)

- **Slug**: bool-decode-of-object-envelope
- **Reverted**: 2027-01-02T10:35:00Z
- **Workaround Record**: ./workaround.md
- **Assessment**: ./assessment.md
- **Status**: applied
- **Branch**: feat/issue-140 (current branch)
- **TDD artifacts**: n/a — classic mode. The `lib/` fix landed in PR #101 (merge `b564e19`, issue #96 closed 2026-12-27); this task only corrects the example expectations and closes the record. No `lib/`/`test/` change and no red-green loop was needed for the fix itself.

## Summary

Removed the #96 bool-envelope workaround from the example. The two stale drift probes in `example/bin/src/req_commerce.dart` now assert the fixed behavior: a real `{success:true}` envelope decodes `true`, and a bare Boolean wire is rejected with `Err` / `code == 'vendure.boundary'`. The workaround record is closed out (`assessment.md`, `revert.md`, `verify.md`, `workaround.md` → `status: reverted`) and `EXAMPLE_PLAN.md` marks REQ-08 `PASS` / gap row resolved. The `lib/` decoders were already correct (PR #101 `b564e19`); this task did not touch `lib/` or `test/`.

## Changes

| File | Change | Notes |
| --- | --- | --- |
| `example/bin/src/req_commerce.dart` (logout block) | Removed the `WORKAROUND(bool-decode-of-object-envelope)` marker + stale `'Drift probe (#96) … false'` assertion; assert `true` from the real `{success:true}` envelope; keep the session-cleared assertion and the `{'success':false}` → `false` case; bare `true` → `Err` with `code == 'vendure.boundary'` | Was ~1849-1879 |
| `example/bin/src/req_commerce.dart` (deleteAddress block) | Same treatment: marker/comment removed; `{'success':true}` → `Ok(true)`; `{'success':false}` → `Ok(false)`; bare `true` → `Err vendure.boundary` | Was ~2022-2066 |
| `EXAMPLE_PLAN.md` | REQ-08 status → `PASS` (row 84); section-6 gap row (328) → resolved by #140 / PR #101 `b564e19`, record kept & reverted | |
| `.workarounds/bool-decode-of-object-envelope/assessment.md`, `revert.md`, `verify.md` | Revert record written (assessment existed as prerequisite) | directory kept per brief |
| `.workarounds/bool-decode-of-object-envelope/workaround.md` | frontmatter `status: reverted`, `reverted_at: 2027-01-02`; exit criteria ticked with evidence | |

## Marker Removal Check

- Remaining `WORKAROUND(bool-decode-of-object-envelope)` markers in `lib`/`test`/`example`: **0** (grep clean, exit 1).
- Residual `#96` references OUTSIDE the brief's literal in-scope lines/files — **disclosed, not edited** (scope discipline; see Findings): `example/bin/src/req_commerce.dart:2108` trailing `return 'WORKAROUND …#96'` status note, and `example/README.md:82` #96 table row.

## Verification

- Pre-edit RED (scratch driver, REQ-08 only): `Bad state: Assertion failed: Drift probe (#96): a real success envelope decodes as false (expected: false, actual: true)` at `req_commerce.dart:1855`.
- Post-edit, with the pre-existing out-of-scope `1962` check temporarily bypassed (scratch, uncommitted): REQ-08 **full pass, exit 0** — both #96 blocks (logout + deleteAddress) and the rest of req08 green.
- Post-edit final (`1962` restored): REQ-08 passes the #96 blocks, stops only at pre-existing `1962` (out of scope).
- `grep -rn "WORKAROUND(bool-decode-of-object-envelope)\|Drift probe (#96)" lib test example` → clean (exit 1).
- `cd example && dart analyze` → `No issues found!` (exit 0); `dart analyze --fatal-infos` (example) → clean (exit 0).
- Root `dart test -j 2` → `All tests passed!` (248, exit 0); root `dart analyze --fatal-infos` → `No issues found!` (exit 0, clean re-run).

## Deviations from Assessment

- Brief's finding path cited commit `da6357e`; that SHA is not on the remote. The real PR #101 merge commit is `b564e19f9806ca18c8294ad2a85d52b7cb774e06`. Correction recorded per the ground-truth rule.
- Pre-existing, deterministic, out-of-scope example failures NOT caused by this revert and left untouched: REQ-02 malformed error payload (`reqs_runtime.dart:248` expects skip-and-continue; `vendure_client.dart:568-584` fails fast on a non-map `errors[]` entry) and `req08:1962` `updateProfile({})` conflict check. The full example stops at REQ-02; targeted REQ-08 passes fully when 1962 is bypassed.
- Two residual stale `#96` references outside the brief's literal in-scope lines/files (`req_commerce.dart:2108`, `example/README.md:82`) are disclosed, not edited, per the brief's scope discipline; clearing them needs an explicit scope extension.