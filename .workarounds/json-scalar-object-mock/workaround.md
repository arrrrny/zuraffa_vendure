---
slug: "json-scalar-object-mock"
status: active
created: "2026-12-27"
reverted_at: ""
severity: low
owner_repo: "arrrrny/zuraffa_codegen"
issue_url: "https://github.com/arrrrny/zuraffa_codegen/issues/1983"
issue_number: 1983
files:
  - "lib/src/domain/entities/types/payment_input.dart"
  - "lib/src/domain/entities/types/history_entry.dart"
  - "example/bin/src/req_domain_ops.dart"
markers:
  - "WORKAROUND(json-scalar-object-mock)"
---

# Workaround: non-nullable GraphQL `JSON` scalars map to `Object` and their generated mocks throw

## Why

- **Misfire symptom**: `PaymentInputMockData.single()` throws `UnsupportedError: PaymentInputMockData has no seedable value: metadata is Object, which this emitter cannot seed`; the same for `HistoryEntryMockData.single()` (`data` is `Object`). Any generated mock that nests them (`AddPaymentToOrderVariablesMockData`) throws with it.
- **Command that failed**: `cd example && dart run` — the `package-example-build` REQ-13 `checkOp` over `addPaymentToOrderOperation`, and REQ-15's `HistoryEntry` round-trip.
- **Root cause**: `zuraffa_codegen@8.0.0-dev.65` maps a non-nullable GraphQL `JSON` scalar to Dart `Object`, and the mock emitter refuses non-nullable `Object` fields. Nullable `JSON` (`customFields: Object?`) seeds as `null` and is fine. Unlike `union-root-data-object-mock`, the `Object` type is correct here (the field really is arbitrary JSON); the gap is emitter-side seeding. Second trigger recorded as a comment on `arrrrny/zuraffa_codegen#1983`.
- **Why blocked now**: The DTOs are generated; the fix belongs in the `zuraffa_codegen` mock emitter and a regeneration here. `package-example-build` must never edit `lib/` to make an example pass (Hard Rule 1).

## What

- `example/bin/src/req_domain_ops.dart` (`req13CheckoutShippingPayment`, `req15CustomerProfileAndAddresses`): the affected inputs are built from their trusted constructors with a small JSON literal (`PaymentInput.fromTrusted(method: ..., metadata: <String, Object?>{...})`, `HistoryEntry.fromTrusted(..., data: <String, Object?>{...})`) instead of the generated mock. A `WORKAROUND(json-scalar-object-mock)` drift probe asserts `PaymentInputMockData.single()` still throws, so the example fails loudly once the regenerated mock seeds and the marker is still present.
- `EXAMPLE_PLAN.md` Section 6: gap row → `arrrrny/zuraffa_codegen#1983` (comment); REQ-13 and REQ-15 statuses carry `WORKAROUND(#1983)` for both this and the union-root trigger.

No test was skipped and no assertion relaxed; nothing under `lib/` or `test/` was touched.

Inline marker required at every workaround site:

```text
WORKAROUND(json-scalar-object-mock): https://github.com/arrrrny/zuraffa_codegen/issues/1983 — .workarounds/json-scalar-object-mock/workaround.md
```

## Upstream / Tracking Issue

- **Issue**: https://github.com/arrrrny/zuraffa_codegen/issues/1983 (second-trigger comment)
- **Owner repo**: `arrrrny/zuraffa_codegen`
- **Release / condition to unblock**: A `zuraffa_codegen` release whose mock emitter seeds non-nullable `Object` (JSON) fields is published; this repo bumps its pin and regenerates, after which `PaymentInputMockData.single()` and `HistoryEntryMockData.single()` return values.

## Proper Implementation Plan

1. In `zuraffa_codegen`'s mock emitter, seed a non-nullable `Object` field with a small JSON literal (e.g. `<String, Object?>{}`) instead of throwing.
2. Publish; bump the `zuraffa_codegen` pin here and regenerate the vendure slice.
3. Remove the `WORKAROUND(json-scalar-object-mock)` markers and the drift probe; use the generated mocks for `PaymentInput`, `HistoryEntry` and `AddPaymentToOrderVariables`.

## Exit Criteria

- [ ] `PaymentInputMockData.single()` and `HistoryEntryMockData.single()` return values after regeneration.
- [ ] Zero `WORKAROUND(json-scalar-object-mock)` markers remain anywhere in the repository.
- [ ] The trusted-constructor inputs and drift probe described in **What** are removed from the example.
- [ ] `dart analyze --fatal-infos` and the repo's guard suite stay green; `zfa tdd verify` passes on the revert PR.
