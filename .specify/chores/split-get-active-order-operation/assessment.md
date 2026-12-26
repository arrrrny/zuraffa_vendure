# Chore Assessment: Split `get_active_order_operation.dart` (621 LOC) into ≤600-LOC part files

- **Slug**: split-get-active-order-operation
- **Created**: 2026-12-26
- **Source**: GitHub issue arrrrny/zuraffa_vendure#72 (chore, public repo)
- **Verdict**: in scope
- **Size**: small — one-file mechanical split into a library root + `part` files; zero public API / behavior / import-path change; no new dependencies.

## Report (verbatim or summarized)

Issue #72 asks for a 1-PR split of `lib/src/domain/entities/operations/get_active_order_operation.dart` (621 LOC) under the ecosystem's strict 600-LOC ceiling on hand-written `.dart` files. The root is the single library root (must stay so — zero public import paths / exported symbols / API signatures change). Cohesive sibling `part`/`part of` files go under `lib/src/domain/entities/operations/get_active_order_operation/` (target 200–500 LOC each, hard cap 600). New files must be registered in `mutation-scope.xml` / `mutation-weights.txt` (if committed) so mutation inventory stays covered. Verification: `wc -l`, `dart format --set-exit-if-changed`, `dart analyze --fatal-infos`, `dart run api_summary --check`, `dart test -j 2`. The PR ends with `Closes #72`.

## Summary

The file is a generated zuraffa codegen root: it holds the abstract `$ZorphyValue` type descriptors, the GraphQL document string, the APQ hash, and the `GraphqlOperation` descriptor, with `part 'get_active_order_operation.zorphy.dart';` pointing at the generated concrete implementations (45k LOC, never touched). Splitting the root into cohesive parts keeps the library root and every public symbol identical while bringing each file under the 600-LOC ceiling. It is a chore (pure refactor), not a bug or feature.

## Constitution Check

- Fleet rules honored: work in a `/tmp` clone (never `~/Developer`); test concurrency capped at `-j 2`; never merge a PR myself (the forklift pool owns merges); never hand-edit generated `.zorphy.dart` output (left untouched). The one generated file touched is the 621-LOC root, and only because the repo owner filed this chore requesting exactly that split; the heavy generated concrete part (`.zorphy.dart`) is not modified.
- Repo AGENTS.md: misfire rule (report zuraffa misfires upstream, work around, comment in code), pool owns the PR, `/tmp` clone, `-j 2` cap. All respected.

## Affected Paths

- `lib/src/domain/entities/operations/get_active_order_operation.dart` — becomes the library root: header, imports, `part` directives (to `.zorphy.dart` + new part files), and the shared constants; shrinks well under 600.
- `lib/src/domain/entities/operations/get_active_order_operation/` — NEW directory holding the cohesive `part` files (abstract type descriptors grouped by responsibility; the document/hash/descriptor constants).
- `mutation-scope.xml` — registration decision (see Open Questions).
- Untouched: `get_active_order_operation.zorphy.dart` (generated concrete), `exports.dart` (barrel already exports the root path — unchanged), all other ops.

## Proposed Approach

**Preferred**: Turn the root into a library that `part`s cohesive sibling files under `get_active_order_operation/`. Group the abstract `$ZorphyValue` descriptors by responsibility into 2–3 part files (order+addresses+summary; line/product-variant/asset/facet/option/tax hierarchy; surcharges/discounts/promotions/payments/fulfillments/history/shipping-lines/tax-summary), keep the GraphQL document + APQ hash + operation descriptor in the root (or a small constants part). All parts use `part of 'get_active_order_operation.dart';` and inherit the root's imports, so no import changes are needed. Move no logic, rename no public type, suppress no lint. Then register the new files per the manifest decision, run the exact acceptance commands, and ship a PR ending `Closes #72`.

**Alternatives**: (a) single part file holding all descriptors — simplest but ~596 LOC, within the 600 hard cap but above the 200–500 target and not "cohesive"; rejected in favor of 2–3 cohesive parts. (b) Move the constants into their own part — acceptable; kept in root only if it keeps the root readable and under cap.

**Paths likely to change**:
- `lib/src/domain/entities/operations/get_active_order_operation.dart` (root restructured)
- `lib/src/domain/entities/operations/get_active_order_operation/*.dart` (new part files)
- `mutation-scope.xml` (registration, per the decision below)

**Verification to run**:
- `wc -l` on root + every new part (all ≤600; new ones 200–500 target)
- `dart format --output=none --set-exit-if-changed .`
- `dart analyze --fatal-infos`
- `dart run api_summary --check`
- `dart test -j 2` (full suite once before the final push, per the brief's GOAL loop)
- Confirm zero public API/import-path change (root still exports the same symbols via `exports.dart`).

## Risks & Considerations

- **Generated root regeneration**: the root is written by `tool/generate_shop_api.dart` (zuraffa_codegen). There is NO regen-drift test in-repo, so the split passes all in-tree gates; a future manual regen could re-emit the monolithic root. Documented in the PR body; the issue itself scopes the split to this repo/file.
- **Part visibility / imports**: parts inherit the root library's imports; the abstract descriptors only reference `OrderType`, `CurrencyCode`, `LanguageCode`, `HistoryEntryType`, `AdjustmentType`, `AssetType`, and `zorphy_annotation` — all already imported in the root. No new imports needed if grouping stays within those.
- **mutation-scope.xml**: the manifest is scoped to hand-written commerce core (`lib/src/v8/commerce/*`) with a fixed `dart test -j 2 test/v8/commerce` command and its header says generated output is deliberately out of scope. The new files are parts of a generated root outside that layer and are swept by none of the manifest's commands, so adding them would contradict the manifest's design and potentially break the mutation gate. Recorded as a named reason in the PR body rather than a blind registration (see Open Questions).
- **API/behavior preservation**: the split is purely structural; the concrete `.zorphy.dart` (the real behavior) is untouched, so wire encoding/decoding, copyWith, lenses, and mock data are unchanged by construction. Verified by `api_summary --check` + full `dart test -j 2`.

## Open Questions

- [NEEDS CLARIFICATION: whether the generic acceptance line "register every new .dart file in mutation-scope.xml" applies here — the manifest is commerce-scoped and explicitly excludes generated output, and the new files are generated parts of the operation root swept by none of its commands. Decision: do not add generated parts to the commerce mutation manifest; record the named reason in the PR body and leave the issue checklist item explained rather than falsely ticked. Revisit if the repo later adopts a manifest that covers generated operation roots.]
