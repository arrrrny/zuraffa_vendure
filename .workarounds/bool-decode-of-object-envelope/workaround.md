---
slug: "bool-decode-of-object-envelope"
status: active
created: "2026-12-27"
reverted_at: ""
severity: high
owner_repo: "arrrrny/zuraffa_vendure"
issue_url: "https://github.com/arrrrny/zuraffa_vendure/issues/96"
issue_number: 96
files:
  - "lib/src/v8/commerce/vendure_auth.dart:64"
  - "lib/src/v8/commerce/vendure_customer.dart:81"
  - "example/bin/src/req_commerce.dart"
  - "example/bin/src/req_domain_ops.dart"
markers:
  - "WORKAROUND(bool-decode-of-object-envelope)"
---

# Workaround: `logout` and `deleteCustomerAddress` decoders compare the `{success}` envelope to `true`

## Why

- **Misfire symptom**: Against the envelope the SDK's own documents produce (`mutation Logout { logout { success } }`, `deleteCustomerAddress { ... on Success { success } }`), `VendureAuth.logout` returns `Ok(false)` on a successful logout and `VendureCustomer.deleteAddress` returns `Ok(false)` on a successful deletion. The decoders read `payload[...] == true` while `payload[...]` is `{success: true}`.
- **Command that failed**: `cd example && dart run` — the `package-example-build` REQ-14 `checkOp` over `logoutOperation` (its generated `LogoutData.logout` is the nested object), which exposed the facade decoders in REQ-08 and REQ-15.
- **Root cause**: `lib/src/v8/commerce/vendure_auth.dart:64` and `lib/src/v8/commerce/vendure_customer.dart:81` were written against a bare-`Boolean` shape and not updated when the documents moved to the `Success` envelope. The repo tests seed a bare `true` (`commerce_test.dart:232`, `commerce_domains_test.dart:296`), which the documents never produce, so the fake passes and every real server fails.
- **Why blocked now**: The fix belongs in `lib/`, which `package-example-build` must never edit to make an example pass (Hard Rule 1). Severity high: a consumer branching on either boolean misreads every success as a failure.

## What

- `example/bin/src/req_commerce.dart` (`req08AuthCustomerAndPolicyFacades`): the `logout` and `deleteCustomerAddress` seeds use the real `{success: ...}` envelope; the example asserts today's `false` result with a `WORKAROUND(bool-decode-of-object-envelope)` drift probe (it fails loudly once the decoders read the nested field) and confirms the bare-`Boolean` shape is the only one the decoders read.
- `example/bin/src/req_domain_ops.dart` (REQ-14, REQ-15): the generated `logoutOperation` / `deleteCustomerAddressOperation` `checkOp` wires use the real envelope, and the live delete probe asserts the DTO's `success` field (the generated descriptors are correct; only the facade decoders are wrong).
- `EXAMPLE_PLAN.md` Section 6: gap row → `arrrrny/zuraffa_vendure#96`; REQ-08 status `WORKAROUND(#96)`.

No test was skipped and no assertion relaxed; nothing under `lib/` or `test/` was touched.

Inline marker required at every workaround site:

```text
WORKAROUND(bool-decode-of-object-envelope): https://github.com/arrrrny/zuraffa_vendure/issues/96 — .workarounds/bool-decode-of-object-envelope/workaround.md
```

## Upstream / Tracking Issue

- **Issue**: https://github.com/arrrrny/zuraffa_vendure/issues/96
- **Owner repo**: `arrrrny/zuraffa_vendure`
- **Release / condition to unblock**: The fix lands on `master` (both decoders read the nested `success`; the two tests seed the real envelope and assert `true`). Same repo, so the revert can follow immediately after that merges.

## Proper Implementation Plan

1. In `lib/src/v8/commerce/vendure_auth.dart`, decode `logout` as `(payload['logout'] as Map<String, Object?>)['success'] == true` (typed `Err` for a missing or malformed envelope).
2. In `lib/src/v8/commerce/vendure_customer.dart`, decode `deleteCustomerAddress` the same way over its `Success` envelope.
3. Re-seed the two tests with the real envelope and assert `true`; add the document ↔ decoder agreement regression test from the issue.
4. Remove the `WORKAROUND(bool-decode-of-object-envelope)` markers and drift probes; assert `true` from the real envelope in the example.

## Exit Criteria

- [ ] `arrrrny/zuraffa_vendure#96` is closed and the corrected decoders are on `master`.
- [ ] Zero `WORKAROUND(bool-decode-of-object-envelope)` markers remain anywhere in the repository.
- [ ] The drift probes described in **What** are removed from the example, which asserts `true` from the real envelope.
- [ ] The two re-seeded tests and the new agreement regression test pass.
- [ ] `dart analyze --fatal-infos` and the repo's guard suite stay green; `zfa tdd verify` passes on the revert PR.
