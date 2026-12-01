This page is the operational manual for working on `zuraffa_vendure` on your own machine: the five shell commands that take a fresh clone to a green build, the four configuration files that shape how those commands behave, and the fleet rules that override your local preferences. Everything here is verifiable from the repository itself — no live Vendure server, no Flutter SDK, and no network access beyond `pub.dev` is required to complete the loop. Read this page after you have your first call working against the [In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource), because the test command below is what runs those scripted suites.

Sources: [README.md](README.md#L208-L216)

## The Loop at a Glance

The toolchain is a strict cycle, and the order is not negotiable: dependencies must resolve before code can be generated, code must be generated before analysis is meaningful (the generated part files are what the analyzer resolves against), and analysis must be clean before a test failure means anything. `build_runner` is the code generator — it runs the `zorphy` and `json_serializable` builders declared in `build.yaml` and writes the `.zorphy.dart` and `.g.dart` part files that every entity library `part`-includes. Because those files are outputs, the README's development block passes `--delete-conflicting-outputs` so a stale generated file from a previous run cannot shadow a fresh one.

```mermaid
flowchart TD
    A["dart pub get"] --> B["dart run build_runner build<br/>--delete-conflicting-outputs"]
    B --> C["dart analyze"]
    C --> D["dart format --set-exit-if-changed lib test"]
    D --> E["dart test -j 2"]
    E -->|red| C
    D -->|diff| D
    B -.->|"regenerates"| B
```

Four files configure that loop, and each one is read by a different command — knowing which file owns which behavior is most of the debugging.

| File | What it controls | Read by |
|---|---|---|
| `pubspec.yaml` | SDK floor, direct dependencies, dev dependencies (builders + `test` + `lints`), the fleet `xml` override | `dart pub get`, every command |
| `build.yaml` | Which builders run, which paths they generate for, `json_serializable` options | `build_runner` only |
| `analysis_options.yaml` | Which lint set applies, which directories the analyzer skips | `dart analyze`, `dart fix`, the IDE |
| `dart_test.yaml` | Color, concurrency, per-test timeout, retries | `dart test` only |

Sources: [build.yaml](build.yaml#L1-L20), [analysis_options.yaml](analysis_options.yaml#L14-L22), [dart_test.yaml](dart_test.yaml#L1-L9), [pubspec.yaml](pubspec.yaml#L13-L34)

## Step 1 — Resolve Dependencies

Start every session with `dart pub get`. This is not optional bookkeeping in this repo: the package's `pubspec.yaml` and the locally resolved package config can drift apart, and a stale resolution is the kind of failure that looks like a code bug. The SDK floor is Dart `^3.13.1`, and the direct dependency set is deliberately small — `get_it` for service location, `graphql_plus` for transport, `http`, `json_annotation`, `meta`, `zorphy_annotation`, and `zuraffa` itself at the fleet mono version.

Sources: [pubspec.yaml](pubspec.yaml#L13-L23)

A bare clone resolves **hosted** `zuraffa` from pub.dev; no sibling checkout is needed. If you do want to develop against a local `zuraffa` checkout in the fleet layout (`~/Developer/zuraffa` beside this repo), the pin goes in an **untracked** `pubspec_overrides.yaml`, never in the committed `pubspec.yaml` — a committed path pin breaks `dart pub get` at step one for anyone cloning into `/tmp`, and there is a regression test that fails if you try.

Sources: [README.md](README.md#L218-L230), [isolated_clone_resolution_test.dart](test/isolated_clone_resolution_test.dart#L5-L33), [.gitignore](.gitignore#L10-L13)

Note also that `pubspec.lock` is gitignored for this library package, so the lockfile on your disk is yours alone — the fleet's release rule is that the *declared* constraints must be aligned to what actually resolved before publishing, which is a release-time concern rather than a daily one.

Sources: [.gitignore](.gitignore#L5-L8), [AGENTS.md](AGENTS.md#L176-L189)

## Step 2 — Generate the Entity Vocabulary

Run the generator with the flag the README pins:

```sh
dart run build_runner build --delete-conflicting-outputs
```

`build.yaml` enables exactly three builders against `lib/src/**` and `test/**`: `zorphy:zorphy` (the entity implementation generator), `json_serializable` (the JSON codec), and `source_gen:combining_builder` (which merges the two outputs into the part files). The `json_serializable` options are the ones that shape the wire surface: `explicit_to_json: false`, `include_if_null: false`, and `generic_argument_factories: true`.

| Builder | Output suffix | Current count in `lib/` |
|---|---|---|
| `zorphy:zorphy` | `.zorphy.dart` | 179 |
| `json_serializable` | `.g.dart` | 198 (179 entities + 19 sealed unions) |

Sources: [build.yaml](build.yaml#L1-L20), [order.dart](lib/src/domain/entities/order/order.dart#L16-L24)

The generated files announce themselves and defend themselves: each `.zorphy.dart` opens with `// dart format width=80` plus `ignore_for_file` directives, and each `.g.dart` opens with `GENERATED CODE - DO NOT MODIFY BY HAND`. The repository rule is absolute — **generated code is never hand-edited**; if the output is wrong, the fix belongs upstream in `zorphy`, and `zfa build` is the sanctioned regeneration entry point.

Sources: [order.zorphy.dart](lib/src/domain/entities/order/order.zorphy.dart#L1-L10), [order.g.dart](lib/src/domain/entities/order/order.g.dart#L1-L8), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L213-L215)

One historical landmine is worth knowing before you experiment with entity form. Zorphy form and `@JsonSerializable` fallback form cannot be **mixed** across files in one build: `json_serializable` throws `InvalidType` when a fallback-form entity references a Zorphy-generated class from another library (zuraffa issue #272, reproduced in this toolchain). All 179 entities therefore stay on one form, and the 41 scalar-only leaf entities are flagged as future candidates in the manifest.

Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L373-L394)

## Step 3 — Analyze and Format

```sh
dart analyze
dart format --set-exit-if-changed lib test
```

`analysis_options.yaml` includes `package:lints/recommended.yaml` — the strict set that also enforces a single idiomatic style — and excludes `build/**` plus the platform scratch directories (`android/`, `ios/`, `windows/`, `macos/`, `linux/`) so generated output and platform noise never reach your diagnostics. `dart analyze` covers the whole package including root-level scripts, whereas `dart format` is deliberately scoped to `lib test`, which is why an untracked scratch probe at the repository root does not gate the format check.

Sources: [analysis_options.yaml](analysis_options.yaml#L1-L22), [README.md](README.md#L208-L216)

When analysis reports mechanical noise, `dart fix --apply` is the fleet-sanctioned first pass; the recorded cleanup in this repo resolved 182 issues across 28 files that way (`unnecessary_non_null_assertion`, `annotate_overrides`, `unused_import`, `unnecessary_string_interpolations`) before the remaining doc-comment issues were fixed by hand.

Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L405-L420)

## Step 4 — Run the Suite Offline

```sh
dart test -j 2
```

The suite is pure Dart and asserts against the scripted in-memory adapter — no server, no network, no platform channel — so it runs on a disconnected machine. `dart_test.yaml` supplies the runner defaults, and it is generated by `zfa setup`, which is why its header looks the way it does.

| Key | Value in this repo | Effect |
|---|---|---|
| `color` | `true` | ANSI color in output |
| `concurrency` | `4` | Default job count for `dart test` |
| `timeout` | `30s` | Per-test timeout |
| `retry` | `0` | No automatic re-runs |
| `pause_after_load` | `false` | No debug pause |

Sources: [dart_test.yaml](dart_test.yaml#L1-L9), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L127-L139)

**The `-j 2` flag is a fleet guard, not a style choice.** An un-capped test fan once starved the shared host's services (load 260), so the fleet caps concurrency at 2 and requires the flag to be passed explicitly every time. Two consequences follow: the flag **overrides** the `concurrency: 4` in `dart_test.yaml`, and `flutter test` cannot be constrained by that file at all — it ignores `dart_test.yaml` entirely and takes only `--concurrency=2`.

Sources: [AGENTS.md](AGENTS.md#L154-L174)

To iterate on one seam instead of the whole suite, name the file (the same flag rules apply):

```sh
dart test test/facade_suite_test.dart -j 2
dart test test/graphql_datasource_suite_test.dart -j 2
```

Sources: [facade_suite_test.dart](test/facade_suite_test.dart#L1-L6), [barrel_transport_surface_test.dart](test/barrel_transport_surface_test.dart#L1-L12)

## What "Green" Actually Looks Like

The acceptance bar for this repo is three commands, not one: `dart test -j 2` passing, `dart analyze` reporting `No issues found!`, and `dart format` reporting no changes. That bar has been met and recorded — the analyzer reached zero errors, zero warnings, zero infos after the legacy freezed tree was deleted and `dart fix --apply` was run. The historical test log is instructive for beginners because it separates *SDK defects* from *environment defects*: 155 passed, 1 skipped, 11 failed, where every failure traced to a sandbox instance without subscriptions, a reset singleton, or hardcoded IDs — never to the generated code.

Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L213-L220), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L399-L449)

| Symptom | Likely cause | Fix |
|---|---|---|
| `dart pub get` fails resolving `path: ../zuraffa` | A committed path pin | Move it to an untracked `pubspec_overrides.yaml` |
| `InvalidType` from `json_serializable` | Mixed Zorphy / fallback entity forms (zuraffa #272) | Keep all entities on one form; regenerate |
| Stale generated behavior after a schema change | Outputs not rebuilt | Re-run `build_runner build --delete-conflicting-outputs` |
| Analyzer flags a root-level scratch script | `dart analyze` covers the whole package | Scope formatting to `lib test`; delete scratch files |
| `dart pub upgrade` changes nothing | A constraint or transitive pin holds it | Widen the constraint; file the chore issue |
| Tests pass locally, starve the host in CI | Missing concurrency flag | Always pass `-j 2` / `--concurrency=2` |

Sources: [isolated_clone_resolution_test.dart](test/isolated_clone_resolution_test.dart#L11-L21), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L386-L394), [AGENTS.md](AGENTS.md#L204-L211)

Two hygiene rules frame the whole loop. Work in a `/tmp` clone rather than `~/Developer`, and never merge your own pull request — the forklift pool owns review, fixes, and merge. Both rules exist because the toolchain's guarantees (isolated resolution, capped concurrency, reviewed merges) only hold when the workflow around it holds.

Sources: [AGENTS.md](AGENTS.md#L40-L60), [AGENTS.md](AGENTS.md#L136-L152)

## Where to Go Next

Now that the loop is yours, the natural next reads are the offline testing model that the test command exercises — [Scripted Testing with the In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource) — followed by [Test Suite Map: What Each Suite Pins Down](26-test-suite-map-what-each-suite-pins-down) to learn which file guards which seam. For what the generator actually produces and how to read it, see [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest). When you are ready to ship, the release rules that govern the version bump live in [Fleet Release Model: Mono Versioning and Publishing](8-fleet-release-model-mono-versioning-and-publishing), and the contribution rules that govern your pull request live in [Contributing in the Fleet: Agent Rules, PR Pool, and Dependency Hygiene](9-contributing-in-the-fleet-agent-rules-pr-pool-and-dependency-hygiene).