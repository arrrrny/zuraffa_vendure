# Revert — union-root-data-object-mock (zuraffa_codegen#1983, vendure issue #141)

Date: 2027-01-02

## What was reverted

`example/bin/src/req_domain_ops.dart`:
- removed the `untypedRoot` parameter and its branch from `checkOp`;
- deleted the `unionRootData` helper;
- replaced all 21 union-rooted `checkOp` `validData` with
  `<Op>DataMockData.single().toWire()` and dropped every `untypedRoot: true`;
- replaced the req12 drift probe (mock-throws / maybeSingle-null / manual Map
  cast) with a mock-seeding + `fromWire` round-trip;
- switched the req12/req13/req14 live-port assertions to read the typed union
  root field directly (`addedRoot is UpdateOrderItemsResultOrder`,
  `transitionRoot is TransitionOrderToStateResultOrder`,
  `loginRoot is NativeAuthenticationResultCurrentUser`) instead of asserting a
  raw `Map` and calling `decode<Root>FromGraphqlWire`;
- cleared the stale `WORKAROUND …#1983` returns on REQ-12/REQ-14 (REQ-13/REQ-15
  keep `#1983` — the json-scalar half remains valid).

`EXAMPLE_PLAN.md`:
- REQ-12 / REQ-14 status → `PASS`;
- REQ-13 / REQ-15 status → `WORKAROUND(#1983 json-scalar-object-mock)` (the
  remaining json-scalar usage only);
- gap row 329 (union-root) → marked resolved; gap row 330 (JSON scalar) left
  active.

`.workarounds/union-root-data-object-mock/workaround.md`: status → `reverted`,
`reverted_at: 2027-01-02`.

## Upstream fix

`zuraffa_codegen#1983` closed by PR #98 (merge `ca85553`); the vendure slice was
regenerated in that PR. Union-rooted mutation DTOs now type their root as the
emitted sealed union and `<X>DataMockData.single()` seeds it.

## Out of scope (deliberately untouched)

The json-scalar half of #1983 (`PaymentInputMockData`/`HistoryEntryMockData`
still throw; `AddPaymentToOrderVariablesMockData` etc.) and
`.workarounds/json-scalar-object-mock/`; `lib/`, `test/`, `tool/`, generated
files, CI.
