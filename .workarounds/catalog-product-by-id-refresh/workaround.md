---
slug: "catalog-product-by-id-refresh"
status: active
created: "2026-12-27"
reverted_at: ""
severity: medium
owner_repo: "arrrrny/zuraffa_vendure"
issue_url: "https://github.com/arrrrny/zuraffa_vendure/issues/95"
issue_number: 95
files:
  - "lib/src/v8/commerce/vendure_catalog.dart:192"
  - "example/bin/src/req_commerce.dart"
markers:
  - "WORKAROUND(catalog-product-by-id-refresh)"
---

# Workaround: `VendureCatalog.productById` silently drops its `refresh` parameter

## Why

- **Misfire symptom**: `catalog.productById(id, refresh: true)` serves the cached product instead of re-fetching. The port call count does not change, so a caller asking for a fresh product gets the stale one with no error.
- **Command that failed**: `cd example && dart run` — the `package-example-build` REQ-09 probe of `VendureCatalog.productById(refresh: true)`.
- **Root cause**: `lib/src/v8/commerce/vendure_catalog.dart:192-202` declares `bool refresh = false` but builds `vendureIntent(VendureCommerceOperation.productById, variables: {'id': id})` without `refresh: refresh`. Every sibling facade (`VendureSystem.activeChannel`, `VendureOrder.activeOrder`, `VendureCustomer.activeCustomer`, `VendureCustomer.currentUser`) forwards it; this one does not.
- **Why blocked now**: The fix belongs in `lib/`, which `package-example-build` must never edit to make an example pass (Hard Rule 1). No test covers `productById(refresh: true)`, so the suite is green while the parameter is dead.

## What

- `example/bin/src/req_commerce.dart` (`req09CatalogOrdersOutboxAndRepository`): the real refresh path is exercised through the public use case with the flag on the intent (`catalog.getProductById(vendureIntent(..., refresh: true), ctx)`), which is the behavior the convenience method should delegate to. A `WORKAROUND(catalog-product-by-id-refresh)` drift probe pins the defect — it asserts the convenience method does **not** re-fetch — so the example fails loudly once the fix lands and the marker is still present.
- `EXAMPLE_PLAN.md` Section 6: gap row for REQ-09 → `arrrrny/zuraffa_vendure#95`; Section 4 status `WORKAROUND(#95)`.

No test was skipped and no assertion relaxed; nothing under `lib/` or `test/` was touched.

Inline marker required at every workaround site:

```text
WORKAROUND(catalog-product-by-id-refresh): https://github.com/arrrrny/zuraffa_vendure/issues/95 — .workarounds/catalog-product-by-id-refresh/workaround.md
```

## Upstream / Tracking Issue

- **Issue**: https://github.com/arrrrny/zuraffa_vendure/issues/95
- **Owner repo**: `arrrrny/zuraffa_vendure`
- **Release / condition to unblock**: The fix lands on `master` (`productById` forwards `refresh: refresh`; a regression test asserts the re-fetch). Same repo, so the revert can follow immediately after that merges.

## Proper Implementation Plan

1. In `lib/src/v8/commerce/vendure_catalog.dart`, pass `refresh: refresh` into the `vendureIntent(...)` call inside `productById`.
2. Decide `getFacet`: either add a `facet(id, {refresh})` convenience method that forwards `refresh`, or document that callers use the `getFacet` use case with the flag on the intent.
3. Add a regression test: `productById(id, refresh: true)` increments `port.count('product')`; the plain call does not.
4. Remove the `WORKAROUND(catalog-product-by-id-refresh)` marker and the drift probe from the example; assert the convenience method re-fetches directly.

## Exit Criteria

- [ ] `arrrrny/zuraffa_vendure#95` is closed and the corrected `productById` is on `master`.
- [ ] Zero `WORKAROUND(catalog-product-by-id-refresh)` markers remain anywhere in the repository.
- [ ] The intent-level refresh call and drift probe described in **What** are removed from the example.
- [ ] The regression test asserting the re-fetch passes.
- [ ] `dart analyze --fatal-infos` and the repo's guard suite stay green; `zfa tdd verify` passes on the revert PR.
