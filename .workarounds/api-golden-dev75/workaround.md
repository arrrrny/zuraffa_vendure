# Workaround: dev.75 ZfaWatch reorganization breaks api.txt goldens for caret consumers

- **Why (misfire + root cause):** merging arrrrny/zuraffa_vendure#168 exposed a red
  `test/api_surface_test.dart` when `zuraffa_core` resolves to 8.0.0-dev.75. dev.75
  moved `ZfaWatch` from `zfa_type_registry.dart` to `zfa_watch.dart`, so the api.txt
  golden (still expecting the old path) no longer matches. The PR branch had relaxed
  the dependency from master's exact pin `8.0.0-dev.72` to `^8.0.0-dev.72`
  (commit 7bc29e5/f903c74 "align ... train"), which silently adopts dev.75 and
  breaks the build. dev.73 additionally breaks vendure transport propagation
  (#2689/#2690), which is why master pins exactly.
- **What (files/symbols changed):** on the PR #168 branch, reverted
  `pubspec.yaml` `zuraffa_core` from `^8.0.0-dev.72` back to the exact pin
  `8.0.0-dev.72` and restored the master workaround comments, keeping the two
  #134 fix files. No api.txt regeneration (the pin avoids dev.75 entirely).
- **GitHub issue:** https://github.com/arrrrny/zuraffa/issues/2715
  (dev.75 reorganization breaking caret-consumer api.txt goldens)
- **Related:** acceptance follow-up #183; base-train regen chores #148/#89.
- **Proper implementation plan:** when the train is intentionally moved off the
  pin, regenerate api.txt for the target core version
  (`dart run api_summary --write`) and re-evaluate the exact pin vs caret — see
  #148/#89. Do not relax to caret without regenerating the golden.
- **Exit criteria:** api.txt regenerated for the intentionally-chosen core version,
  full suite green, and the pin/caret decision re-recorded in the PR/commit message;
  #2715 resolved or explicitly accepted.
