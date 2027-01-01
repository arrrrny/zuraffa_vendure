# Workaround: pin zuraffa_core to 8.0.0-dev.72 (dev.73 pipeline swallows Errors)

- **Slug**: core-dev73-pipeline-swallow
- **Opened issue**: https://github.com/arrrrny/zuraffa/issues/2689

## Why (misfire + root cause)
`zuraffa_core` **8.0.0-dev.73** added a terminal `on Object catch` in
`ZfaPipeline.run` (`lib/src/runtime/pipeline/zfa_middleware.dart`) that converts
**any** thrown object — including non-HTTP `Error`s such as `StateError` — into
`Err(AppFailure.from(error, stackTrace))`. That swallows transport `Error`s that
the vendure v8 client and its tests expect to propagate as throws.

The failing case: `test/v8/vendure_client_test.dart` →
"VendureClient network fallback: a non-HTTP Error from the transport propagates"
expects `throwsStateError` but receives
`Err<..., AppFailure>(UnexpectedFailure(message: Bad state: transport bug, ...))`.

dev.72's `ZfaPipeline.run` only caught `ZfaContextAbortedException` and
`AppFailure`, so `Error`s propagated (the test passed on dev.72). This is a
zuraffa_core regression, reported in #2689.

## What (this workaround, on the vendure branch)
- `pubspec.yaml`: pin `zuraffa_core` from `^8.0.0-dev.72` to exact
  `8.0.0-dev.72` so CI resolves the last-good version whose `ZfaPipeline.run`
  propagates non-HTTP `Error`s (the branch's dev.72 train).
- `api.txt`: footer version markers for the now-exactly-pinned `zuraffa_core`
  change from `(^8.0.0-dev.72)` to `(8.0.0-dev.72)` (the api-summary footer
  reflects the constraint; `zuraffa_graphql` stays `^`/caret). Body unchanged.
- No vendure source logic was changed; the test is fixed by avoiding the
  regressed core version, not by masking it.

## Proper implementation plan (once #2689 is fixed upstream)
1. Fix `ZfaPipeline.run` in zuraffa_core so the terminal catch does not convert
   non-HTTP `Error`s (narrow to `Exception`/`AppFailure`/abort, rethrow `Error`),
   restoring dev.72 propagation while keeping the typed-failure guarantee for
   `Exception`s.
2. In zuraffa_vendure, revert the `zuraffa_core` pin to `^8.0.0-dev.72` (or the
   fixed dev version), regenerate `api.txt` footer if the constraint changes, and
   drop this workaround.

## Exit criteria
- zuraffa_core ships a fix (non-HTTP `Error`s propagate through `ZfaPipeline.run`)
  and zuraffa_vendure's `test/v8/vendure_client_test.dart` passes on that core
  without the pin.
- This `.workarounds/` entry and the `WORKAROUND(...)` comment in `pubspec.yaml`
  are removed, and `zuraffa_core` returns to a caret constraint.