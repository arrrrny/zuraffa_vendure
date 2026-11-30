Vendure's schema exposes roughly a dozen enums — `CurrencyCode`, `LanguageCode`, `ErrorCode`, `SortOrder`, `Permission`, and friends — that travel the wire as **UPPER_SNAKE_CASE** tokens (`NO_ACTIVE_ORDER_ERROR`, `de_AT`, `TRY`) but must surface in Dart as idiomatic lowerCamelCase constants (`noActiveOrderError`, `deAt`, `try_`). This page documents the two mechanisms that keep those two representations faithful in both directions: the **generated `@JsonValue` enum maps** that anchor each Dart constant to its exact wire token, and the **`VendureUtils` normalization seam** that rewrites `__typename` into the `runtimeType` key the sealed unions dispatch on — while deliberately leaving enum tokens untouched so the generated maps can do their job. It is the enum-specific companion to [Sealed Result Unions and Wire Discriminator Dispatch](19-sealed-result-unions-and-wire-discriminator-dispatch) and [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest).

Sources: [exports.dart](lib/src/domain/entities/exports.dart#L1-L3), [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L262-L270)

## The Eleven Generated Enums and the Merged-Superset Rule

The domain layer ships exactly **eleven** enum files under `domain/entities/enums/`, re-exported as a block from the entity barrel. Each file carries the same header comment — `// Merged enum — superset of types/ and input_types/ variants` — recording a deliberate generation decision: where the source SDK declared a `SortOrder` (or any enum) once for output types and again for input types, the rewrite collapses both into a single Dart enum whose members are the union of both variants. This is why a single `SortOrder` can be used to *decode* a response and to *encode* a query variable without a second, input-only type.

Sources: [exports.dart](lib/src/domain/entities/exports.dart#L192-L202), [sort_order.dart](lib/src/domain/entities/enums/sort_order.dart#L1-L9)

| Enum file | Members (wire token → Dart constant) | Primary role |
|---|---|---|
| `sort_order.dart` | `ASC`→`asc`, `DESC`→`desc` | Sort direction on every `*SortParameter` |
| `logical_operator.dart` | `AND`→`and`, `OR`→`or` | Filter combinator on `*ListOptions` |
| `adjustment_type.dart` | `DISTRIBUTED_ORDER_PROMOTION`, `OTHER`, `PROMOTION` | Discount/adjustment classification |
| `asset_type.dart` | `BINARY`, `IMAGE`, `VIDEO` | Asset media kind |
| `deletion_result.dart` | `DELETED`→`deleted`, `NOT_DELETED`→`notDeleted` | Delete-mutation outcome |
| `order_type.dart` | `Aggregate`, `Regular`, `Seller` | Order classification |
| `history_entry_type.dart` | 25 `CUSTOMER_*` / `ORDER_*` tokens | Audit-log entry kind |
| `error_code.dart` | 30 `*_ERROR` tokens | Discriminator payload on every error variant |
| `currency_code.dart` | ~160 ISO-4217 codes | Channel/order currency |
| `language_code.dart` | ~180 BCP-47 tags | Channel/order language |
| `permission.dart` | `Create*`/`Read*`/`Update*`/`Delete*` + `Owner`/`Public`/`SuperAdmin` | Role permission set |

The manifest and research notes record the schema-wide count as **twelve** enum types (a merged superset), one more than the eleven files on disk; the discrepancy is the set of enums that exist in the live Vendure schema but are not yet emitted as Dart files, and which therefore live only as entries in the `VendureUtils` conversion registry described later on this page.

Sources: [research.md](specs/001-vendure-zuraffa-rewrite/research.md#L306-L314), [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L3-L21)

## `@JsonValue`: The Anchor Between Constant and Token

Every enum member is annotated with `@JsonValue('<WIRE_TOKEN>')`, and this annotation is the single source of truth for wire fidelity. When `json_serializable` generates the `_$<Enum>EnumMap` for an entity, it reads these annotations to build a two-way table: the decoder (`$enumDecode`) accepts the raw wire string and returns the matching Dart constant, and the encoder (`_$<Enum>EnumMap[instance.field]`) emits the raw wire string back. Because the map is generated from the annotation, the wire token is never re-typed by hand and can never drift from the enum declaration.

Sources: [sort_order.dart](lib/src/domain/entities/enums/sort_order.dart#L4-L8), [product_sort_parameter.g.dart](lib/src/domain/entities/product_sort_parameter/product_sort_parameter.g.dart#L52-L52)

The two directions are visible in a single generated file. `ProductSortParameter` decodes each nullable `SortOrder` field through `$enumDecodeNullable(_$SortOrderEnumMap, v)` and encodes it back through `?_$SortOrderEnumMap[instance.<field>]`, so a request that sets `sort: {name: SortOrder.asc}` serializes to `{"name": "ASC"}` and a response carrying `"DESC"` deserializes to `SortOrder.desc` — the same map, read in both directions.

Sources: [product_sort_parameter.g.dart](lib/src/domain/entities/product_sort_parameter/product_sort_parameter.g.dart#L13-L49)

The `ErrorCode` enum is the highest-stakes instance of this pattern because it is the discriminator payload on every error variant. The generated map for `NoActiveOrderError` lists all thirty `ErrorCode` constants against their `UPPER_SNAKE` tokens, and the checked decoder wraps the lookup in `$checkedCreate`, so an unknown token fails loudly at the decode boundary rather than silently producing a wrong variant.

Sources: [no_active_order_error.g.dart](lib/src/domain/entities/no_active_order_error/no_active_order_error.g.dart#L9-L19), [error_code.dart](lib/src/domain/entities/enums/error_code.dart#L4-L65)

## The Normalization Seam: `__typename` → `runtimeType`, Enums Left Raw

The one transformation the transport layer *does* perform on inbound payloads is the discriminator rewrite. `gql()` injects `__typename` into every selection set, but the hand-written sealed unions dispatch on a `runtimeType` key, so `VendureUtils.normalizeGraphQLData` walks the payload and renames `__typename` to `runtimeType`, lowercasing the first letter (`Order` → `order`, `NoActiveOrderError` → `noActiveOrderError`). Crucially, both datasources call this normalizer with **`convertEnums: false`** — the enum-token conversion branch is switched off, so the raw GraphQL tokens survive intact and reach the generated `$enumDecode` maps exactly as the server sent them.

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L143-L147), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L347-L354)

```mermaid
flowchart TD
    A["GraphQL response JSON"] -->|"__typename: 'Order' + currencyCode: 'USD'"| B["normalizeGraphQLData(convertEnums: false)"]
    B -->|"__typename → runtimeType ('order')<br/>enum tokens UNCHANGED ('USD')"| C["Entity.fromJson"]
    C -->|"$enumDecode(_$CurrencyCodeEnumMap, 'USD')"| D["CurrencyCode.usd"]
    C -->|"sealed dispatch on runtimeType 'order'"| E["Order variant"]
```

The in-memory datasource mirrors this contract precisely, so scripted tests exercise the identical normalization path as the live HTTP adapter. Its comment states the rationale outright: `convertEnums=false because the zorphy entities' generated enum maps expect the raw GraphQL enum values`. The two adapters are therefore wire-faithful by construction — the enum token is never rewritten in flight.

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L127-L135), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L473-L480)

## The Dormant Conversion Path and Its Opt-In Surface

`VendureUtils` also carries a full bidirectional enum converter — `_convertEnumToGraphQLFormat` (camelCase → `UPPER_SNAKE`) and `_convertEnumToDartFormat` (`UPPER_SNAKE` → camelCase) — plus a field-to-enum-type registry and global `convertQueryEnums` / `convertMutationEnums` toggles. This machinery is **not** on the default entity path; it exists for the raw custom-operations escape hatch, where callers pass untyped maps and may want the old SDK's automatic conversion. The custom group's `_normalize` and `_normalizeEnvelope` helpers gate it behind a `convertEnums` flag, defaulting to the pass-through behavior that the typed entities rely on.

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L268-L295), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L221-L253)

| Concern | Typed entity path | Custom raw path |
|---|---|---|
| Enum token handling | `convertEnums: false` — raw token preserved | Opt-in via `convertEnums` flag |
| Who maps token ↔ constant | Generated `_$<Enum>EnumMap` (`@JsonValue`) | `VendureUtils._convertEnum*Format` heuristics |
| `__typename` → `runtimeType` | Always applied | Always applied (`_normalizeEnvelope`) |
| Field→enum knowledge needed | No (annotation-driven) | Yes (`_fieldToEnumType` registry) |
| Failure on unknown token | Loud (`$checkedCreate`) | Silent (best-effort string transform) |

The registry also enumerates enums that have no Dart file yet — `GlobalFlag`, `JobState`, `MetricInterval`, `MetricType`, `StockMovementType`, `UserStatus` — which is why the conversion layer knows about twelve-plus enum *types* while only eleven are emitted as generated constants. These entries are inert on the typed path (which never consults the registry) and only matter if a custom caller turns conversion on.

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L3-L82), [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L91-L99)

## Edge Cases: Reserved Words, Region Tags, and the `TRY` Special Case

Three families of enum member require explicit `@JsonValue` handling because the Dart identifier cannot be the bare wire token. In `LanguageCode`, the BCP-47 tags `as` and `is` collide with Dart reserved words and become `as_` and `is_`; region-qualified tags like `de_AT`, `en_US`, `zh_Hans`, `zh_Hant` become `deAt`, `enUs`, `zhHans`, `zhHant`. In `CurrencyCode`, the ISO code `TRY` collides with nothing in Dart but is mapped to `try_` to keep it visually distinct from a potential future keyword, and the converter carries a matching special case (`if (enumValue == 'TRY') return 'try_';`).

Sources: [language_code.dart](lib/src/domain/entities/enums/language_code.dart#L9-L10), [language_code.dart](lib/src/domain/entities/enums/language_code.dart#L177-L180), [currency_code.dart](lib/src/domain/entities/enums/currency_code.dart#L277-L278)

| Wire token | Dart constant | Reason |
|---|---|---|
| `as` / `is` | `as_` / `is_` | Dart reserved words |
| `de_AT`, `en_US`, `zh_Hant` | `deAt`, `enUs`, `zhHant` | Region tag → camelCase |
| `TRY` | `try_` | Keyword-adjacent safety + converter special case |
| `ASC` / `DESC` | `asc` / `desc` | Lowercase for readability |

The converter's inverse special cases (`try_` → `TRY`, and the generic `([a-z0-9])([A-Z])` → `_` uppercase transform) mean the dormant path round-trips these edge tokens correctly if a custom caller opts in, while the typed path never needs them because `@JsonValue` already encodes the mapping.

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L268-L295)

## What the Test Suite Pins Down

Two suites lock the enum/wire contract in place. The GraphQL datasource suite's **G9** test feeds a raw `{'__typename': 'Order', …}` payload through `mutate` and asserts the union decodes to its `order` variant — proving the `__typename` → `runtimeType` rewrite runs before dispatch. The facade suite builds a complete `Order` through the entity's own `toJson()` (using `CurrencyCode.usd`) and scripts it into the in-memory adapter, then asserts the decoded entity round-trips — proving the generated enum maps and the normalizer agree end to end. The error fragment that both paths rely on requests `__typename`, `errorCode`, and `message`, which is exactly the trio the `ErrorCode` map and the sealed dispatcher consume.

Sources: [graphql_datasource_suite_test.dart](test/graphql_datasource_suite_test.dart#L545-L567), [facade_suite_test.dart](test/facade_suite_test.dart#L13-L30), [error_fragment.dart](lib/src/fragments/error_fragment.dart#L1-L7)

## Where to Go Next

Enums are the vocabulary; the sealed unions are the grammar that consumes the `errorCode` discriminator this page described — continue to [Sealed Result Unions and Wire Discriminator Dispatch](19-sealed-result-unions-and-wire-discriminator-dispatch) for how `runtimeType` selects a variant, then to [Custom Fields, Filter/Sort Options, and Paginated Shapes](21-custom-fields-filter-sort-options-and-paginated-shapes) for how `SortOrder` and `LogicalOperator` compose into `*ListOptions`. For the transport-level view of the same normalization seam, see [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution); for the full enum inventory in context, see [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest).