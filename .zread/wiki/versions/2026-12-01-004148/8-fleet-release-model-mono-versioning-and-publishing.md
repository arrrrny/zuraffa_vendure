`vendure` is not versioned as a standalone library. It is one node in the **zuraffa fleet**, a set of packages that all carry the *same* version number at all times, and its release is therefore an act of fleet coordination rather than a local `pub publish`. This page documents that model end to end: where the single version number lives, what a bump commit is allowed to touch, how version semantics are applied in practice, what the changelog contract requires, and which artifacts must stay out of the published package for an isolated clone to resolve. The companion page [Contributing in the Fleet: Agent Rules, PR Pool, and Dependency Hygiene](9-contributing-in-the-fleet-agent-rules-pr-pool-and-dependency-hygiene) covers the human side — the review pool that owns the merge and the full dependency-hygiene rule; this page covers the release mechanics those rules converge on.

Sources: [PUBLISH.md](PUBLISH.md#L1-L7), [pubspec.yaml](pubspec.yaml#L1-L11)

## One Number for the Whole Fleet

The policy is stated in a single sentence and it is absolute: **every package in the zuraffa fleet shares one version number**. The repository's `PUBLISH.md` is a seven-line stub whose operative clause names both the mechanism and the invariant that makes it safe — bump the whole fleet with `../zuraffa/scripts/update_fleet.sh <version>`, and whenever a version is updated, the install guide in this repo's `README.md` **must** be moved to that release version *in the same change*. The script lives in the `zuraffa` core checkout that sits beside this repo in the fleet layout, which is why the path is relative; the sentence itself is truncated mid-clause after "— no", so the file documents intent rather than a complete procedure. The script is the single writer of the version number, and the README is treated as a second, derived copy of it that must not be allowed to drift.

Sources: [PUBLISH.md](PUBLISH.md#L6-L6), [README.md](README.md#L218-L230)

The fleet is real and named. The 7.6.1 changelog entry enumerates twelve packages that received a pana-recognized `example/README.md` in one coordinated pass — `zuraffa_observability`, `session`, `storage`, `graphql`, `minio`, `tui`, `ffi`, `vendure`, `flutter`, `inappwebview`, `ocr`, `purchase` — which is the clearest available picture of the fleet's membership and of the fact that a single concern (pub.dev score) is resolved across all of them at once rather than repo by repo.

Sources: [CHANGELOG.md](CHANGELOG.md#L1-L3)

```mermaid
flowchart LR
    A["arrrrny/scripts<br/>arrrrny/skills"] --> B["zuraffa/scripts/<br/>update_fleet.sh X.Y.Z"]
    B --> C["zuraffa<br/>(core)"]
    B --> D["zuraffa_vendure"]
    B --> E["... 10 more<br/>fleet packages"]
    C --> F["pubspec.yaml<br/>version: X.Y.Z"]
    D --> F
    E --> F
    F --> G["CHANGELOG.md<br/>## X.Y.Z - date"]
    F --> H["README.md<br/>install: ^X.Y.Z"]
```

The three artifacts on the right of that diagram are the entire published surface of the version: the manifest field, the changelog heading, and the install snippet. Everything else in a release commit is either a dependency constraint that had to move with the number or generated code that had to be regenerated because a codegen dependency moved.

Sources: [pubspec.yaml](pubspec.yaml#L1-L11), [CHANGELOG.md](CHANGELOG.md#L1-L3), [README.md](README.md#L28-L33)

## Anatomy of a Version Bump

Bump commits are uniform enough to be recognized by subject line alone: `chore(fleet): mono-version alignment to <version>`. The full commit body is a fixed template that restates the three invariants the script maintains — versions, the `zuraffa` constraint, and the `xml` override — and names the script as the author of the change. Comparing four consecutive bumps shows the shape precisely, and shows that the file set is not fixed: it is whatever the number's *cause* requires.

Sources: [CHANGELOG.md](CHANGELOG.md#L15-L19), [pubspec.yaml](pubspec.yaml#L31-L34)

| Commit | Version | Files touched | Why the set differs |
| --- | --- | --- | --- |
| `8eae9fa` | 7.4.1 | `CHANGELOG.md`, `pubspec.yaml` | Pure alignment: number + `zuraffa` constraint + changelog |
| `78b2423` | 7.5.0 | `CHANGELOG.md`, `pubspec.yaml` | Same, minor bump |
| `c4289b1` | 7.6.0 | `CHANGELOG.md`, `pubspec.yaml`, `current_user_channel.g.dart`, `current_user_channel.zorphy.dart` | Fleet-wide `zorphy`/`zorphy_annotation` raise to `^2.5.1` forced entity regeneration |
| `fa091ba` | 7.6.1 | `pubspec.yaml` only | Changelog and README had already landed in the preceding `docs(pana)` commit |

The 7.6.0 diff is the instructive one, because it shows a mono bump absorbing a *substantive* dependency change rather than only a number: `version` moved `7.5.0 → 7.6.0`, `graphql_plus` moved `^5.2.5 → ^5.3.0`, `zorphy_annotation` moved `^2.0.0 → ^2.5.1`, and the `zuraffa` constraint moved in lockstep to `^7.6.0`. Because the codegen dependency moved, two generated files under the entity tree changed with it — the mono bump is the commit that carries regeneration, not a separate one. The 7.6.1 pair is the degenerate case: the documentation commit landed first, so the alignment commit had nothing left to write but the manifest.

Sources: [pubspec.yaml](pubspec.yaml#L16-L23)

## Version Semantics in Practice

The fleet follows semantic versioning, but with one deliberate deviation that matters when you read the changelog: **a source-breaking change to the public port takes a MINOR bump, not a MAJOR one.** The `## Unreleased` block spells out the reasoning at the point where it widened `CustomOperations`' port — the change breaks any out-of-package implementer of `VendureDataSource` (`query`, `mutate`, `queryList`, `mutateWithHeaders` and `subscribe` all gained `required String? expectedDataType`, and `InMemoryVendureDataSource.script` became `Map<String?, dynamic>`), and the entry concludes: *"The widened public port takes a MINOR bump: 7.5.0 is released, so this lands as 7.6.0."* Breaking changes are labelled **BREAKING** in prose and still shipped on the minor track.

Sources: [CHANGELOG.md](CHANGELOG.md#L109-L118)

| Version | Date | Character of the release |
| --- | --- | --- |
| 7.6.1 | 2026-11-20 | Fleet pub.dev score pass; `example/README.md` across 12 packages; analyzer infos cleared |
| 7.6.0 | 2026-11-19 | Fleet release; `graphql_plus ^5.3.0` adopted; `zorphy` raised to `^2.5.1`, entities regenerated |
| 7.5.0 | 2026-11-15 | Signal-backed view-state template; listener cleanup; SEVERE logs carry cause |
| 7.4.2 | 2026-11-13 | Mono alignment; internal deps refreshed; `xml` override `7.1.0` |
| 7.4.1 | 2026-11-11 | Core adds `zfa` tunnel + MCP streamable-HTTP; whole fleet mono-aligned |
| 7.3.6 | 2026-11-02 | Paginated `__typename` normalization fix; mono alignment |
| 7.3.2 | — | The Zuraffa reimplementation, shipped under the same `vendure` package name |

The 7.3.x line is where the package's identity was established: 7.3.2 is the reimplementation itself, and 7.3.3 through 7.3.5 are consumer-reported hotfixes (headers-only `mutateWithHeaders`, nullable `CurrentUserChannel.code`, connection-check `fromJson: null`). That a *hotfix* cadence and a *fleet alignment* cadence coexist on the same number line is the practical consequence of mono versioning — a patch to one consumer's problem is expressed as a fleet-wide number.

Sources: [CHANGELOG.md](CHANGELOG.md#L134-L167)

## The Changelog Contract

`CHANGELOG.md` is newest-first, and each released version is a level-two heading of the exact form `## <version> - <YYYY-MM-DD>`. Entries are written as **fleet-level summaries**, not repo-local ones: the 7.6.0 and 7.5.0 entries lead with what changed in *other* packages (`zuraffa_observability`, core) before mentioning `zuraffa_vendure`, and the routine alignment line — *"Mono-version fleet alignment to X.Y.Z; internal dependencies refreshed; xml override 7.1.0"* — recurs verbatim as the closing bullet of the patch releases. When a release has no repo-local content, that one line *is* the entry.

Sources: [CHANGELOG.md](CHANGELOG.md#L5-L15)

Two structural anomalies are worth knowing before you write an entry, because both are live in the file today. First, the `## Unreleased` heading is **not at the top**: it sits at line 21, below 7.6.1, 7.6.0, 7.5.0, 7.4.2 and 7.4.1, and above 7.3.6. Second, its contents have already shipped — the `graphql_plus` fork migration it describes as pending is the `graphql_plus: ^5.3.0` that 7.6.0 records as adopted, and the `expectedDataType` port widening it says "lands as 7.6.0" is in 7.6.0. The block is therefore an orphaned working section that was never promoted into a dated heading, and it is the richest single source of *why* the 7.x transport behaves as it does (the `Bad state: Future already completed` root cause, the `queryRequestTimeout: null` decision, the barrel-reachability guard).

Sources: [CHANGELOG.md](CHANGELOG.md#L21-L118)

## Publishing: What Ships and What Must Not

The manifest is pub.dev-facing and complete: `name: vendure`, a one-line description naming the channel-aware scope, `homepage: https://zuraffa.com`, `repository` and `issue_tracker` under `arrrrny/zuraffa_vendure`, and four discovery `topics` (`vendure`, `commerce`, `graphql`, `flutter`). The SDK floor is `^3.13.1`. The 7.6.1 score pass is the direct investment in how this metadata plus a pana-recognized example renders on pub.dev — the fleet added `example/README.md` to twelve packages and cleared every analyzer info in `zuraffa` and `zuraffa_flutter` in one release.

Sources: [pubspec.yaml](pubspec.yaml#L1-L14), [CHANGELOG.md](CHANGELOG.md#L1-L3)

Three artifacts are deliberately kept *out* of the published graph, and each exclusion exists to keep a bare clone resolvable:

| Artifact | State | Reason |
| --- | --- | --- |
| `pubspec_overrides.yaml` | gitignored | Local sibling pin for `zuraffa`; committed overrides would pin a path and break an isolated `/tmp` clone at `dart pub get` (issue #9) |
| `pubspec.lock` | gitignored for the library (`!example/pubspec.lock` kept) | Dart's private-files guidance for library packages — the lock is not what ships, so the *declared* constraints must already match what resolved |
| sibling `dependency_overrides` | stripped by `build(fleet)` commits | `90d7e7c` removed a `zuraffa: path: ../zuraffa` block; the same strip recurs before each release |

Sources: [.gitignore](.gitignore#L1-L13), [README.md](README.md#L218-L230)

One override *is* committed, and it is fleet policy rather than local convenience: `dependency_overrides: xml: 7.1.0`, annotated in the manifest as pinning the latest `xml` so that graphs still transitively pulling the abandoned `minio` (which wants `xml 6.x`) resolve cleanly. Because the lockfile is gitignored for a library, this override plus the declared caret constraints are the only reproducibility guarantees a consumer inherits — which is exactly why the release-time constraint-alignment step exists.

Sources: [pubspec.yaml](pubspec.yaml#L31-L34)

There are no git tags in this repository. The release is identified by the manifest version and the changelog heading alone; `pub publish` is the terminal event, not a tag push.

Sources: [CHANGELOG.md](CHANGELOG.md#L1-L3), [pubspec.yaml](pubspec.yaml#L3-L3)

## The Release Sequence

The ordering below is the one the repository's own rules imply: hygiene first, then the scripted bump, then verification, then the pool-owned merge, then publish. The dependency-alignment step is a precondition rather than a formality — a manifest declaring `^7.3.8` beside a resolved `7.4.2` guarantees the next machine resolves something else, so the release you cut is not the release anyone else gets.

```mermaid
flowchart TD
    S([Release intent]) --> A["rm pubspec.lock<br/>dart pub get"]
    A --> B["Set every caret constraint<br/>to the resolved version"]
    B --> C{"dart pub outdated<br/>reports upgrades?"}
    C -- yes --> D["File chore issue<br/>names + current/available"]
    C -- no --> E["Draft CHANGELOG entry<br/>fleet-level summary"]
    D --> E
    E --> F["update_fleet.sh X.Y.Z<br/>from ../zuraffa/scripts"]
    F --> G["Confirm README install<br/>reads ^X.Y.Z"]
    G --> H["dart analyze<br/>dart test -j 2"]
    H --> I["Merge via forklift pool<br/>(never by hand)"]
    I --> J([pub publish])
```

| Step | Check | Failure mode it prevents |
| --- | --- | --- |
| Constraint alignment | Declared carets equal resolved versions | A release nobody else actually gets |
| Upgrade triage | `pub outdated` upgrades filed as a chore issue | A publish that is silently stale |
| Scripted bump | `update_fleet.sh` is the only writer of `version` | Two fleet packages disagreeing on a number |
| README parity | Install snippet equals the new version | The drift described below |
| Isolation | No sibling path override committed | `/tmp` clone failing `dart pub get` |
| Concurrency | `dart test -j 2` | Host starvation on the shared pool machine |

Sources: [AGENTS.md](AGENTS.md#L176-L215), [PUBLISH.md](PUBLISH.md#L6-L6)

**One drift is observable right now and is worth fixing in the next release change.** `PUBLISH.md` requires the README install guide to be moved to the release version in the same change, but the README's install block still reads `vendure: ^7.3.8` while the manifest reads `version: 7.6.1`. That is a three-minor-version gap between the documented install and the shipped artifact — precisely the failure the rule was written to prevent, and a concrete instance of why the README is treated as a derived copy of the manifest rather than free prose.

Sources: [README.md](README.md#L28-L33), [pubspec.yaml](pubspec.yaml#L3-L3), [PUBLISH.md](PUBLISH.md#L6-L6)

## Where to Go Next

If you arrived here to cut a release, the immediate next read is [Contributing in the Fleet: Agent Rules, PR Pool, and Dependency Hygiene](9-contributing-in-the-fleet-agent-rules-pr-pool-and-dependency-hygiene) — it owns the merge pipeline that must land the bump and the full upgrade-triage rule this page only touches at release time. To understand *why* the 7.x line carries the transport decisions recorded in the orphaned `Unreleased` block, read [Timeouts, Transient Retries, and Live Subscription Wiring](17-timeouts-transient-retries-and-live-subscription-wiring) and [Unified Failure Surface: Error Mapping and HTTP Diagnostics](16-unified-failure-surface-error-mapping-and-http-diagnostics). For the local commands the release sequence depends on, see [Local Toolchain: Code Generation, Analysis, and Test Commands](7-local-toolchain-code-generation-analysis-and-test-commands); for what the generated entity churn in a `zorphy` bump actually rewrites, see [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest).