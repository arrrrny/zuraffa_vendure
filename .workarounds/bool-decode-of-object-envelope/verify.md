# Workaround Verification: `logout`/`deleteCustomerAddress` bool-envelope decoders (#96)

- **Slug**: bool-decode-of-object-envelope
- **Verified**: 2027-01-02T10:36:00Z
- **Workaround Record**: ./workaround.md
- **Revert Report**: ./revert.md
- **Verdict**: PASS_WITH_GAPS
- **TDD Verification**: n/a (classic mode; `zfa` not installed on this host, so `zfa tdd verify` could not run — see Findings).

## Marker & Shim Audit

- Remaining `WORKAROUND(bool-decode-of-object-envelope)` markers in `lib`/`test`/`example`: **0** (git grep outside `.workarounds/` clean).
- Temporary shims / skipped tests / weakened assertions: none added or left. The revert is a corrected expectation (fail→green on the two stale probes), not a mask; no `skip:` introduced.

## Exit Criteria (from `workaround.md`)

| Criterion | Status | Evidence |
| --- | --- | --- |
| #96 closed and corrected decoders on `master` | pass | #96 CLOSED 2026-12-27T21:53:07Z; PR #101 MERGED (`b564e19f…`); `vendure_auth.dart:64-73` / `vendure_customer.dart:78-86` read nested `success`; unit tests expect the envelope (`commerce_test.dart:694-706`, `customer_auth_documents_test.dart:100-110`). |
| Zero `WORKAROUND(bool-decode-of-object-envelope)` markers remain in code (`lib`/`test`/`example`) | pass | grep clean (exit 1). (The `.workarounds/` record retains its own documentation by design — kept per brief; non-marker `#96` status/doc residuals at `req_commerce.dart:2108` / `example/README.md:82` disclosed as out-of-scope, not active markers.) |
| Drift probes removed; example asserts `true` from the real envelope | pass | Both blocks flipped; targeted REQ-08 full-pass with `1962` bypassed (exit 0) proves both blocks green; final tree passes the #96 blocks (stops only at pre-existing out-of-scope `1962`). |
| Re-seeded tests + agreement regression pass | pass | root `dart test -j 2` → 248 passed, exit 0 (includes the envelope/agreement tests). |
| `dart analyze --fatal-infos` + guard suite green; `zfa tdd verify` passes | partial | `dart analyze --fatal-infos` (root, clean re-run) → exit 0; example `--fatal-infos` → exit 0; full suite green. `zfa tdd verify` NOT run — `zfa` not installed on this host (gap). |

## Checks Run

- `grep -rn "WORKAROUND(bool-decode-of-object-envelope)\|Drift probe (#96)" lib test example` → clean (exit 1).
- `cd example && dart analyze` → `No issues found!` (exit 0); `cd example && dart analyze --fatal-infos` → clean (exit 0).
- `dart test -j 2` (root) → `All tests passed!` (248, exit 0).
- `dart analyze --fatal-infos` (root, clean re-run) → `No issues found!` (exit 0). (An earlier concurrent run showed a spurious 104170 — a concurrency artifact with the background test; the clean re-run is the verdict.)
- Targeted REQ-08 (scratch driver, deleted before commit): pre-edit RED at `req_commerce.dart:1855` (`expected: false, actual: true`); post-edit with pre-existing `1962` bypassed → full pass exit 0 (both #96 blocks green); final (`1962` restored) → passes #96 blocks, stops only at pre-existing `1962`.
- Full `cd example && dart run` post-edit → stops at pre-existing REQ-02 (`reqs_runtime.dart:248`, "malformed error list handled cleanly"), REQ-01 PASS — out of scope, unrelated to #96.

## Findings / Remediation

- **Pre-existing, out-of-scope, not caused by this revert / #140**: REQ-02 malformed error payload (`reqs_runtime.dart:248` vs `vendure_client.dart:568-584`) and `req08:1962` `updateProfile({})` conflict. Deterministic on pristine master; the full example stops at REQ-02 and targeted REQ-08 stops at 1962. Remediation: separate issue/fix (out of #140 scope).
- **Residual stale `#96` references outside the brief's literal in-scope lines/files** (disclosed, not edited): `example/bin/src/req_commerce.dart:2108` trailing `return 'WORKAROUND …#96'` and `example/README.md:82` #96 table row. Clearing them needs an explicit scope extension / follow-up. Not active markers or shims.
- **Gap**: `zfa tdd verify` not run — `zfa` not installed on this host. `dart analyze --fatal-infos` and the full suite are green instead.
- No blocking findings for the #96 code+record revert itself.