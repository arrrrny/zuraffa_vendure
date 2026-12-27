---
slug: "tax-rates-query-rate-field"
status: active
created: "2026-12-27"
reverted_at: ""
severity: medium
owner_repo: "arrrrny/zuraffa_vendure"
issue_url: "https://github.com/arrrrny/zuraffa_vendure/issues/94"
issue_number: 94
files:
  - "lib/src/v8/commerce/vendure_commerce_operation.dart:29"
  - "example/bin/src/reqs_commerce.dart"
markers:
  - "WORKAROUND(tax-rates-query-rate-field)"
---

# Workaround: `getTaxRatesQuery` selects `TaxRate.rate`, a field the schema does not define

## Why

- **Misfire symptom**: `VendureSystem.getTaxRegions` can never return a real rate against a Vendure server. The document it sends requests `rate` on every `taxRates.items` row, but the Shop API SDL (`tool/fixtures/vendure-shop-api.graphql:1483-1494`) defines `TaxRate.value: Float!` and no `rate`. A real server rejects the query at validation (`Cannot query field "rate" on type "TaxRate"`), and a payload shaped like the document would decode as `value: 0` because `_taxRegion` reads `item['value']`.
- **Command that failed**: `cd example && dart run` — the `package-example-build` REQ-05 probe of `VendureTaxRegion` against a seed shaped like the real schema.
- **Root cause**: `lib/src/v8/commerce/vendure_commerce_operation.dart:29` — the hand-written `getTaxRatesQuery` selects `rate`; the decoder (`lib/src/v8/commerce/vendure_system.dart:128-139`) and the generated `TaxRate` entity both use `value`.
- **Why blocked now**: The fix belongs in `lib/`, which `package-example-build` must never edit to make an example pass (Hard Rule 1). The repo test `commerce_test.dart:403-428` seeds `value` and never asserts the decoded rate, so the fake server (which does not validate documents) hides the drift.

## What

- `example/bin/src/reqs_commerce.dart` (`req05CommerceGatewayAndDecodeHelpers`): the `taxRates` seed uses the key the decoder and schema agree on (`value`), so the example exercises the real decoding path; a `WORKAROUND(tax-rates-query-rate-field)` comment sits on the seed and a probe pins the drift (document contains `rate`, not `value`) so the example fails loudly when the upstream fix lands without the marker being removed.
- `EXAMPLE_PLAN.md` Section 6: gap row for REQ-05 → `arrrrny/zuraffa_vendure#94`; Section 4 status `WORKAROUND(#94)`.

No test was skipped and no assertion relaxed; nothing under `lib/` or `test/` was touched.

Inline marker required at every workaround site:

```text
WORKAROUND(tax-rates-query-rate-field): https://github.com/arrrrny/zuraffa_vendure/issues/94 — .workarounds/tax-rates-query-rate-field/workaround.md
```

## Upstream / Tracking Issue

- **Issue**: https://github.com/arrrrny/zuraffa_vendure/issues/94
- **Owner repo**: `arrrrny/zuraffa_vendure`
- **Release / condition to unblock**: The fix lands on `master` (document selects `value`; the commerce test asserts `regions.single.value == 20.0`). It is in the same repo, so the revert can follow immediately after that merges.

## Proper Implementation Plan

1. In `lib/src/v8/commerce/vendure_commerce_operation.dart`, change the `taxRates.items` selection in `getTaxRatesQuery` from `rate` to `value`.
2. In `test/v8/commerce/commerce_test.dart` ("tax regions project the configured rates"), assert `regions.single.value == 20.0` and seed the key the document actually requests.
3. Add a regression test that pins every field selected by `getTaxRatesQuery` to a field on the generated `TaxRate` entity (document ↔ decoder ↔ schema agreement).
4. Remove the `WORKAROUND(tax-rates-query-rate-field)` marker from `example/bin/src/reqs_commerce.dart`, drop the drift probe, and re-seed the example from the corrected document's field name.

## Exit Criteria

- [ ] `arrrrny/zuraffa_vendure#94` is closed and the corrected `getTaxRatesQuery` is on `master`.
- [ ] Zero `WORKAROUND(tax-rates-query-rate-field)` markers remain anywhere in the repository.
- [ ] The `value`-keyed seed and drift probe described in **What** are removed from the example.
- [ ] The commerce test asserts the decoded rate and the new schema-agreement regression test passes.
- [ ] `dart analyze --fatal-infos` and the repo's guard suite stay green; `zfa tdd verify` passes on the revert PR.
