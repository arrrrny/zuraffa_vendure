`zuraffa_vendure` is not contributed to like a standalone repository. Three rule families sit *above* the code and decide how a change actually lands: the **agent rule stack** in `AGENTS.md`, the **forklift pool** that owns every pull request from review to merge, and the **dependency hygiene** contract that keeps a bare clone resolvable and a release honest. This page documents those three families — what each rule says, why it exists, and what a contributor must do differently because of it. The local build loop itself is covered in [Local Toolchain: Code Generation, Analysis, and Test Commands](7-local-toolchain-code-generation-analysis-and-test-commands), and the mono-version release mechanics in [Fleet Release Model: Mono Versioning and Publishing](8-fleet-release-model-mono-versioning-and-publishing).

Sources: [AGENTS.md](AGENTS.md#L1-L18), [README.md](README.md#L208-L216)

## The Rule Stack: Fleet File First

Every rule in this repository's `AGENTS.md` is subordinate to a fleet-level file. The file opens with a machine-readable pointer block (`fleet-agents-pointer:begin` … `end`) whose instruction is unambiguous: **load and follow `~/.agents/AGENTS.md` first**, the rules file every machine carries, synced from `arrrrny/skills` — the single source of truth — by `sync-skills` inside `kimi-code-update`, three times a day. The local file is a *delta*, not a competing authority: where the two disagree, the fleet file wins **unless the local file is more restrictive for this repo**. That asymmetry is deliberate — a repository may tighten a fleet rule, but it may never loosen one.

Sources: [AGENTS.md](AGENTS.md#L1-L16)

The fleet file owns the rules that must be identical everywhere, and the pointer block enumerates them so a contributor knows what is *not* locally negotiable. Future fleet-wide changes are made **once**, in that file, never by editing every repository — which is why a contributor who wants a fleet rule changed should not open a PR against this repo's `AGENTS.md` at all.

| Fleet-owned rule | What it requires of a contributor |
|---|---|
| **Skills-sync rule** | Every merge-PR task must check the repo's exposed skills; exported-behavior changes create or update them and auto-PR to `arrrrny/skills` |
| **English-only response rule** | All responses, including agent output, are written in English |
| **GitHub account spelling** | `arrrrny` = `a` + exactly four `r`'s + `ny` |
| **Machine bootstrap contract** | `arrrrny/scripts` + `arrrrny/skills` are the bootstrap pair |

Sources: [AGENTS.md](AGENTS.md#L1-L16)

```mermaid
flowchart TD
    F["~/.agents/AGENTS.md<br/>synced from arrrrny/skills<br/>3x per day"] --> R["repo AGENTS.md<br/>local delta layer"]
    R --> D{"do the two disagree?"}
    D -- no --> A([apply both])
    D -- yes --> M{"is the local rule<br/>MORE restrictive?"}
    M -- yes --> A
    M -- no --> F
```

The practical consequence is that the local file is where *this* repository's character lives: the misfire rule, the pool rule, the dependency rules, the `/tmp` clone rule, the concurrency guard, and the dependency-bump rule. Each of the following sections is one of those local deltas.

Sources: [AGENTS.md](AGENTS.md#L18-L20)

## The Misfire Rule: Stop, Report, Work Around, Annotate

The first substantive rule in the file is marked **HARD, NON-NEGOTIABLE — HARDCODED TOP RULE**, and it takes precedence over every other rule in the stack. A *misfire* is any test failure, compilation error, runtime crash, or unexpected output. On the first one, the contributor stops immediately — no retry loops, no rationalizing the failure away, no pushing past it to "finish the task". The rule then forks on ownership: a misfire **related to zuraffa** is reported to the `arrrrny/zuraffa` GitHub with the failing command, expected versus actual output, and the root cause; a misfire **related to the repo itself** is reported to that repository's GitHub with full details. Either way, work continues with a workaround — skip the failing test, take an alternative approach, or mock the failing component — and a code comment records the workaround and links the issue.

Sources: [AGENTS.md](AGENTS.md#L20-L38)

```mermaid
flowchart TD
    A([misfire detected]) --> B["STOP immediately<br/>first failure only"]
    B --> C{"zuraffa-related?"}
    C -- yes --> D["report to arrrrny/zuraffa<br/>command + expected vs actual + root cause"]
    C -- no --> E["report to this repo's GitHub<br/>full details"]
    D --> F["continue with a workaround<br/>skip / alternative / mock"]
    E --> F
    F --> G["comment in code<br/>workaround + issue link"]
    G --> H([task proceeds])
```

The rule's value is not bureaucratic. A swallowed misfire is a defect that ships: the workaround exists precisely so the task can finish *while the defect is owned by an issue and a comment*, rather than being rediscovered by the next contributor or by a consumer in production.

Sources: [AGENTS.md](AGENTS.md#L30-L37)

## The PR Pool: Three Tasks, One Sanctioned Path

Every pull request in these repositories is reviewed by the **forklift pool** (`arrrrny/forklift`, the local PR-review pipeline). It mints exactly three tasks, in this order, and that chain is the *only* sanctioned route from "PR opened" to "PR merged": `PR review <repo>#<n>` posts the automated review's actionable findings on the PR; `Apply review fixes <repo>#<n>` runs one fixes round and pushes it onto the PR's branch; `Merge PR <repo>#<n>` performs the merge and **refuses while reviewer findings are still unaddressed**.

Sources: [AGENTS.md](AGENTS.md#L40-L53)

The repository's own history shows the chain's fingerprints. Fixes-round commits are authored by `zuraffa-review[bot]` under a fixed subject — `fix: address review comments on #18`, `#16`, `#14`, `#5`, `#3` — and each is followed by a merge commit of the form `Merge pull request #N from arrrrny/<branch>`. The bot's commit is the second stage; the merge commit is the third. Nothing in between is a human decision to merge.

Sources: [AGENTS.md](AGENTS.md#L48-L53)

```mermaid
flowchart TD
    A([PR opened]) --> B["PR review repo#n<br/>posts actionable findings"]
    B -->|findings open| B
    B -->|findings addressed| C["Apply review fixes repo#n<br/>one fixes round on the branch"]
    C --> D{"reviewer satisfied?"}
    D -- no --> B
    D -- yes --> E["Merge PR repo#n<br/>refuses while findings are open"]
    E --> F([merged])
    G([hand merge]) --> H["fixes task killed by closed-PR guard<br/>findings dropped, nobody owns them"]
```

**Never merge or close a PR by hand, and never merge one because it "looks finished".** The rule explains the failure mode with unusual precision: a hand merge lands the code while findings are still open, the pool's fixes task is then killed by its **closed-PR guard** — the dispatcher log says `…#<n> is closed — cancelled, no agent started` — and every finding the review posted is dropped with nobody to own it. That is not a review; it is a race the pipeline cannot win.

Sources: [AGENTS.md](AGENTS.md#L55-L60)

## Reading the Pool for State

The pool's task rows are the source of truth, **not the PR page**. The rule is explicit: wait for the pool, and read the pool for the state. The board is a loopback HTTP endpoint, IPv4-only — never `localhost` — and one row is minted per stage:

```bash
# the pool's board — loopback, IPv4-only (never `localhost`)
curl -s http://127.0.0.1:8888/tasks \
  | jq -r '.[] | select(.title | test("PR review|Apply review fixes|Merge PR")) \
          | [.title, .status, .id] | @tsv'
```

Sources: [AGENTS.md](AGENTS.md#L62-L70)

Each row's `status` is one of a fixed vocabulary, and the vocabulary is what turns "waiting" into an observable state rather than a guess. The PR is **done when the `Merge PR <repo>#<n>` row reads `done`** — no other signal counts.

| Status | Meaning for a contributor |
|---|---|
| `queued` | Minted, waiting for a lane; the only state a claim CAS can win |
| `locked` | Held by an unmet declared dependency (see the next section) |
| `running` | An agent is on it |
| `done` | Stage complete; `Merge PR … done` is the terminal condition |
| `failed` | The stage errored — read the row's `errorMessage` |
| `needsInput` | The agent is blocked on a human answer |
| `cancelled` | Killed, typically by the closed-PR guard after a hand merge |
| `paused` | Deliberately held by an operator |

Sources: [AGENTS.md](AGENTS.md#L72-L77)

A fixes row reading `failed` or `cancelled` means the PR was **not** reviewed-and-fixed. The recovery is diagnostic, not manual: read the row's `errorMessage`, fix the cause, and let the pipeline requeue it — relabelling a failed task requeues it in the same call via `POST /tasks/<id>/label`. And when in doubt, the rule's simplest instruction holds: **an agent can simply wait for the whole process**, polling the board until the `Merge PR` row is terminal. Everything else is the pool's job.

Sources: [AGENTS.md](AGENTS.md#L74-L81)

## Declaring Dependencies: `locked` Is a Status

Some work cannot start until other work lands, and the pool models that wait as a **status**, not as a retry loop. A task whose declared dependencies have not departed their last stops sits in `locked`. It is *born locked* when the hold already exists at mint; otherwise the pool's **30-second dependency sweep** locks it and stores the hold reason (`dependency lock: …`) on the row.

Sources: [AGENTS.md](AGENTS.md#L84-L91)

The lock is **structural**, and this is the part contributors most often get wrong. The claim CAS wins `queued` rows only, so no agent decision, no force-start marker and no settings row can put a locked row on a lane. Exactly two things move it: the sweep's release (`locked → queued`), one cycle after the dependency departs its last stop; and the operator's `POST /tasks/<id>/dependencies`, where an **empty list clears the set and releases at once**. Never try to "just start" a locked task, and never cancel one because it looks stuck — waiting is the pool's decision, and the row is doing exactly what it was told.

Sources: [AGENTS.md](AGENTS.md#L93-L104)

```mermaid
stateDiagram-v2
    [*] --> queued
    queued --> locked: 30s sweep finds an unmet hold
    locked --> queued: sweep release, one cycle after dep departs
    queued --> running: claim CAS wins a queued row
    running --> done
    running --> failed
    running --> needsInput
    failed --> queued: operator relabels (POST /tasks/id/label)
    done --> [*]
```

The declaration is made **at issue time**, which is what removes the race window entirely — there is no moment where an agent can claim work whose prerequisite has not landed. Three mechanisms are equivalent:

| Mechanism | Form |
|---|---|
| Issue body line | `Depends on: owner/repo#123` |
| Ingest flag | `./ingest.sh --depends-on "owner/repo#123, owner/other#9"` |
| API field | `dependencies` on `POST /tasks` |

Sources: [AGENTS.md](AGENTS.md#L106-L116)

The corollary is a courtesy the rule asks for explicitly: if you file an issue that unblocks another, say so **in the blocker's body and in the dependent's `Depends on:` line**. The dependency graph is only as good as the two lines that describe it.

Sources: [AGENTS.md](AGENTS.md#L114-L116)

## Fix It Once, at the Package Level

The second half of the dependency rule is an ownership statement: **we own this ecosystem**. A defect in a shared package is fixed *in the package*, once — never patched around in each consumer. If `zuraffa_*` needs a capability, the capability lands in the framework package; if a bug reproduces in a base package, the fix belongs there and the dependents simply consume the release. The rule is explicit that this is not a preference: a fix that only lands in one app is an **incomplete fix**, and the contributor's job is to port it down to the package that owns the behaviour.

Sources: [AGENTS.md](AGENTS.md#L118-L129)

This is the same principle the specification states for generated code. `FR-011` requires that generated output (`.zorphy.dart`, `.g.dart`) is never hand-edited, and that if the generated output is wrong, **the fix is upstream in zorphy — our package — not a patch here**. The dependency rule is the orchestration layer for exactly that: when a change spans repositories, the consumer's task is declared `Depends on:` the package's PR and stays `locked` until it merges. "Solve it once, at the layer that owns it" is not an aspiration in this fleet; it is a task-graph constraint.

Sources: [AGENTS.md](AGENTS.md#L130-L133), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L213-L215)

## Working in a `/tmp` Clone

Every piece of work on a PR or an issue happens in **its own clone under `/tmp`**, and that clone dies with the task:

```bash
git clone https://github.com/<owner>/<repo>.git /tmp/<repo>-<pr-or-issue>
```

Sources: [AGENTS.md](AGENTS.md#L136-L144)

Two prohibitions give the rule its shape. Never clone into `~/Developer`: a clone left there is indistinguishable from the primary checkout, and the next contributor cannot tell which tree is authoritative. Never clone into the forklift checkout: a bare repository slug as the clone target is how a stray checkout ends up *inside* the repo root. The pool's own lanes already mint their clones this way — `/tmp/fix-pr-<n>`, `/tmp/review-pr-<n>`, `/tmp/issue-<n>` — and remove them when the task settles, so a contributor's clone naming should match the convention rather than invent a new one.

Sources: [AGENTS.md](AGENTS.md#L146-L151)

| Clone target | Owner | Lifetime |
|---|---|---|
| `/tmp/fix-pr-<n>` | Pool, fixes stage | Dies when the task settles |
| `/tmp/review-pr-<n>` | Pool, review stage | Dies when the task settles |
| `/tmp/issue-<n>` | Pool, issue lane | Dies when the task settles |
| `/tmp/<repo>-<pr-or-issue>` | Contributor | Dies with the task |
| `~/Developer/<repo>` | **Forbidden** | — |

Sources: [AGENTS.md](AGENTS.md#L142-L151)

The `/tmp` rule has a direct dependency-hygiene consequence, and this repository pins it with a test. Because the clone is isolated, **the committed `pubspec.yaml` must resolve hosted `zuraffa` from pub.dev** — a sibling path pin would fail `dart pub get` at step one. The local fleet-layout pin therefore lives in an **untracked** `pubspec_overrides.yaml`, gitignored for exactly this reason (issue #9), and `test/isolated_clone_resolution_test.dart` asserts both halves: that the committed manifest contains no `path: ../zuraffa`, and that `.gitignore` keeps the overrides file untracked.

Sources: [README.md](README.md#L218-L230), [test/isolated_clone_resolution_test.dart](test/isolated_clone_resolution_test.dart#L5-L33), [.gitignore](.gitignore#L10-L13)

## Dependency Hygiene: Align the Manifest, File the Chore

The final local rule is the one that makes a release mean something: **publishing without a dependency bump is a no-op**. Before any release, the contributor resolves the lockfile and aligns the *declared* constraints to what actually resolved — because the lockfile is what ships, and a `pubspec.yaml` saying `^7.3.8` next to a resolved `7.4.2` only guarantees the next machine resolves to something else.

Sources: [AGENTS.md](AGENTS.md#L176-L189)

```bash
rm -f pubspec.lock
dart pub get                     # or `flutter pub get` for an app
# then set every caret constraint to the version the resolver picked
```

Sources: [AGENTS.md](AGENTS.md#L185-L189)

Then comes the triage step: `dart pub outdated` lists every package whose declared constraint refuses an available upgrade — the canonical example being `google_fonts` sitting on `8.2.1` while `9.0.0` is out. Those are the upgrades this release did **not** take. The rule is that the publish **continues as normal** — do not block the release — but the contributor **must file a GitHub chore issue** naming the packages, the current and available versions, and whether the *constraint* or a *transitive pin* is what holds it. A publish that silently leaves upgrades on the table is not a smaller publish; it is a publish nobody knows is stale.

Sources: [AGENTS.md](AGENTS.md#L191-L202)

Two corollaries are worth internalizing. A `dart pub upgrade` that changes nothing is a **signal, not a success** — if the constraint blocks the upgrade, bumping the constraint is the fix, and that is exactly the chore issue above. And **transitive holds are still chore material**: a package held only because a dependency pins it is not this repository's constraint to widen, but it is still an available upgrade a human should decide on.

Sources: [AGENTS.md](AGENTS.md#L204-L211)

| Step | Command | Failure mode it prevents |
|---|---|---|
| Resolve fresh | `rm -f pubspec.lock && dart pub get` | A release built on a stale resolution |
| Align constraints | Set every caret to the resolved version | A release nobody else actually gets |
| Triage upgrades | `dart pub outdated` | A publish that is silently stale |
| File the chore | GitHub issue: names, current/available, constraint vs transitive | An upgrade decision nobody owns |

Sources: [AGENTS.md](AGENTS.md#L176-L215)

This repository carries two manifest-level hygiene artifacts that a contributor must not disturb. `pubspec.lock` is gitignored for the library (with `!example/pubspec.lock` kept), per Dart's private-files guidance — the lock is not what ships, so the declared constraints must already match what resolved. And one override *is* committed as fleet policy: `dependency_overrides: xml: 7.1.0`, annotated in the manifest as pinning the latest `xml` so graphs still transitively pulling the abandoned `minio` (which wants `xml 6.x`) resolve cleanly. The mono-version bump itself — `update_fleet.sh`, the README parity requirement, the changelog contract — is documented in [Fleet Release Model: Mono Versioning and Publishing](8-fleet-release-model-mono-versioning-and-publishing).

Sources: [.gitignore](.gitignore#L5-L8), [pubspec.yaml](pubspec.yaml#L31-L34), [PUBLISH.md](PUBLISH.md#L6-L6)

## Test Concurrency Is a Fleet Guard

One rule in the stack is not about correctness but about the shared host: **cap test concurrency at 2**. An un-capped `flutter test` fan once starved the shared host's services — load 260, recorded as `arrrrny/forklift#176` — and the fleet's answer is a hard cap. There is no config-file knob for `flutter test`: it ignores `dart_test.yaml` entirely (its only test-config file is `flutter_test_config.dart`, an execution hook), so the flag is the *only* lever and it must be passed **every time**:

```sh
flutter test --concurrency=2
dart test -j 2
```

Sources: [AGENTS.md](AGENTS.md#L154-L168)

A repository whose `dart_test.yaml` carries `concurrency: 2` already defaults to it for `dart test` — this one carries `concurrency: 4`, so the explicit flag is what brings the run down to the cap — and the rule adds two requirements: pass the flag anyway when you override it, and **never raise the number on a host that also runs the forklift pool**. CI carries the same flags in `.github/workflows`. The full local loop that these flags sit inside is in [Local Toolchain: Code Generation, Analysis, and Test Commands](7-local-toolchain-code-generation-analysis-and-test-commands).

Sources: [AGENTS.md](AGENTS.md#L170-L173), [dart_test.yaml](dart_test.yaml#L1-L9)

## The Repository-Local Agent Surface

`.zfa.json` is the repository's zfa code-generation configuration, and it is the one place where "agent rules" are expressed as configuration rather than prose. The `plugins.defaults` block disables the `agent` plugin (`"agent": false`), so **no agent layer is generated for this package** — a contributor who needs one is adding a new surface, not regenerating an existing one. `buildByDefault` and `formatByDefault` are both `false`, which means generation and formatting are explicit commands in the loop rather than automatic side effects of a build.

Sources: [.zfa.json](.zfa.json#L13-L41), [.zfa.json](.zfa.json#L63-L64)

| Plugin | Default | Consequence for a contributor |
|---|---|---|
| `agent` | `false` | No agent layer exists; adding one is a new surface |
| `datasource`, `repository`, `usecase`, `presenter`, `provider`, `controller`, `route`, `cache`, `mock`, `test`, `method_append` | `true` | The generated seams the architecture is built on |
| `feature`, `gql`, `graphql`, `gym`, `service`, `skin`, `sqlite`, `state`, `view`, `xray` | `false` | Not part of this package's shape |
| `buildByDefault` / `formatByDefault` | `false` | Codegen and formatting are explicit loop steps |

Sources: [.zfa.json](.zfa.json#L13-L64)

The `entity` block reinforces the same posture: `entityFirst: true`, `jsonByDefault: true`, `compareByDefault: true`, and `filterByDefault: false`. Entities are the package's dominant generated artifact — 179 zorphy types plus the sealed unions — and the defaults confirm that JSON round-tripping and value equality are intrinsic to them, while filter options are opt-in per entity.

Sources: [.zfa.json](.zfa.json#L57-L62)

## Contribution Checklist

The rules compose into a sequence. A contributor who follows it never touches a merge button, never leaves a misfire unowned, and never ships a manifest that disagrees with its resolution.

| Stage | Required action | Evidence it happened |
|---|---|---|
| Before starting | Load `~/.agents/AGENTS.md`; clone into `/tmp/<repo>-<pr-or-issue>` | Clone path outside `~/Developer` |
| On any misfire | Stop, report to the owning GitHub, work around, comment | Code comment linking the issue |
| Filing an issue | Declare `Depends on:` if it blocks or is blocked | `locked` row at mint, or a born-locked task |
| Opening a PR | Open it and **wait** — never merge or close by hand | Three pool rows on the board |
| Review stage | Read findings on the PR; let `Apply review fixes` push the round | `zuraffa-review[bot]` commit on the branch |
| Merge stage | Poll until `Merge PR <repo>#<n>` reads `done` | Terminal row, then the merge commit |
| Before release | Lockfile dance, constraint alignment, `pub outdated` triage, chore issue | Aligned carets + filed chore issue |
| Every test run | `dart test -j 2` / `flutter test --concurrency=2` | Flag present in the command and in CI |

Sources: [AGENTS.md](AGENTS.md#L20-L215), [README.md](README.md#L208-L216)

## Where to Go Next

If you arrived here from the release page, the natural next read is [Local Toolchain: Code Generation, Analysis, and Test Commands](7-local-toolchain-code-generation-analysis-and-test-commands) — the loop whose concurrency flag and `/tmp` clone discipline this page governs. From there, [Scripted Testing with the In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource) explains what the suite you are running actually asserts, and [Test Suite Map: What Each Suite Pins Down](26-test-suite-map-what-each-suite-pins-down) names each file's contract — including the isolated-clone resolution guard that enforces the dependency rule. To understand *why* the merge pipeline matters so much, read [Fleet Release Model: Mono Versioning and Publishing](8-fleet-release-model-mono-versioning-and-publishing): the pool-owned merge is the step that must land the mono bump before `pub publish`.