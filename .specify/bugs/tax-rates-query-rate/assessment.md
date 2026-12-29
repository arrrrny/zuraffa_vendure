# Bug Assessment: getTaxRatesQuery selects non-existent TaxRate.rate

- **Slug**: tax-rates-query-rate
- **Created**: 2026-12-27T21:12:00Z
- **Source**: https://github.com/arrrrny/zuraffa_vendure/issues/94
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

Issue #94 (arrrrny/zuraffa_vendure, label `bug`, public repo). The document and
the decoder disagree on the field name for a tax rate's amount:

- `getTaxRatesQuery` (`lib/src/v8/commerce/vendure_commerce_operation.dart:22-42`)
  selects **`rate`** on every `taxRates.items` row.
- The Shop API SDL (`tool/fixtures/vendure-shop-api.graphql:1483-1494`) defines
  `TaxRate.value: Float!` — there is **no `rate` field** on `TaxRate`.
- The generated entity (`lib/src/domain/entities/types/tax_rate.dart`) declares
  `double get value;` — no `rate`.
- The decoder `_taxRegion` (`lib/src/v8/commerce/vendure_system.dart:128-139`)
  reads **`item['value']`** — the correct schema name.

Two consequences against a real Vendure server:

1. The query fails GraphQL validation: `Cannot query field "rate" on type
   "TaxRate"`, surfaced as a typed `Err(AppFailure)`.
2. Even with a server-side alias, a payload matching the document
   (`{rate: 20.0}`) would decode as `value: 0` for every region, because the
   decoder looks under `value`.

The suite does not catch it: `test/v8/commerce/commerce_test.dart:403-428`
seeds the fake with `'value': 20.0` (the key the decoder wants, not the key the
document asks for) and asserts only `name`/`zoneName`, never `value`.
`InMemoryVendureServer` does not validate documents against a schema, so the
mismatch is invisible.

## Symptom

`VendureSystem.getTaxRegions` builds a document that selects a non-existent
`TaxRate.rate` field. Against a real server the operation fails validation; the
in-memory fake masks it because it ignores the document and returns a seeded
payload keyed `value`. Expected: the document selects `value` so the query is
valid against the schema and the decoded region carries the real rate.

## Reproduction

1. Clone `arrrrny/zuraffa_vendure`, branch `fix/issue-94` at `origin/master`
   (HEAD `8551337`, vendure `8.0.0-dev.66`).
2. `lib/src/v8/commerce/vendure_commerce_operation.dart:29` selects `rate`;
   the SDL (`tool/fixtures/vendure-shop-api.graphql:1492`) and the generated
   entity (`tax_rate.dart`) define only `value`.
3. A regression test asserting every field selected by `getTaxRatesQuery` exists
   on the generated `$TaxRate` entity fails on the unfixed tree, naming `rate`.

Marked unknowns: none — the root cause is stated by the report and confirmed
against the SDL, entity, decoder, and the current tree.

## Suspected Code Paths

- `lib/src/v8/commerce/vendure_commerce_operation.dart:29` — the hand-written
  `getTaxRatesQuery` selects `rate`; should select `value`. (root cause)
- `lib/src/v8/commerce/vendure_system.dart:128-139` (`_taxRegion`) — reads
  `item['value']`; correct, must stay aligned with the fixed document.
- `lib/src/domain/entities/types/tax_rate.dart` — generated entity declares
  `double get value`; authoritative for the regression test.
- `tool/fixtures/vendure-shop-api.graphql:1483-1494` — SDL `type TaxRate` with
  `value: Float!` and no `rate`.
- `test/v8/commerce/commerce_test.dart:403-428` — the masked test (seeds
  `value`, asserts only name/zoneName).

## Root Cause Hypothesis

The hand-written `getTaxRatesQuery` was written against a wrong field name
(`rate`); the schema, the generated entity, and the decoder all use `value`.
The query string is the only artifact that disagrees, and the in-memory fake
does not validate documents, so nothing caught it. Confidence: high.

## Proposed Remediation

**Preferred**: change the single selection `rate` → `value` in
`getTaxRatesQuery` (`vendure_commerce_operation.dart:29`). No other file needs
to change — the decoder already reads `value` and the entity already exposes
`value`.

**Alternatives**: none needed; aliasing the document would only mask the bug
and still mismatch the decoder.

**Files likely to change**:
- `lib/src/v8/commerce/vendure_commerce_operation.dart` (the query, 1 token)
- `test/v8/commerce/commerce_test.dart` (strengthen the existing test to assert
  `regions.single.value == 20.0`; add the document↔entity regression test)

**Tests to add or update**:
- Strengthen "tax regions project the configured rates" to assert
  `regions.single.value == 20.0` and seed the key the document requests
  (`value` after the fix).
- New regression test: every direct field selected by `getTaxRatesQuery` in its
  `taxRates.items` selection set exists on the generated `$TaxRate` entity
  (document ↔ entity ↔ schema agreement). This is the red→green reproduction.

## Risks & Considerations

- Minimal blast radius: one query field name; the decoder and entity are
  already correct, so no API or behavior change beyond making the query valid.
- The in-memory fake does not validate documents — the regression test must
  inspect the document/entity directly (not rely on the fake) to stay red on
  the unfixed tree.

## Open Questions

- [NEEDS CLARIFICATION: none — the report and the tree agree on `value`.]
