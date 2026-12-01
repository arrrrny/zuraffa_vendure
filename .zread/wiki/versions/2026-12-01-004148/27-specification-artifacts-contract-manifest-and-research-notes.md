Before a single line of the `vendure` SDK was written, three small text files in `specs/001-vendure-zuraffa-rewrite/` decided *what* the package would be, *which* data shapes it would speak, and *whether the tools could even build it*. These are the **specification artifacts**: a public-API **contract**, a schema **manifest**, and a set of **research notes**. Together with the feature `spec.md` that ties them together, they are the blueprint every generated entity and hand-written operation traces back to. This page explains what each artifact contains, why it exists, and how a beginner can read them to understand the whole package. Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L1-L29)

## Why Three Files Instead of One

The artifacts separate three concerns that change for different reasons and at different times. The **contract** is a promise to the outside world (the public API) and must stay stable. The **manifest** is a machine-generated description of Vendure's GraphQL schema and changes only when the upstream schema changes. The **research notes** are a dated investigation log that explains *why* decisions were made and never changes after the fact. Keeping them apart means a schema update touches only the manifest, while an API refinement touches only the contract. Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L264-L274)

The diagram below shows how the three artifacts feed the implementation. Read it top-to-bottom: the research notes and the schema manifest produce the generated entity layer, the contract produces the facade and its operation groups, and the spec stitches both halves into one feature definition.

```mermaid
flowchart TD
    R["research.md<br/>(dated investigation log)"]
    M["entity-manifest.json<br/>(179 schema entities)"]
    C["contracts/facade.md<br/>(verified public API)"]
    S["spec.md<br/>(feature definition)"]

    R --> M
    M --> E["Generated entities<br/>lib/src/domain/entities/"]
    C --> F["Facade + 6 operation groups<br/>lib/src/vendure/"]
    R --> S
    M --> S
    C --> S
    E --> S
    F --> S
```

Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L264-L274), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L245-L284)

## The Contract: A Verified Public-API Promise

The file `contracts/facade.md` is the single most important artifact for a beginner, because it lists — in plain tables — every method a consumer of the package can call. Its header states its authority explicitly: the source of truth is `lib/vendure.dart`, and it was verified on 2026-08-07 against the source SDK. When the contract and the old source SDK disagree, the contract wins. Sources: [facade.md](specs/001-vendure-zuraffa-rewrite/contracts/facade.md#L1-L4), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L24-L29)

The contract is organized into three tables. The first pins the **five static initializers** — `initialize`, `initializeWithNativeAuth`, `initializeWithFirebaseAuth`, `initializeWithCustomAuth`, and `initializeWithApiKey` — each returning a `Future<Vendure>`. The second pins the **runtime configuration** surface (`instance`, `setAuthToken`, `setLanguageCode`, `setChannelToken`, `setApiKey`, `destroy`). The third pins the **six operation groups** exposed as instance fields. Sources: [facade.md](specs/001-vendure-zuraffa-rewrite/contracts/facade.md#L6-L36)

| Contract Section | What It Pins | Beginner's Takeaway |
|------------------|--------------|---------------------|
| Initialization methods | 5 static `initialize*` variants → `Future<Vendure>` | These are the only ways to create a client |
| Runtime configuration | `instance`, `setAuthToken`, `setLanguageCode`, `setChannelToken`, `setApiKey`, `destroy` | Change context after creation; `destroy` releases it |
| Operation groups | `order`, `auth`, `custom`, `customer`, `catalog`, `system` | Each field is a menu of typed commerce calls |

Sources: [facade.md](specs/001-vendure-zuraffa-rewrite/contracts/facade.md#L6-L36)

A distinctive detail at the bottom of the contract is the **README verification (T041)** note. It records that four items were *added* to the project README to close documentation gaps — `initializeWithApiKey`, the `useVendureGuestSession` parameter, the runtime setters, and `destroy()` — so the public docs and the contract agree method-for-method. This is the contract acting as a checklist that keeps documentation honest. Sources: [facade.md](specs/001-vendure-zuraffa-rewrite/contracts/facade.md#L38-L49)

## The Manifest: 179 Entities, Field by Field

The file `entity-manifest.json` is a large JSON array (8,828 lines) where each element describes one GraphQL schema type in a normalized, tool-friendly form. This is the **single source of truth for the entity vocabulary** — the spec is emphatic that hand-writing 179 classes is how drift enters, so every entity is generated from this file rather than typed by hand. Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L100-L110), [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L1-L11)

Every manifest entry shares the same eight-key shape. Understanding this shape is enough to read the entire file. The `Address` entry below is a representative example: it is a `concrete` form entity, lives at a `sourcePath` and `targetPath`, cross-references `Country`, and lists its fields with a `type`, a `required` flag, and a `jsonKey`. Sources: [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L2-L104)

| Key | Meaning | Example (Address) |
|-----|---------|-------------------|
| `name` | Schema type name | `Address` |
| `form` | Generation form (all 179 are `concrete`) | `concrete` |
| `snake` | Snake-case directory name | `address` |
| `sourcePath` | Legacy source file | `lib/src/types/address/address.dart` |
| `targetPath` | Generated destination | `lib/src/domain/entities/address/address.dart` |
| `crossRefs` | Other schema types it references | `["Country"]` |
| `fields` | Field list (`name`, `type`, `required`, `jsonKey`) | 16 fields |
| `zorphyCandidate` | Eligible for future Zorphy conversion | `false` |

Sources: [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L2-L104)

The manifest's aggregate numbers are worth memorizing because they are the vocabulary size of the whole SDK. A precise count over the file confirms **179 entities**, of which **41 are flagged `zorphyCandidate: true`** (the scalar-only leaf types) and **138 cross-reference other entities**. Across all entities there are **1,070 fields**, and **33 entities carry a `customFields` field**. Every `jsonKey` in the file is `null`, meaning no field needs a wire-name override at the entity level. Sources: [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L1-L104), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L306-L316)

The manifest also encodes how **unions** are referenced without being entities themselves. The `SearchResult` entity, for instance, lists `SearchResultPrice` in its `crossRefs` and uses it as the `type` of both its `price` and `priceWithTax` fields — even though `SearchResultPrice` is a sealed union, not a manifest entity. Sources: [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L7360-L7419)

That union is realized in code as a `sealed class` whose `fromJson` dispatches on a `runtimeType` discriminator to either `PriceRange` or `SinglePrice`. This is the concrete endpoint of the manifest's `SearchResultPrice` reference, and it is a hand-authored wire union rather than a generated entity. Sources: [search_result_price.dart](lib/src/domain/entities/search_result_price/search_result_price.dart#L1-L50)

## Reconciling the Manifest With the Generated Tree

A beginner comparing the manifest (179 entities) to the `lib/src/domain/entities/` directory (199 sub-directories) will find a gap, and the gap is intentional. The directory holds the 179 manifest entities **plus** the `enums/` folder (11 enums), the `search_result_price/` union, and **18 mutation result unions** such as `authentication_result/`. Those 18 result unions are hand-authored sealed classes — for example `AuthenticationResult` dispatches to `CurrentUser`, `InvalidCredentialsError`, or `NotVerifiedError`. Sources: [exports.dart](lib/src/domain/entities/exports.dart#L1-L11), [authentication_result.dart](lib/src/domain/entities/authentication_result/authentication_result.dart#L1-L28)

| Directory Content | Count | Origin |
|-------------------|-------|--------|
| Manifest entities | 179 | Generated from `entity-manifest.json` |
| Enums (`enums/`) | 11 | Hand-authored, wire-faithful |
| `SearchResultPrice` union | 1 | Hand-authored sealed union |
| Mutation result unions | 18 | Hand-authored sealed classes |
| **Total sub-directories** | **199** | — |

Sources: [exports.dart](lib/src/domain/entities/exports.dart#L1-L11), [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L1-L11)

The barrel file `exports.dart` documents one subtlety a beginner should not miss: the union files export their variant classes **hidden**, because the variant names (like `CurrentUser`) duplicate the standalone entity names. The barrel therefore exposes each name exactly once — the standalone entity — and surfaces only the union base type from the union file. Sources: [exports.dart](lib/src/domain/entities/exports.dart#L1-L11)

## The Research Notes: A Dated Investigation Log

The file `research.md` reads like a lab notebook. Every section is tagged with a date, a task id (T001, T003, and so on), and a concrete finding, so a reader can see not just *what* was decided but *what was tried* to reach the decision. Its header fixes the environment: Zuraffa HEAD `aae3fdf…`, CLI v5.1.0, and a verified sandbox Vendure endpoint at `http://localhost:3000/shop-api`. Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L1-L6)

The notes proceed through four recurring investigations. First, a **toolchain capability audit** cataloguing which `zfa` commands exist (entity, make, repository, usecase, graphql) and which MCP tools are available. Second, a **schema statistics** capture recording the raw type counts. Third, a **Zorphy generator spike** proving that scalar and cross-referencing entities generate correctly in isolation. Fourth, a **layer-generator spike** exercising `zfa make`, `repository create`, and `usecase create` to confirm the generated layout matches the clean-architecture target. Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L10-L67), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L71-L96), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L106-L166), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L169-L228)

The single most consequential finding is **Zuraffa Issue #272**. In a minimal three-entity spike the bug did *not* reproduce, but when all 41 scalar-only leaf entities were converted to full Zorphy form, `json_serializable` threw `InvalidType` on 6 cross-referencing entities. The recorded decision was therefore to keep **all 179 entities on the fallback form** and flag the 41 leaves as `zorphyCandidate: true` for a future conversion once #272 is fixed — which is exactly why that flag exists in the manifest. Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L373-L394)

The notes close with the **acceptance-criteria evidence**. `dart analyze` reported `No issues found!` after removing 411 legacy freezed files and auto-fixing 182 lints. The test run recorded `155 passed, 1 skipped, 11 failed`, with every failure attributed to environment or test-design issues (WebSocket subscriptions the sandbox rejects, singleton resets, and hardcoded IDs) rather than SDK defects. A dependency check confirmed `freezed`, `freezed_annotation`, and `mocktail` are all absent. Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L399-L420), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L424-L468)

## How the Artifacts Bind Together

The `spec.md` is the keystone that declares the other three as its inputs and, crucially, states that in this environment the research, contract, and manifest **are** the specification — the formal spec-kit extensions were not installed, so these artifacts play that role directly. Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L24-L29), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L264-L274)

The spec converts the artifacts into testable obligations. It defines five prioritized user stories (initialization, the six operation groups, the generated entity layer, offline testability, and publishability), fourteen numbered functional requirements (`FR-001` through `FR-014`), the layer contracts, and the key entities. Each requirement is traceable back to one of the three artifacts: `FR-004` (179 generated entities) traces to the manifest, `FR-002`/`FR-003` (facade and groups) trace to the contract, and `FR-011`/`FR-012` (never hand-edit generated code, offline tests) trace to the research findings. Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L31-L177), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L179-L226)

| Artifact | Answers | Feeds Requirement |
|----------|---------|-------------------|
| `contracts/facade.md` | What can a caller do? | FR-002, FR-003 (facade + groups) |
| `entity-manifest.json` | What data shapes exist? | FR-004, FR-009, FR-010 (entities, enums, custom fields) |
| `research.md` | Can the tools build it, and how? | FR-005, FR-011, FR-012 (adapters, codegen, tests) |
| `spec.md` | What must be true to ship? | All FRs + user stories + acceptance |

Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L179-L254)

## Reading Progression

If you are new to the package, read the artifacts in the order that mirrors how the SDK is consumed. Start with the **contract** to learn the public surface, then the **manifest** to learn the data vocabulary, then the **research notes** only when you need to understand *why* a decision was made. The feature `spec.md` sits above all three as the map that shows how they connect. Sources: [facade.md](specs/001-vendure-zuraffa-rewrite/contracts/facade.md#L6-L36), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L243-L254)

From here, the natural next steps are to see these artifacts realized in code. To understand how the manifest becomes the entity vocabulary in practice, continue to [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest). To see how the contract's operation groups are implemented, read [Layered Structure: Facade, Use Cases, Repositories, Ports, Adapters](10-layered-structure-facade-use-cases-repositories-ports-adapters) and [The Facade Object: Initializers, Runtime Setters, and Teardown](11-the-facade-object-initializers-runtime-setters-and-teardown). To watch the research findings turn into the offline test strategy, follow [Scripted Testing with the In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource) and [Test Suite Map: What Each Suite Pins Down](26-test-suite-map-what-each-suite-pins-down).