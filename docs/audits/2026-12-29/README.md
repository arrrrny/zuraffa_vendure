# Oracle audit artifacts — `2026-12-29`

Two independent read-only Oracle audits of `arrrrny/zuraffa_vendure` at `7f0dc94` (origin/master
tip; 41 `lib/src/v8/` files / 10.9K LOC, 343 hand-written `lib/` files / 24K LOC, 23 test files,
example, tooling, specs, committed Vendure SDLs), run concurrently and graded with the same
rubric (`~/.brain-analysis`, round 5).

| Run | Model | Report | Issues filed |
| --- | --- | --- | --- |
| 1 | glm-5.4 | [`glm-5.4-report.md`](glm-5.4-report.md) | #107–#126 (20) + cross-repo `zuraffa_codegen#2179` |
| 2 | deepseek-v4.1-flash | [`deepseek-v4.1-flash-report.md`](deepseek-v4.1-flash-report.md) | #127–#145 (17 open; #138/#139 self-closed as already fixed on master) |

## What the audits found

- **The example runner is base-red at HEAD** (deepseek): `cd example && dart run` exits 1 at
  REQ-05 on the stale #94 drift probe — fixed upstream in PR #102 while the probe stayed.
- **Document ↔ schema ↔ decoder drift** (both): hand-written documents select strict subsets while
  decoders bind full-schema generated entities, so detail decoders fail on real server responses
  (`resetPassword` spreads a type absent from both SDLs and decodes `CurrentUser` as `Ok(false)`;
  `getShippingMethods`/`getPaymentMethods` decode `*Quote` answers with full entities;
  `activeOrder`/`productById`/`activeCustomer` have the same class of failure). deepseek proved
  it by generating document-exact wires through every decoder (M1–M8) and validating all 53
  documents against the merged SDL; glm kept an H1–H75 refutation ledger and ran 9 scratch probes.
- **Client/session lifecycle** (both): `VendureAuthSession` is unwired from the interceptor's
  header state; `logoutAndClear` leaves the identity caches; `stop()` can throw and leaks the
  owned HTTP client; per-request cancellation listeners leak; malformed `errors[]` entries throw
  raw `TypeError`.
- **Outbox / retry** (glm): `drainOutbox` retires a server-rejected mutation as pushed; HTTP 5xx
  is queued as an offline edit.
- **API**: `GraphqlOperation` collides with `zuraffa_graphql` under `v8.dart` (both runs filed
  the rename).

## Overlap note (dedup)

glm filed first at 17:52–18:01Z; deepseek's last pre-filing `gh issue list` ran at 17:52:31Z and
its batch was created at 18:07–18:17Z without a re-list, so **seven pairs duplicate the same
defect** (#127↔#107 resetPassword, #131↔#108 quote decode, #132↔#112 malformed errors,
#137↔#115 rename, #136↔#117 empty currencyCode, #144↔#118 conformance gate, #143↔#119 stale
docs). No cross-references exist either way. Treat the earlier number in each pair as canonical.

## Validation (both runs)

`dart analyze --fatal-infos` clean, `dart format` clean, 187/187 tests, API golden passes, last
completed CI green at `7f0dc94`; nightly mutation gate red for 8 nights on one survivor
(#111); `dart pub publish --dry-run` 0 warnings. 10/10 sampled anchors exact across both reports.

## Provenance

Read-only audits; no tracked file was modified. Extracted reports carry the model's own
Validation-run / Disproved / Not-verified sections verbatim.
