---
slug: "union-root-data-object-mock"
type: "revert-assessment"
repo: "arrrrny/zuraffa_vendure"
upstream_issue: "https://github.com/arrrrny/zuraffa_codegen/issues/1983"
upstream_fix: "zuraffa_codegen PR #98 (merge ca85553) — mutation roots typed as the emitted sealed union; vendure slice regenerated in that PR"
issue: "arrrrny/zuraffa_vendure#141"
date: "2027-01-02"
---

# Assessment — revert the union-root-data-object-mock workaround (#1983, issue #141)

## Root cause (as recorded)

`zuraffa_codegen` emitted a mutation `*Data` DTO whose GraphQL root is a union as
typed `Object`, and its mock emitter refused to seed `Object`, so
`<X>DataMockData.single()` threw `UnsupportedError`. The example therefore
hand-composed wires and drift-probed the mock throwing. This was the
union-root half of `zuraffa_codegen#1983`.

## Why it is now stale

`zuraffa_codegen#1983` is CLOSED: PR #98 (merge `ca85553`) types the union root
as the emitted `<Root>Result` sealed union and regenerates the vendure slice.
`test/add_item_to_order_union_regression_test.dart` proves
`AddItemToOrderDataMockData.single()` seeds and round-trips through
`AddItemToOrderData.fromWire`. The workaround's premise (mock cannot seed) is
false, so the markers and hand-composed wires are stale.

## Scope of this revert (issue #141)

Revert ONLY the union-root half of #1983:
`example/bin/src/req_domain_ops.dart`, `EXAMPLE_PLAN.md`, and this workaround
record.

The **json-scalar half** of #1983 is NOT fixed upstream — `PaymentInputMockData`
and `HistoryEntryMockData` still throw for non-null JSON scalars, and so does
any mock nesting them. That half stays: `.workarounds/json-scalar-object-mock/`
and its markers/drift probes in `req_domain_ops.dart` are untouched (out of
scope).

## Remediation

None needed in this repo beyond the revert — the fix belongs to (and landed in)
`zuraffa_codegen`. This PR removes the now-false workaround so the example
exercises the typed union roots directly via the generated mocks.
