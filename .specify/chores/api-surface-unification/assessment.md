# Chore Assessment: unify api.txt golden on zuraffa_ci:api_summary

- **Slug**: api-surface-unification
- **Created**: 2026-12-27T07:00:00Z
- **Source**: GitHub issue arrrrny/zuraffa_vendure#89 (blocking #87 item 2)
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

Issue #89 (title: "chore(api): unify api.txt golden on zuraffa_ci:api_summary
(resolve extract_api/api_summary conflict blocking #87)"): `arrrrny/zuraffa_vendure#87`
item 2 requires `dart run api_summary --check` to pass. On master `9ff4315`
(Dart 3.14.0) the repo enforces **two incompatible API-surface tools** against
one `api.txt`:

- `api.txt` is in `tool/extract_api.dart` format, enforced by
  `.github/workflows/ci.yaml` (`API surface golden` ->
  `dart run tool/extract_api.dart --check`) and `test/api_surface_test.dart`.
- `dart run api_summary --check` (`api_summary: ^1.3.1` in pubspec) emits a
  DIFFERENT format and includes genuinely public typed operations that
  `extract_api` omits (`addItemToOrderOperation`, `*ApqHash`, `*Document`,
  `defaultCommerceDescriptors`, environment header). Those symbols are exported
  via `lib/vendure.dart` -> `exports.dart` -> `operations/exports.dart`, so the
  current `api.txt` is missing real public surface.

Proved empirically on `9ff4315` (task `168a4f12-...`, issue #87 comment):
`dart run api_summary --write` makes `api_summary --check` green, but then
`dart run tool/extract_api.dart --check` FAILS and
`test/api_surface_test.dart` FAILS. One `api.txt` cannot satisfy both tools.

## Summary

This chore standardizes the repo on ONE API-surface tool and golden: the fleet
standard `zuraffa_ci`'s `api_summary` (`zuraffa_ci: ^1.5.8` already a
dependency; precedent `arrrrny/zuraffa_ui#360`/PR #414, zuraffa_ci 1.5.9, which
runs `dart run zuraffa_ci:api_summary --check` strict with no flags). It switches
the CI step and the test to that implementation, regenerates `api.txt` with it
(keeping the public typed operations), and removes the superseded
`tool/extract_api.dart` so a second format cannot drift back. It does NOT
hand-prune real public symbols to fit either tool.

## Constitution Check

No `.specify/constitution.md` exists in the repo, so there is no constitution
to violate. The change respects the fleet rules: it adds no new runtime
dependency (zuraffa_ci is already declared), does not weaken any gate (the
API-surface check stays enforced, now via api_summary), and changes only the
files the issue names.

## Affected Paths

- `.github/workflows/ci.yaml:60` — `API surface golden` step runs
  `dart run tool/extract_api.dart --check`; switch to
  `dart run zuraffa_ci:api_summary --check`.
- `test/api_surface_test.dart` — imports `../tool/extract_api.dart` and calls
  `extractApiSurface()`; switch to the `api_summary` implementation
  (`expectApiSummaryClean`, the same code the CI step runs).
- `api.txt` — regenerate with `dart run zuraffa_ci:api_summary --write`
  (new text format; must include `addItemToOrderOperation`, `*ApqHash`,
  `*Document`, `defaultCommerceDescriptors`).
- `tool/extract_api.dart` — remove the superseded tool (or a one-line shim) so
  a second format cannot drift back.

## Proposed Approach

**Preferred**: 
1. Regenerate `api.txt` with `dart run zuraffa_ci:api_summary --write` (text
   format, default; keeps public typed operations and the environment header).
2. Rewrite `test/api_surface_test.dart` to call
   `expectApiSummaryClean` from `package:zuraffa_ci/api_summary/api_summary.dart`
   — the same implementation the CI step runs — so the test and the gate can
   never disagree.
3. Switch the `ci.yaml` `API surface golden` step's run command to
   `dart run zuraffa_ci:api_summary --check` (strict, no flags, per the
   zuraffa_ui precedent).
4. Delete `tool/extract_api.dart` after confirming nothing references it
   (test rewrite + ci.yaml switch remove the only callers).
5. TDD order: land the new test + ci.yaml switch against the OLD api.txt first
   (red — the old golden is in the old format), then regenerate `api.txt`
   (green). Verify: `--check` exits 0, the api_surface test passes, repo-wide
   `dart format --output=none --set-exit-if-changed .` and
   `dart analyze --fatal-infos` pass, and no public symbol is dropped.

**Alternatives**:
- Leave a one-line shim `tool/extract_api.dart` that calls api_summary — kept
  only if some external caller needs the old path; the issue allows it, but the
  repo has no such caller after the rewrite, so full removal is cleaner.
- Keep both tools and two goldens — rejected: that is the exact conflict being
  resolved.

**Paths likely to change**:
- `.github/workflows/ci.yaml`
- `test/api_surface_test.dart`
- `api.txt` (regenerated)
- `tool/extract_api.dart` (removed)

**Verification to run**:
- `dart run zuraffa_ci:api_summary --check` exits 0; `api.txt` contains
  `addItemToOrderOperation`, `*ApqHash`, `*Document`, `defaultCommerceDescriptors`.
- `dart test test/api_surface_test.dart --timeout 300s` passes (red before the
  regeneration, green after).
- `dart format --output=none --set-exit-if-changed .` and
  `dart analyze --fatal-infos` pass.
- No gate weakened: the API-surface check stays enforced; no public symbol
  dropped (the regenerated golden matches the true public surface, which the
  issue states api_summary covers more completely than extract_api).

## Risks & Considerations

- The api_summary text format embeds full GraphQL operation documents, so
  `api.txt` grows substantially vs the old format — expected, it is the tool's
  canonical output (zuraffa_ui carries the same shape).
- If api_summary cannot represent a vendure surface shape (e.g.
  mixin-carried members, arrrrny/zuraffa_ci#257), the check would fail for a
  reason unrelated to vendure — then the issue is locked on the upstream fix
  instead of weakening the check. (Observed: the strict check runs and the
  regeneration is clean; no such blocker appeared.)
- Removing `tool/extract_api.dart` is safe only if nothing else references it —
  verified before deletion.

## Open Questions

- [NEEDS CLARIFICATION: none — the issue is explicit about scope and
  acceptance; the only judgment call is full removal vs shim for
  `tool/extract_api.dart`, and the repo has no external caller, so removal
  stands.]
