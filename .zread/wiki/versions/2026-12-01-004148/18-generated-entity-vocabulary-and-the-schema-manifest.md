The domain layer of this SDK speaks Vendure's GraphQL schema as a vocabulary of typed Dart classes, and **none of those classes are written by hand**. Every entity, enum, and union under `lib/src/domain/entities/` is a generated artifact, and the contract that drives generation is a single version-controlled file: `specs/001-vendure-zuraffa-rewrite/entity-manifest.json`. This page explains how that manifest is structured, how a manifest entry becomes three coordinated source files, how the concrete-entity / union / enum taxonomy partitions the vocabulary, and why the barrel `exports.dart` is the one place the whole vocabulary is surfaced. It is the conceptual foundation for the wire-discriminator unions, enum fidelity, and custom-field discussions that follow.
Sources: [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L100-L109), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L289-L328)

## The Single Source of Truth: the Schema Manifest

The manifest is a JSON array in which each element describes one schema type as a migration record from the source SDK's `lib/src/types/` tree into the new `lib/src/domain/entities/` tree. It was **derived from a live introspection** of a running Vendure 2.x instance (captured as SDL plus an introspection JSON that is gitignored), then reduced to the fields, types, cross-references, and requiredness that generation needs. Because the introspection artifact is reproducible but not committed, the manifest and the generated entity sources are the *persistent, version-controlled representation* of the vocabulary — the manifest is explicitly the "single source" that prevents hand-writing 179 classes from drifting. Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L274-L284), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L108-L109)

Every entry follows the same **seven-key shape**, illustrated here by `Address` and the scalar-only `Coordinate`. The `sourcePath`/`targetPath` pair encodes the migration; `crossRefs` names the other schema types a field points at; `fields` is the ordered field list; and `zorphyCandidate` is a provenance flag discussed below. Sources: [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L2-L104), [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L1231-L1252)

| Key | Type | Role |
|-----|------|------|
| `name` | string | Schema type name (`Address`) — the generated class name |
| `form` | string | Always `"concrete"` for all 179 entries — the entity is a plain data class, not a union |
| `snake` | string | Snake-case directory/file stem (`address`) under `domain/entities/` |
| `sourcePath` | string | Legacy SDK file the type was migrated from (`lib/src/types/...`) |
| `targetPath` | string | Generated file destination (`lib/src/domain/entities/...`) |
| `crossRefs` | string[] | Other schema types referenced by this entity's fields |
| `fields` | object[] | Ordered `{name, type, required, jsonKey}` field descriptors |
| `zorphyCandidate` | bool | `true` for the 41 scalar-only leaf entities, `false` for the 138 cross-referencing ones |
Sources: [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L2-L104), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L262-L272)

The manifest spans **179 concrete entries** — a count that reconciles exactly with the filesystem (179 `.zorphy.dart` files). The `fields[].type` strings preserve the schema's own nullability (`String?`, `List<LocalizedString>?`), and `required` records non-null intent, so the generator can reproduce the schema's type surface field-for-field. The `jsonKey` slot exists to carry a wire-name override, though in the captured schema every entry leaves it `null` because Dart field names already match the GraphQL field names. Sources: [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L306-L314), [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L361-L423)

## The Three-File Entity Pattern

A single manifest entry does not produce one file — it produces **three coordinated files** that together form one immutable, JSON-round-trippable value class. The pattern is best understood as a *source contract* plus two *generated implementations*, wired together by Dart `part` directives. The hand-editable file is the source; the other two are marked `GENERATED CODE - DO NOT MODIFY BY HAND` and are reproduced byte-for-byte on regeneration. Sources: [address.dart](lib/src/domain/entities/address/address.dart#L1-L28), [address.g.dart](lib/src/domain/entities/address/address.g.dart#L1-L7), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L104-L106)

```mermaid
flowchart TD
    M["entity-manifest.json<br/>(179 concrete entries)"] --> G["zfa build / build_runner"]
    G --> S["address.dart<br/>@Zorphy abstract \$Address<br/>(source contract)"]
    G --> Z["address.zorphy.dart<br/>concrete Address class<br/>(copyWith, patch, ==, toString)"]
    G --> J["address.g.dart<br/>_\$AddressFromJson / ToJson<br/>(json_serializable)"]
    S -->|"part 'address.zorphy.dart'"| Z
    S -->|"part 'address.g.dart'"| J
    Z --> B["exports.dart<br/>(the entity barrel)"]
    J --> B
```

The **source file** declares an `abstract class $Address` annotated `@Zorphy(generateJson: true)`, whose body is nothing but getter signatures — one per manifest field, in manifest order. This is the human-readable contract; it names the type, imports its cross-referenced entities, and binds the two part files. Sources: [address.dart](lib/src/domain/entities/address/address.dart#L1-L28)

The **`.zorphy.dart` file** is the Zorphy generator's output: the concrete `Address` class with `final` fields, a `required`-aware constructor, `factory Address.fromJson`, `copyWith`, a generic `copyWithField<T>(Field, T)`, a `copyWithAddress`, a `patchWithAddress([AddressPatch?])`, value equality (`operator ==` / `hashCode`), `toString`, a `toJsonLean()` that strips `__typename`, a family of `hasX`/`noX`/`xRequired` property helpers, an `Address$` field enum, an `AddressPatch` builder, and a `compareToAddress` diff extension. This is where the immutability and patch semantics live. Sources: [address.zorphy.dart](lib/src/domain/entities/address/address.zorphy.dart#L11-L62), [address.zorphy.dart](lib/src/domain/entities/address/address.zorphy.dart#L102-L181), [address.zorphy.dart](lib/src/domain/entities/address/address.zorphy.dart#L570-L596), [address.zorphy.dart](lib/src/domain/entities/address/address.zorphy.dart#L793-L858)

The **`.g.dart` file** is `json_serializable`'s output: the `_$AddressFromJson` / `_$AddressToJson` pair that the source's `fromJson`/`toJson` delegate to, using `$checkedCreate`/`$checkedConvert` for checked decoding and `explicitToJson`/`include_if_null: false` semantics configured in `build.yaml`. This is the wire (de)serialization layer. Sources: [address.g.dart](lib/src/domain/entities/address/address.g.dart#L9-L60), [build.yaml](build.yaml#L9-L17)

| File | Author | Contains | Hand-editable? |
|------|--------|----------|----------------|
| `<name>.dart` | migration script (from manifest) | `@Zorphy` abstract `$<Name>` contract + `part` directives | Source of record; regenerate via manifest |
| `<name>.zorphy.dart` | Zorphy generator | Concrete class, copyWith/patch, equality, `Field` descriptors, patches | No — generated |
| `<name>.g.dart` | json_serializable | `fromJson`/`toJson` checked converters | No — generated |
Sources: [address.dart](lib/src/domain/entities/address/address.dart#L1-L28), [address.zorphy.dart](lib/src/domain/entities/address/address.zorphy.dart#L1-L11), [address.g.dart](lib/src/domain/entities/address/address.g.dart#L1-L7)

## The Vocabulary Taxonomy: Concrete, Union, Enum

The 199 directories under `domain/entities/` are not uniform. The vocabulary partitions into **three forms**, and the manifest only describes the first. Understanding which form a type takes tells you immediately whether it has a `.zorphy.dart`, whether it is sealed, and where its wire behavior is defined. Sources: [exports.dart](lib/src/domain/entities/exports.dart#L1-L11), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L262-L272)

```mermaid
classDiagram
    class Manifest["entity-manifest.json"]
    class Concrete["Concrete entity (179)<br/>source + .zorphy.dart + .g.dart"]
    class Union["Sealed union (19)<br/>source + .g.dart, no zorphy"]
    class Enum["Enum (11)<br/>single .dart file"]
    Manifest --> Concrete : "describes (form: concrete)"
    Concrete --> Union : "variants may extend a union base"
    Concrete --> Enum : "fields may reference an enum"
```

| Form | Count | Files | In manifest? | Defining trait |
|------|-------|-------|--------------|----------------|
| Concrete entity | 179 | `.dart` + `.zorphy.dart` + `.g.dart` | Yes (`form: "concrete"`) | Immutable data class, `@Zorphy`, JSON round-trips |
| Sealed union | 19 | `.dart` + `.g.dart` | No | `sealed class` with `runtimeType` dispatch; variants are concrete entities |
| Enum | 11 | single `.dart` | No | Wire-vocabulary enum with `@JsonValue` names |
Sources: [exports.dart](lib/src/domain/entities/exports.dart#L13-L202), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L306-L316)

The **concrete entities** are the 179 manifest-driven classes — the `Address`, `Order`, `Product`, `SearchResult` and their peers, including input-shaped types like `AuthenticationInput` and `CreateAddressInput` (which the manifest also records as `form: "concrete"`). Each has the full three-file treatment. Sources: [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L297-L315), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L249-L250)

The **sealed unions** are the 19 types that have a source `.dart` and a `.g.dart` but **no `.zorphy.dart`** — the 18 mutation-result unions plus `SearchResultPrice`. They are hand-ported `sealed class` hierarchies whose `fromJson` reads a `runtimeType` discriminator and dispatches to a variant; the variants (`Order`, `NoActiveOrderError`, `PriceRange`, `SinglePrice`, …) are themselves concrete entities or concrete variant classes. The manifest deliberately omits them because they are wire unions, not generated entities; their dispatch mechanics are covered on the dedicated union page. Sources: [active_order_result.dart](lib/src/domain/entities/active_order_result/active_order_result.dart#L19-L35), [search_result_price.dart](lib/src/domain/entities/search_result_price/search_result_price.dart#L5-L25)

The **11 enums** (`adjustment_type`, `asset_type`, `currency_code`, `deletion_result`, `error_code`, `history_entry_type`, `language_code`, `logical_operator`, `order_type`, `permission`, `sort_order`) are single-file declarations exported directly by the barrel. They carry the schema's wire vocabulary and are the mechanism by which enum-typed fields round-trip; their `@JsonValue` fidelity is the subject of the enum page. Sources: [exports.dart](lib/src/domain/entities/exports.dart#L192-L202), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L251-L253)

## `zorphyCandidate` and the Cross-File Constraint

The `zorphyCandidate` flag is the one non-obvious key in the manifest, and it is **provenance metadata, not a build gate**. It records the outcome of an investigation into Zuraffa issue #272: when the 41 **scalar-only leaf** entities (no cross-references — `Coordinate`, `BooleanOperators`, `AuthenticationMethod`) were converted to Zorphy form, `json_serializable` threw `InvalidType` on 6 cross-referencing entities that pointed at them, because it cannot resolve a concrete class generated into another library's `.zorphy.dart` part file. The decision was that all entities must share one form, and the 41 leaves were flagged `zorphyCandidate: true` for a future conversion once #272 is resolved. In the shipped tree all 179 entities carry a `.zorphy.dart`, so the flag now documents *which entities were the original scalar-only conversion candidates* rather than controlling generation. Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L333-L394), [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L1231-L1252)

| `zorphyCandidate` | Count | Meaning | Example |
|-------------------|-------|---------|---------|
| `true` | 41 | Scalar-only leaf — no `crossRefs`; the original Zorphy conversion candidates | `Coordinate`, `BooleanOperators` |
| `false` | 138 | Cross-referencing — imports other entity types; blocked by #272 during the spike | `Address`, `AuthenticationInput` |
Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L262-L268), [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L297-L314)

## The Barrel: One Name, One Source

The whole vocabulary is surfaced through `lib/src/domain/entities/exports.dart`, and the barrel's export style encodes a deliberate **name-de-duplication rule**. Concrete entities and enums are exported plainly, so each name is available exactly once. The 19 unions are exported with `show <UnionName>` only — the variant classes are **hidden** because their names (`Order`, `NoActiveOrderError`, `PriceRange`) duplicate the standalone concrete entities; the barrel exposes each name once, from the standalone entity, and the union *base type* from the union file. This is why a consumer sees a single `Order` type that is both a concrete entity and an `ActiveOrderResult` variant. Sources: [exports.dart](lib/src/domain/entities/exports.dart#L1-L11), [exports.dart](lib/src/domain/entities/exports.dart#L203-L238)

```mermaid
flowchart LR
    subgraph Barrel["exports.dart"]
        E["export 'address/address.dart'<br/>(plain — 179 concrete + 11 enums)"]
        U["export 'active_order_result/...'<br/>show ActiveOrderResult<br/>(hidden variants — 19 unions)"]
    end
    E --> C["Consumer sees each name once"]
    U --> C
```

## Regeneration and the Generated-Code Gate

Generation is driven by `build.yaml`, which enables three builders over `lib/src/**` and `test/**`: `zorphy:zorphy` (the `.zorphy.dart` files), `json_serializable` (the `.g.dart` files, configured with `explicit_to_json: false`, `include_if_null: false`, `generic_argument_factories: true`), and `source_gen:combining_builder`. The spec pins the operational contract: generated code is **never hand-edited**, regeneration is **idempotent** (byte-for-byte), and if generated output is wrong the fix belongs upstream in Zorphy, not in a local patch. `zfa build` idempotence is enforced as a suite test rather than a review habit. Sources: [build.yaml](build.yaml#L1-L20), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L122-L123), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L213-L215)

## Where to Go Next

The entity vocabulary is the substrate that the rest of the domain model builds on. To see how a union's `runtimeType` discriminator is dispatched into these entities, continue to [Sealed Result Unions and Wire Discriminator Dispatch](19-sealed-result-unions-and-wire-discriminator-dispatch). For how enum-typed fields preserve the schema's exact wire names across a round-trip, read [Enum Wire Fidelity and Value Normalization](20-enum-wire-fidelity-and-value-normalization). For the `customFields` passthrough and the filter/sort/paginated shapes that reference these entities, see [Custom Fields, Filter/Sort Options, and Paginated Shapes](21-custom-fields-filter-sort-options-and-paginated-shapes). To understand where the manifest itself sits among the specification artifacts, see [Specification Artifacts: Contract, Manifest, and Research Notes](27-specification-artifacts-contract-manifest-and-research-notes).