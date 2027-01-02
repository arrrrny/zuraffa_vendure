# Workaround Revert Assessment: `logout`/`deleteCustomerAddress` bool-envelope decoders

- **Slug**: bool-decode-of-object-envelope
- **Assessed**: 2027-01-02T10:20:00Z
- **Workaround Record**: ./workaround.md
- **Issue**: https://github.com/arrrrny/zuraffa_vendure/issues/96 (`CLOSED`)
- **Verdict**: ready

## Current State

- Markers found: 4
  - `example/bin/src/req_commerce.dart:1849` (`WORKAROUND(bool-decode-of-object-envelope)` logout block)
  - `example/bin/src/req_commerce.dart:1858` (`'Drift probe (#96): ...'` logout assertion)
  - `example/bin/src/req_commerce.dart:2022` (`WORKAROUND(bool-decode-of-object-envelope)` deleteAddress block)
  - `example/bin/src/req_commerce.dart:2040` (`'Drift probe (#96): ...'` deleteAddress assertion)
- Files inspected: `example/bin/src/req_commerce.dart` (both blocks), `lib/src/v8/commerce/vendure_auth.dart:64-79`,
  `lib/src/v8/commerce/vendure_customer.dart:78-86`, `lib/src/v8/commerce/vendure_commerce_decode.dart` (`commerceField`/`commerceObject`),
  `test/v8/commerce/commerce_test.dart`, `test/v8/commerce/customer_auth_documents_test.dart`, `EXAMPLE_PLAN.md`,
  `.workarounds/bool-decode-of-object-envelope/workaround.md`.
- The `#96` markers live **only** in `req_commerce.dart`; `req_domain_ops.dart` mentions `#96` in comments only (no marker, no drift-probe string) and is out of scope.

## Upstream / Unblock Check

- Issue #96 is **CLOSED** (2026-12-27T21:53:07Z); PR #101 is **MERGED** (merge commit `b564e19f9806ca18c8294ad2a85d52b7cb774e06`).
- The fix is in tree: `vendure_auth.dart:64-73` reads `commerceField(payload,'logout')['success']` and throws `vendure.boundary` for a non-bool;
  `vendure_customer.dart:78-86` decodes `success['success'] == true`. Unit tests already expect the envelope (`commerce_test.dart:694-706`,
  `customer_auth_documents_test.dart:100-110`).
- The brief's finding path cited commit `da6357e`; the real merged commit is `b564e19f` (`da6357e` does not exist on the remote).
  Correction recorded here per the ground-truth rule.

## Constitution Check

- Honor the repo rule that `lib/` is generated/consumer-owned and the example must never edit `lib/` to pass: the revert only
  changes example expectations + tracking docs; `lib/`/`test/` are untouched.
- No gate widened; no assertion weakened (the flip is a corrected expectation, verified red→green on the two stale probes).

## Revert & Proper Implementation Plan

1. `example/bin/src/req_commerce.dart` logout block: drop the marker + stale `false` drift probe; assert `true` from the real
   `{success:true}` envelope; keep the session-cleared assertion and the `{'success':false}` → `false` case; assert the bare
   `true` wire now yields `Err` with `code == 'vendure.boundary'`.
2. `example/bin/src/req_commerce.dart` deleteAddress block: same treatment (`true`/`false`/bare-`true`→boundary).
3. Record the revert: `assessment.md` (this file), `revert.md`, `verify.md`; keep the directory; update `workaround.md`
   frontmatter to `status: reverted` + `reverted_at` and tick the exit criteria that pass.
4. `EXAMPLE_PLAN.md`: REQ-08 → `PASS`; section-6 gap row → resolved (naming #140 / PR #101 `b564e19`).

## Risks & Exit Criteria

- Risk: none to `lib/`/`test/` (untouched). The example flip is a corrected expectation backed by the fixed decoders and green unit tests.
- Exit criteria (tracked in `workaround.md`): issue closed + decoders on master (yes); zero markers in `lib test example` (verified clean);
  drift probes removed, example asserts `true` from the real envelope (verified); re-seeded unit tests + agreement test pass (green);
  `dart analyze --fatal-infos` + guard suite green (see `verify.md`).