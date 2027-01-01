# Oracle whole audit — crux-alpha — 2026-12-31

Independent `@oracle-whole --tdd --engine --code-quality` run on `arrrrny/zuraffa_vendure`
@ `22f6108`. These five reports are the analysis-only artifact; machine ledgers
(`ISSUES.json`, `RUN_META.json`, scores, the TDD issue bundle and slice reports) are in the
`~/.brain-analysis` harvest. A concurrent run's same-date report is at the repository root
(PR #151); this folder keeps this model's independent output, mirroring the per-model layout
used for 2026-12-29 (PR #146).

Headline: fresh `dart pub get` resolves `zuraffa_core 8.0.0-dev.73` and is base-red
(api golden + one Error-propagation test) — #148; README sample references a non-existent
API — #150; keyword-escaped enum codecs — arrrrny/zorphy#1719. Scores: CQ 74.0/100 (raw 75.8),
TDD 74.0/100 (raw 82.9), both capped by the #148 urgent gate.
