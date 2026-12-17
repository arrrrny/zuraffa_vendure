# Chore Assessment: bump zuraffa_mutation_gate 0.11.1 → 0.12.0

- **Slug**: mutation-gate-0-12-0
- **Created**: 2026-12-17
- **Source**: https://github.com/arrrrny/zuraffa_vendure/issues/42
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

## Held upgrade: `zuraffa_mutation_gate` `0.11.1 → 0.12.0`

Found during the review of #41 (the 8.0.0-dev.47 held-upgrade survey):
`pubspec.yaml:37` declares `zuraffa_mutation_gate: ^0.11.1`, which resolves to
`0.11.1`, while `0.12.0` is available (`dart pub outdated`).

| package | current | available | class |
|---|---|---|---|
| zuraffa_mutation_gate | 0.11.1 | 0.12.0 | Resolvable (a constraint edit away) |

**Resolvable, but not blindly:** this is a `0.x` package, so the caret pins the
minor (`^0.11.1` = `>=0.11.1 <0.12.0`) and `0.12.0` needs an explicit
constraint edit. A `0.x` minor can break the gate's CLI, and only the nightly
mutation sweep can verify it — so the bump must be verified by a mutation-sweep
run before merging, not applied unverified.

Keep `^0.11.1` in #41; this issue owns the bump.

## Summary

The dev-dependency `zuraffa_mutation_gate` is held at `^0.11.1` while `0.12.0`
is published. This is a chore (a held dependency upgrade), not a bug or a
feature: no library code changes; the nightly mutation sweep's tooling moves a
minor version.

## Constitution Check

`.specify/memory/constitution.md` is still the unratified template stub and
states no binding principles. The repo's `AGENTS.md` rules apply: dependency
bumps are resolved against the declared constraints, generated files are never
edited, and a full sweep belongs to the merge gate.

## Affected Paths

- `pubspec.yaml:37` — the `zuraffa_mutation_gate: ^0.11.1` dev-dependency.
- `.github/workflows/mutation.yaml:31` — invokes
  `dart run zuraffa_mutation_gate:zmutation_gate --out mutation-out`; the
  invocation stays valid in 0.12.0.
- `mutation-scope.xml` — the manifest the gate reads; unchanged.

## Proposed Approach

**Preferred**: widen the constraint to `^0.12.0`, run `dart pub get` and confirm
`0.12.0` resolves, then prove the 0.12.0 CLI still reads this repo's manifest
(`zmutation_gate --list-scope`) and that the commerce suite the sweep runs is
green. The full sweep is the nightly workflow's job (360-minute job); this
branch carries the CLI-level evidence.

**Paths likely to change**:
- `pubspec.yaml`

**Verification to run**:
- `dart pub get` → `zuraffa_mutation_gate 0.12.0` in the resolution.
- `dart run zuraffa_mutation_gate:zmutation_gate --list-scope` → the three
  scoped files, proving the CLI parses `mutation-scope.xml`.
- `dart test -j 2 test/v8/commerce` → green (the sweep's test command).

## Risks & Considerations

- A `0.x` minor can change the gate's CLI flags; `--list-scope` and a bounded
  survey of a scoped file exercise the paths this repo uses.
- The nightly sweep is the authority for a full mutation run; a local bounded
  run is evidence, not a substitute.

## Open Questions

- none
