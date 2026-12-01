Every Vendure list query in this SDK is governed by three interlocking vocabularies that the schema manifest turns into generated Dart: **custom fields** (the open, server-defined payload riding on otherwise-typed entities), **filter and sort options** (the operator algebra that narrows and orders a collection), and **paginated shapes** (the `items`/`totalItems` envelope every list returns). This page explains how those three concerns are modeled, how they serialize onto the wire, and where the raw escape hatch re-implements them at runtime. It is an explanation-oriented deep dive; for the generated-entity pipeline that produces these types, see [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest), and for the raw-document group that consumes the runtime shapes, see [Custom Group: Raw Documents, Pagination, and Header Extraction](25-custom-group-raw-documents-pagination-and-header-extraction).

## The Three Vocabularies and How They Meet

The architecture is best understood as three families of generated types that converge on a single `options` variable and a single `items`/`totalItems` result. A **list-options** type is the convergence point: it bundles a **filter parameter**, a **sort parameter**, and the numeric `skip`/`take` pair, and the repository serializes it under the key `options`. The server answers with a **paginated list** whose `items` are the entity type and whose `totalItems` is the unpaginated count. **Custom fields** sit orthogonally on top: they are an untyped `Map` on the entities that carry them, injected into queries through a generated GraphQL fragment.

```mermaid
graph TD
    subgraph Options["List Options (the options variable)"]
        LO["*ListOptions\nfilter / filterOperator\nskip / take / sort"]
    end
    subgraph Filter["Filter Algebra"]
        FP["*FilterParameter\nand / or (recursive)\nfield -> Operator"]
        OP["*Operators\nString / Id / Number / Date / Boolean"]
        RNG["NumberRange / DateRange\nbetween"]
    end
    subgraph Sort["Sort Algebra"]
        SP["*SortParameter\nfield -> SortOrder"]
        SO["SortOrder enum\nASC / DESC"]
    end
    subgraph Result["Paginated Result"]
        LIST["*List\nitems: List&lt;T&gt;\ntotalItems: int"]
    end
    subgraph Custom["Custom Fields (orthogonal)"]
        CF["Map&lt;String,dynamic&gt;? customFields\non carrying entities"]
        CFG["*CustomFieldConfig\nadmin-side descriptors"]
    end

    LO --> FP
    LO --> SP
    FP --> OP
    OP --> RNG
    SP --> SO
    LO -. "serialized as options" .-> LIST
    CF -. "injected via fragment" .-> LIST
    CFG -. "describes" .-> CF
```

The manifest confirms the family sizes: **8** `*ListOptions` types, **8** `*FilterParameter` types, **9** `*SortParameter` types (the ninth, `SearchResultSortParameter`, serves search rather than a list), **10** `*Operators` types, **9** `*CustomFieldConfig` types, and **16** `*List` result shapes. The three concerns are therefore not ad-hoc: each is a generated, enumerable family with a stable internal structure.

Sources: [product_list_options.dart](lib/src/domain/entities/product_list_options/product_list_options.dart#L12-L19), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L21-L52), [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L1-L5)

## Custom Fields: An Open Map on Typed Entities

Custom fields resolve a fundamental tension in a generated client: the schema is fixed at build time, but a Vendure shop's custom fields are defined per-deployment at runtime. The SDK's answer is to carry them as an **untyped pass-through map** rather than generated properties. The requirement is explicit — `Map<String, dynamic>? customFields` appears on every entity that carries them and is "passed through verbatim — no schema validation client-side." The manifest pins this field on **33** entities, including `Product`, `Order`, `Customer`, `ProductVariant`, and `Address`, each declaring it as a nullable `Map<String, dynamic>`.

Sources: [product.dart](lib/src/domain/entities/product/product.dart#L16-L32), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L210-L212), [entity-manifest.json](specs/001-vendure-zuraffa-rewrite/entity-manifest.json#L37-L42)

Alongside the pass-through map, the SDK distinguishes two other custom-field representations. The **`*CustomFieldConfig` family** (nine types: `Boolean`, `DateTime`, `Float`, `Int`, `LocaleString`, `LocaleText`, `Relation`, `String`, `Text`) models the *admin-side descriptors* — the metadata a server exposes about each custom field, such as its `label`, `nullable`, `readonly`, `requiresPermission`, and `ui` hints. These are ordinary generated entities with typed fields, not maps. The **`UserCustomFields`** entity is the opposite extreme: a *concrete* custom-field shape whose keys (`city`, `deviceToken`, `email`, `fullName`, `phoneBrand`, and so on) are known at build time and therefore generated as named nullable strings. The three coexist because they answer different questions — what value rides on an entity, how a field is configured, and what a specific deployment's user fields look like.

Sources: [string_custom_field_config.dart](lib/src/domain/entities/string_custom_field_config/string_custom_field_config.dart#L12-L27), [user_custom_fields.dart](lib/src/domain/entities/user_custom_fields/user_custom_fields.dart#L8-L20), [boolean_custom_field_config.dart](lib/src/domain/entities/boolean_custom_field_config/boolean_custom_field_config.dart#L1-L13)

Because the map is untyped, the *query* side cannot know which subfields to select — so custom fields are injected through a **fragment-generation step** rather than a static fragment. `VendureUtils.replaceCustomFieldsFragment` walks a caller-supplied config map and rewrites a placeholder fragment (`fragment <Type>CustomFields on <Type> { __typename }`) into a populated one. The sentinel string `SCALAR_CUSTOM_FIELDS` selects the whole map as a scalar (`customFields`), while any other entry list generates an explicit subfield selection via `_generateFieldsRecursive`, which recurses into nested maps and always emits `__typename` first. This is the mechanism that lets a typed client request deployment-specific fields without regenerating code.

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L392-L433), [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L435-L458), [set_order_custom_fields_mutation.dart](lib/src/mutations/set_order_custom_fields_mutation.dart#L3-L18)

## Filter Parameters and the Operator Algebra

A `*FilterParameter` is a tree of **operators**, one per filterable field, plus two recursive self-references. `ProductFilterParameter` is the canonical shape: `and` and `or` are lists of the same type (enabling arbitrary boolean nesting), while each scalar field maps to a field-appropriate operator — `createdAt` to `DateOperators`, `name` to `StringOperators`, `enabled` to `BooleanOperators`, and `id` to `IdOperators`. The `ProductVariantFilterParameter` shows the numeric case, mapping `price`, `priceWithTax`, and `stockLevel` to `NumberOperators`. This uniform "field → operator" mapping is what makes the filter family mechanically generatable from the manifest's `crossRefs`.

Sources: [product_filter_parameter.dart](lib/src/domain/entities/product_filter_parameter/product_filter_parameter.dart#L13-L25), [product_variant_filter_parameter.dart](lib/src/domain/entities/product_variant_filter_parameter/product_variant_filter_parameter.dart#L13-L28), [collection_filter_parameter.dart](lib/src/domain/entities/collection_filter_parameter/collection_filter_parameter.dart#L13-L26)

The operators themselves form a small, closed algebra keyed by scalar type. Each operator is a struct of nullable comparison operands; the table below enumerates the five scalar operators and their operands, drawn directly from the generated entities.

| Operator | Operands | Typical fields |
| --- | --- | --- |
| `StringOperators` | `contains`, `eq`, `in_`, `isNull`, `notContains`, `notEq`, `notIn`, `regex` | `name`, `slug`, `emailAddress` |
| `IdOperators` | `eq`, `in_`, `isNull`, `notEq`, `notIn` | `id`, `productId`, `parentId` |
| `NumberOperators` | `between`, `eq`, `gt`, `gte`, `isNull`, `lt`, `lte` | `price`, `position`, `stockLevel` |
| `DateOperators` | `after`, `before`, `between`, `eq`, `isNull` | `createdAt`, `updatedAt` |
| `BooleanOperators` | `eq`, `isNull` | `enabled` |

Two operators carry a **range** operand rather than a scalar: `NumberOperators.between` takes a `NumberRange` (`start`/`end` doubles) and `DateOperators.between` takes a `DateRange`. The `in_`/`notIn` operands are lists, and the trailing underscore exists because `in` is a Dart reserved word — a wire-fidelity detail the generator handles so the Dart name stays legal while the JSON key remains `in`. There are parallel `*ListOperators` variants (`StringListOperators`, `NumberListOperators`, and so on) for fields whose value is itself a list.

Sources: [string_operators.dart](lib/src/domain/entities/string_operators/string_operators.dart#L8-L18), [id_operators.dart](lib/src/domain/entities/id_operators/id_operators.dart#L8-L15), [number_operators.dart](lib/src/domain/entities/number_operators/number_operators.dart#L8-L19), [date_operators.dart](lib/src/domain/entities/date_operators/date_operators.dart#L8-L17), [boolean_operators.dart](lib/src/domain/entities/boolean_operators/boolean_operators.dart#L8-L12), [number_range.dart](lib/src/domain/entities/number_range/number_range.dart#L8-L12)

## Sort Parameters and the Two Anchor Enums

A `*SortParameter` is the simplest of the three families: every field is a `SortOrder`, and there are no operators or recursion. `ProductSortParameter` maps `createdAt`, `description`, `id`, `name`, `slug`, and `updatedAt` each to a `SortOrder`; `OrderSortParameter` is wider, exposing monetary and state fields (`total`, `subTotalWithTax`, `state`, `totalQuantity`) all as `SortOrder`. `SearchResultSortParameter` is the outlier that serves the search surface, offering only `name` and `price`. The sort family's uniformity is total — a sort parameter is nothing more than a sparse record of `SortOrder` values, one per sortable field.

Sources: [product_sort_parameter.dart](lib/src/domain/entities/product_sort_parameter/product_sort_parameter.dart#L8-L18), [order_sort_parameter.dart](lib/src/domain/entities/order_sort_parameter/order_sort_parameter.dart#L8-L25), [search_result_sort_parameter.dart](lib/src/domain/entities/search_result_sort_parameter/search_result_sort_parameter.dart#L8-L14)

Two enums anchor the filter and sort vocabularies, and both carry their **wire names** as `@JsonValue` annotations so GraphQL round-trips preserve the schema's exact vocabulary. `SortOrder` serializes as `ASC`/`DESC` (Dart values `asc`/`desc`), and `LogicalOperator` serializes as `AND`/`OR` (Dart values `and`/`or`). This is the enum-fidelity contract in miniature: the declaration order is the wire vocabulary, and the `@JsonValue` string is what actually crosses the wire.

Sources: [sort_order.dart](lib/src/domain/entities/enums/sort_order.dart#L4-L9), [logical_operator.dart](lib/src/domain/entities/enums/logical_operator.dart#L4-L9), [spec.md](specs/001-vendure-zuraffa-rewrite/spec.md#L207-L209)

## List Options: The Convergence Point

The `*ListOptions` type is where filter, sort, and pagination meet. Its five fields are identical across the family: `filter` (a `*FilterParameter`), `filterOperator` (a `LogicalOperator` that combines the filter's top-level clauses), `sort` (a `*SortParameter`), and the numeric `skip`/`take` pair. `ProductListOptions` and `OrderListOptions` differ only in the concrete filter and sort types they reference; `ProductVariantListOptions` follows the same pattern with its own variant-typed filter and sort. This is the object a caller constructs to describe "give me the second page of products, filtered by name, ordered by price."

Sources: [product_list_options.dart](lib/src/domain/entities/product_list_options/product_list_options.dart#L12-L19), [order_list_options.dart](lib/src/domain/entities/order_list_options/order_list_options.dart#L12-L19), [product_variant_list_options.dart](lib/src/domain/entities/product_variant_list_options/product_variant_list_options.dart#L12-L19)

At the repository boundary, the list-options object is serialized with a single `toJson()` call and placed under the `options` variable. `DataCatalogRepository.getProducts` passes `{"options": options?.toJson()}` alongside the query document and the `ProductList.fromJson` decoder, with `expectedDataType: 'products'` naming the root field. The `toJson()` extension is generated per entity (for example `ProductFilterParameterSerialization.toJson`), and because the generator marks these classes `explicitToJson: true`, the nested filter and sort serialize recursively — the operator subtrees and range objects all become plain JSON maps without any hand-written conversion.

Sources: [data_catalog_repository.dart](lib/src/data/repositories/data_catalog_repository.dart#L54-L63), [product_filter_parameter.zorphy.dart](lib/src/domain/entities/product_filter_parameter/product_filter_parameter.zorphy.dart#L450-L453), [product_list_options.zorphy.dart](lib/src/domain/entities/product_list_options/product_list_options.zorphy.dart#L11-L19)

## Paginated Shapes: The items/totalItems Contract

Every typed list query returns a `*List` shape with exactly two fields: `items` (a `List<T>` of the entity) and `totalItems` (an `int`). `ProductList` is `List<Product>` plus `int`; `OrderList` is `List<Order>` plus `int`; the pattern holds across all sixteen list shapes. The generated class also ships convenience helpers — `hasItems`/`noItems` extensions and a `ProductListFields` descriptor for query construction — but the wire contract is just the two fields. The corresponding query document selects `items { ...Entity }` and `totalItems`, binding the whole result to the `options` variable.

Sources: [product_list.dart](lib/src/domain/entities/product_list/product_list.dart#L10-L14), [order_list.dart](lib/src/domain/entities/order_list/order_list.dart#L10-L14), [product_list.zorphy.dart](lib/src/domain/entities/product_list/product_list.zorphy.dart#L120-L128), [get_products_query.dart](lib/src/queries/get_products_query.dart#L3-L14)

The raw escape hatch re-implements the same contract at runtime through a `PaginatedList<T>` interface and its `PaginatedListImpl<T>` implementation, which expose `items` and `totalItems` exactly as the generated shapes do. This lets `CustomOperations.queryListPaginated` and `mutateListPaginated` return a page for *any* document, not only the generated ones. The runtime `ListOptions` class is the untyped counterpart to the generated `*ListOptions`: it holds `skip`, `take`, and dynamically-typed `sort`/`filter`, and its `toJson()` emits only the non-null keys, serializing each value through a `_serialize` helper that prefers `toJson()` but tolerates a raw map.

Sources: [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L4-L52), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L145-L179)

The decode path is a small module interaction worth tracing. `queryListPaginated` merges the options into the variables under `options` via `_withOptions`, awaits the raw envelope from the datasource, normalizes it with `_normalizeEnvelope`, and hands it to `_paginate`. The `_paginate` helper is defensive: it throws if the envelope is null or not a map, and — critically — it throws if the map contains *neither* `items` nor `totalItems`, rather than silently returning an empty page. Only after those guards does it map each item through the caller's `fromJson` and read `totalItems` as a `num` coerced to `int`.

```mermaid
sequenceDiagram
    participant Caller
    participant Ops as CustomOperations
    participant DS as VendureDataSource
    participant Norm as _normalizeEnvelope
    participant Pag as _paginate
    participant Impl as PaginatedListImpl

    Caller->>Ops: queryListPaginated(query, fromJson, options)
    Ops->>Ops: _withOptions(variables, options)
    Ops->>DS: query(raw, variables, expectedDataType)
    DS-->>Ops: raw envelope (Map/List/scalar)
    Ops->>Norm: normalizeGraphQLData(__typename -> runtimeType)
    Norm-->>Ops: normalized data
    Ops->>Pag: _paginate(data, fromJson)
    alt missing items/totalItems
        Pag-->>Caller: throws VendureDataSourceException
    else valid page
        Pag->>Pag: map items via fromJson, read totalItems
        Pag->>Impl: PaginatedListImpl(items, totalItems)
        Impl-->>Caller: PaginatedList<T>
    end
```

Sources: [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L255-L303), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L234-L253)

## Wire Fidelity and __typename Normalization

A subtle but load-bearing detail ties the paginated path back to the enum and union machinery: before any `fromJson` runs, the raw envelope is normalized so that `__typename` becomes `runtimeType`. The `normalizeGraphQLData` routine rewrites every `__typename` key into a lower-cased `runtimeType` and, when `convertEnums` is enabled, converts mapped enum fields to their Dart form. This matters because `gql()` injects `__typename` into every selection set, and a polymorphic dispatcher (a zorphy `explicitSubTypes` `fromJson`) throws `UnsupportedError` on any server type it does not list — so stripping `__typename` before decode restores the pre-7.x behavior. The paginated suite pins this exactly: a nested `ChannelListing` loses its `__typename`, gains `runtimeType: 'channelListing'`, and decodes as the base type.

Sources: [vendure_utils.dart](lib/src/vendure/vendure_utils.dart#L127-L194), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L234-L253), [custom_operations_paginated_suite_test.dart](test/custom_operations_paginated_suite_test.dart#L70-L115)

The default `expectedDataType` completes the fidelity story. Because the client has already unwrapped the top-level `data` envelope, the default is `null` — the adapter returns the operation's single root field, or the whole envelope for a multi-field document — rather than the retired `'data'` default that named a key which cannot exist. For a paginated operation, a multi-field envelope that reaches `_paginate` without `items`/`totalItems` fails loudly instead of masquerading as an empty page, which is the exact regression the default-data-type suite guards.

Sources: [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L4-L25), [custom_operations.dart](lib/src/domain/operations/custom_operations.dart#L279-L291), [custom_operations_default_expected_data_type_suite_test.dart](test/custom_operations_default_expected_data_type_suite_test.dart#L129-L149)

## Where to Go Next

With the three vocabularies in hand, the natural next step is to see them applied to a concrete group. [Browsing the Catalog: Products, Collections, Facets, and Search](5-browsing-the-catalog-products-collections-facets-and-search) shows `ProductListOptions` in action against the catalog repository, while [Custom Group: Raw Documents, Pagination, and Header Extraction](25-custom-group-raw-documents-pagination-and-header-extraction) exercises the runtime `PaginatedList`/`ListOptions` escape hatch directly. To understand how the generated types above are produced and never hand-edited, return to [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest); for the enum wire-fidelity contract that the `SortOrder` and `LogicalOperator` enums exemplify, see [Enum Wire Fidelity and Value Normalization](20-enum-wire-fidelity-and-value-normalization).