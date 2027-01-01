# Workaround: pin zuraffa_core to dev.72 to avoid the dev.73 ZfaPipeline catch-all

- Slug: vendure-dev73-pipeline-catchall
- Date: 2027-01-01
- Repo: arrrrny/zuraffa_vendure (PR #152, branch fix/issue-149, fix commit d599ac8)
- Upstream issue: https://github.com/arrrrny/zuraffa/issues/2690

## Why (misfire + root cause)
The vendure test `network fallback: a non-HTTP Error from the transport propagates`
failed on CI (run 53075074028, jobs "dart / test" and "coverage floor, commerce 80%,
API surface"): the transport's `StateError` did not reach the caller as a throw but
came back as `Err(UnexpectedFailure(message: "Bad state: transport bug", ...))`.

Root cause: zuraffa_core 8.0.0-dev.73 added a catch-all to `ZfaPipeline.run`
(`on Object catch (error, stackTrace) => Err(AppFailure.from(error, stackTrace))` in
`lib/src/runtime/pipeline/zfa_middleware.dart`) that converts non-AppFailure handler
exceptions into `Err(UnexpectedFailure)`. dev.72's pipeline only caught
`ZfaContextAbortedException` and `AppFailure`. `VendureClient._send` does not catch
the transport `StateError` (StateError is not an `Exception`, so its `on Exception`
clauses don't catch it), so it reaches the pipeline, which swallows it into a typed
failure. Reported upstream: arrrrny/zuraffa#2690.

## What (exact changes)
- `pubspec.yaml`: `zuraffa_core: ^8.0.0-dev.72` -> `zuraffa_core: 8.0.0-dev.72`
  (pin to the branch's aligned dev.72 train, which lacks the catch-all). The pubspec
  "Pinned exactly" comments said exact but the constraints were carets, allowing CI
  to float to dev.73 (and zuraffa_codegen to dev.74).
- `api.txt`: 17 zuraffa_core version annotations `(^8.0.0-dev.72)` ->
  `(8.0.0-dev.72)` to match the exact pin. All symbols (including `toWire`, 1019
  entries) and the 3 zuraffa_graphql caret annotations are unchanged.

Deliberately NOT changed: zuraffa_graphql / zuraffa_codegen constraints (left caret).
Pinning zuraffa_codegen to 72 removes `toWire` from the api surface (verified — the
regen dropped 125 toWire entries), so it is intentionally left at its resolved 74,
and graphql resolves to 72 as before.

## Proper implementation plan
1. arrrrny/zuraffa decides on the dev.73 catch-all (revert/relax so non-AppFailure
   exceptions propagate, or confirm the typed-contract intent and update dependents).
2. When zuraffa_core publishes a fix (or the contract is confirmed and the vendure
   test is intentionally updated to it), re-evaluate the pin: unpin zuraffa_core (or
   move to the fixed dev) and re-run the network-propagation test + api surface.
3. Remove this workaround and the `WORKAROUND(...)` comment once the pin is no
   longer needed.

## Exit criteria
- zuraffa_core publishes a version without the over-broad catch-all (or confirms the
  intended contract and the vendure test is intentionally updated to it), AND
- the vendure "network fallback ... propagates" test passes on the unpinned/fixed core,
  AND
- api_surface stays green,
at which point remove the zuraffa_core pin (and this workaround) and re-run CI.
