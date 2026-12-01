The `catalog`, `customer`, and `system` operation groups are the read-mostly surface of the SDK: they turn a Vendure shop-api's product catalog, session identity, and reference data into typed Dart futures and streams. Where the [Order Group](22-order-group-mutations-state-transitions-and-typed-results) carries the transactional weight of checkout and the [Auth Group](23-auth-group-header-borne-tokens-refresh-and-credential-classification) owns the token lifecycle, these three groups answer the questions a storefront asks on every screen — *what can I buy, who is shopping, and what are my options?* This page dissects each group method-by-method, then shows the shared mechanics (envelope keys, fragments, option objects, and the in-memory test seam) that make all three behave identically.

## The Three Groups at a Glance
Each group is a thin **operation facade** — a public class that holds a single repository reference and forwards every call to it. The facade adds no logic; it exists so the caller writes `vendure.catalog.getProducts(...)` rather than reaching through layers. Beneath each facade sits an abstract **domain repository**, a concrete **data repository** that assembles GraphQL documents and decodes entities, and the shared **outbound port** (`VendureDataSource`) that actually executes the document. This is the same four-layer stack the whole package uses, described fully in [Layered Structure: Facade, Use Cases, Repositories, Ports, Adapters](10-layered-structure-facade-use-cases-repositories-ports-adapters).

```mermaid
classDiagram
    class Vendure {
        +CatalogOperations catalog
        +CustomerOperations customer
        +SystemOperations system
    }
    class CatalogOperations {
        +getProducts()
        +getCollections()
        +searchCatalog()
    }
    class CustomerOperations {
        +getActiveCustomer()
        +updateCustomer()
        +activeCustomerStream()
    }
    class SystemOperations {
        +getAvailableCountries()
        +getFacets()
        +getFacet()
    }
    class CatalogRepository
    class CustomerRepository
    class SystemRepository
    class VendureDataSource {
        +query()
        +mutate()
        +queryList()
        +subscribe()
    }
    Vendure --> CatalogOperations
    Vendure --> CustomerOperations
    Vendure --> SystemOperations
    CatalogOperations --> CatalogRepository
    CustomerOperations --> CustomerRepository
    SystemOperations --> SystemRepository
    CatalogRepository --> VendureDataSource
    CustomerRepository --> VendureDataSource
    SystemRepository --> VendureDataSource
```

The facade constructs all three in its private constructor, injecting the matching repository and — uniquely for the customer group — a stream-provider callback so the live subscription can reach back to the facade's own `activeCustomerStream` implementation. The table below summarizes the surface each group exposes.

| Group | Facade class | Methods | Result kinds |
|-------|--------------|---------|--------------|
| Catalog | `CatalogOperations` | 11 (all queries) | `ProductList`, `Product`, `CollectionList`, `Collection`, `SearchResponse` |
| Customer | `CustomerOperations` | 7 + 1 stream | `Customer?`, `CurrentUser?`, `Channel`, `Customer`, `Address`, `Success`, `Stream<Customer>` |
| System | `SystemOperations` | 3 (all queries) | `List<Country>`, `FacetList`, `Facet` |

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L69-L78), [catalog_operations.dart](lib/src/domain/operations/catalog_operations.dart#L4-L54), [customer_operations.dart](lib/src/domain/operations/customer_operations.dart#L11-L64), [system_operations.dart](lib/src/domain/operations/system_operations.dart#L4-L20)

## The Catalog Group
`CatalogOperations` is the storefront's browse layer: eleven query methods, zero mutations, each returning a fully decoded zorphy entity. Every method is a one-line delegation to `CatalogRepository`, which the data layer implements by naming a `const` GraphQL document, a variables map, a `fromJson` decoder, and an **`expectedDataType`** — the root-field key the response envelope is unwrapped by. The product methods split into list and single-entity forms: `getProducts` returns a paginated `ProductList`, while `getProductById` and `getProductBySlug` each return one `Product`, discriminated purely by whether the caller passes `id` or `slug`.

Sources: [catalog_operations.dart](lib/src/domain/operations/catalog_operations.dart#L21-L35), [data_catalog_repository.dart](lib/src/data/repositories/data_catalog_repository.dart#L54-L96)

The collection methods reveal a deliberate design pattern: a base set (`getCollections`, `getCollectionById`, `getCollectionBySlug`) plus four **depth-variant** methods that swap the GraphQL fragment to control how much of the collection tree is fetched. `getCollectionWithParent` walks upward, `getCollectionWithChildren` walks downward, `getCollectionWithParentChildren` fetches both directions at once, and `getCollectionListWithParentChildren` applies that shape across a paginated list. The variant is selected entirely by which document constant the repository references — the caller sees only a method name.

| Method | Returns | Document key | `expectedDataType` |
|--------|---------|--------------|--------------------|
| `getProducts` | `ProductList` | `getProductsQuery` | `products` |
| `getProductById` / `getProductBySlug` | `Product` | `getProductByIdQuery` / `getProductBySlugQuery` | `product` |
| `getCollections` | `CollectionList` | `getCollectionsQuery` | `collections` |
| `getCollectionById` / `getCollectionBySlug` | `Collection` | `getCollectionByIdQuery` / `getCollectionBySlugQuery` | `collection` |
| `searchCatalog` | `SearchResponse` | `searchCatalogQuery` | `search` |
| `getCollectionWithParentChildren` | `Collection` | `getCollectionWithParentChildrenQuery` | `collection` |
| `getCollectionWithParent` | `Collection` | `getCollectionWithParentQuery` | `collection` |
| `getCollectionWithChildren` | `Collection` | `getCollectionWithChildrenQuery` | `collection` |
| `getCollectionListWithParentChildren` | `CollectionList` | `getCollectionListWithParentChildrenQuery` | `collections` |

Sources: [data_catalog_repository.dart](lib/src/data/repositories/data_catalog_repository.dart#L21-L142), [get_collections_query.dart](lib/src/queries/get_collections_query.dart#L1-L91)

`searchCatalog` is the catalog's one aggregate call. It takes a `SearchInput` (term, collection scope, facet-value filters, in-stock flag, pagination, and sort) and returns a `SearchResponse` that bundles three result sets — matching `SearchResult` items, aggregated `facetValues` with counts, and matching `collections` with counts — so a single round-trip powers a search results page with faceted refinement.

Sources: [search_catalog_query.dart](lib/src/queries/search_catalog_query.dart#L4-L29), [search_input.dart](lib/src/domain/entities/search_input/search_input.dart#L12-L22), [search_response.dart](lib/src/domain/entities/search_response/search_response.dart#L13-L18)

The documents themselves are **composed from reusable fragments**. `getProductsQuery` concatenates `productFragment` (which itself stitches together `productVariantFragment`, `productOptionGroupFragment`, and asset/facet fragments) with a small query body selecting `items { ...Product }` and `totalItems`. This fragment-composition keeps every catalog document consistent: a `Product` looks the same whether it arrives via `getProducts`, `getProductById`, or nested inside an order line.

Sources: [get_products_query.dart](lib/src/queries/get_products_query.dart#L1-L14), [catalog_fragment.dart](lib/src/fragments/catalog_fragment.dart#L53-L100)

Pagination and filtering flow through the `*ListOptions` entities. `ProductListOptions` and `CollectionListOptions` share the same shape — `filter`, `filterOperator`, `skip`, `sort`, `take` — with `CollectionListOptions` adding `topLevelOnly` to restrict results to root collections. The repository serializes the options object with `options?.toJson()` and passes it as the single `options` variable, so an omitted options object yields a `null` variable and the server applies its defaults.

Sources: [product_list_options.dart](lib/src/domain/entities/product_list_options/product_list_options.dart#L13-L19), [collection_list_options.dart](lib/src/domain/entities/collection_list_options/collection_list_options.dart#L13-L20), [data_catalog_repository.dart](lib/src/data/repositories/data_catalog_repository.dart#L21-L30)

## The Customer Group
`CustomerOperations` is the identity-and-profile layer. It is the only one of the three whose constructor takes a second argument: an `ActiveCustomerStreamProvider` typedef — a function returning `Stream<Customer>` — which the facade wires to its own live-stream method. The first four methods are **nullable-tolerant reads**: `getActiveCustomer` and `getCurrentUser` both return nullable types (`Customer?`, `CurrentUser?`) because a guest session legitimately has no customer or user, while `getActiveChannel` returns a non-null `Channel` describing the active sales channel.

Sources: [customer_operations.dart](lib/src/domain/operations/customer_operations.dart#L5-L30), [data_customer_repository.dart](lib/src/data/repositories/data_customer_repository.dart#L23-L54)

The remaining methods are **mutations** that reshape the customer record. `updateCustomer` takes an `UpdateCustomerInput` (title, first/last name, phone, custom fields) and returns the updated `Customer`; the address methods `createCustomerAddress` and `updateCustomerAddress` each take their respective input and return an `Address`; and `deleteCustomerAddress` takes an `id` and returns a `Success` wrapper. Note the return-type asymmetry — deletion yields `Success` (a `{ success: bool }` object) rather than the deleted entity, matching Vendure's mutation contract.

| Method | Kind | Input | Returns | `expectedDataType` |
|--------|------|-------|---------|--------------------|
| `getActiveCustomer` | query | — | `Customer?` | `activeCustomer` |
| `getCurrentUser` | query | — | `CurrentUser?` | `me` |
| `getActiveChannel` | query | — | `Channel` | `activeChannel` |
| `updateCustomer` | mutation | `UpdateCustomerInput` | `Customer` | `updateCustomer` |
| `createCustomerAddress` | mutation | `CreateAddressInput` | `Address` | `createCustomerAddress` |
| `updateCustomerAddress` | mutation | `UpdateAddressInput` | `Address` | `updateCustomerAddress` |
| `deleteCustomerAddress` | mutation | `id` | `Success` | `deleteCustomerAddress` |

Sources: [customer_operations.dart](lib/src/domain/operations/customer_operations.dart#L32-L46), [data_customer_repository.dart](lib/src/data/repositories/data_customer_repository.dart#L56-L98)

The `updateCustomer` and `deleteCustomerAddress` documents use **inline fragments** (`... on Customer`, `... on Success`) because Vendure returns those mutations as a union/result type; the inline fragment narrows the payload to the variant the SDK decodes. By contrast the address mutations return `Address` directly and select `...Address` with no inline narrowing — a subtle wire-fidelity detail the repository encodes per method.

Sources: [update_customer_mutation.dart](lib/src/mutations/update_customer_mutation.dart#L3-L13), [delete_customer_address_mutation.dart](lib/src/mutations/delete_customer_address_mutation.dart#L1-L9), [create_customer_address_mutation.dart](lib/src/mutations/create_customer_address_mutation.dart#L3-L11)

The group's distinguishing feature is its **live customer stream**. `activeCustomerStream` guards against an uninitialized provider (throwing a clear `Exception` if the facade was built without one), then delegates to the provider with `websocketEndpoint`, `convertEnums`, and `includeInitialValue` flags. The facade-level provider is `Vendure.activeCustomerStream`, an `async*` generator that — when `includeInitialValue` is true — first awaits `customer.getActiveCustomer()` and yields the current customer (best-effort, swallowing errors) before subscribing to the `activeCustomerStream` GraphQL subscription.

```mermaid
sequenceDiagram
    participant App
    participant CO as CustomerOperations
    participant Facade as Vendure
    participant DS as VendureDataSource
    App->>CO: activeCustomerStream(includeInitialValue: true)
    CO->>Facade: _activeCustomerStreamProvider(...)
    Facade->>CO: getActiveCustomer()
    CO-->>Facade: Customer? (initial)
    Facade-->>App: yield initial Customer (if any)
    Facade->>DS: subscribe(activeCustomerStreamSubscription)
    DS-->>App: Stream<Customer> (live events)
```

Sources: [customer_operations.dart](lib/src/domain/operations/customer_operations.dart#L48-L63), [vendure.dart](lib/src/vendure/vendure.dart#L590-L623), [active_customer_stream_subscription.dart](lib/src/subscriptions/active_customer_stream_subscription.dart#L3-L11)

The customer documents lean on two shared fragments: `customerFragment` (id, timestamps, title, names, phone, email) for the customer queries and stream, and `channelFragment` for the active channel. The `getCurrentUser` query is hand-written inline (selecting `me { id identifier channels { id token code } }`) rather than fragment-composed, because `CurrentUser` is a distinct shape from `Customer`.

Sources: [customer_fragment.dart](lib/src/fragments/customer_fragment.dart#L1-L13), [get_active_customer_query.dart](lib/src/queries/get_active_customer_query.dart#L3-L11), [get_current_user_query.dart](lib/src/queries/get_current_user_query.dart#L1-L13)

## The System Group
`SystemOperations` is the smallest group — three read methods covering the reference data a storefront needs to render address forms and faceted navigation. `getAvailableCountries` is the only method in the entire SDK that uses the port's **`queryList`** verb: it returns a bare `List<Country>` decoded element-by-element, because Vendure's `availableCountries` field is a list at the envelope root rather than a paginated `{ items, totalItems }` object. The two facet methods mirror the catalog's list/single split: `getFacets` returns a paginated `FacetList`, and `getFacet` returns one `Facet` by `id`.

Sources: [system_operations.dart](lib/src/domain/operations/system_operations.dart#L9-L19), [data_system_repository.dart](lib/src/data/repositories/data_system_repository.dart#L19-L50)

| Method | Port verb | Returns | `expectedDataType` |
|--------|-----------|---------|--------------------|
| `getAvailableCountries` | `queryList` | `List<Country>` | `availableCountries` |
| `getFacets` | `query` | `FacetList` | `facets` |
| `getFacet` | `query` | `Facet` | `facet` |

The `queryList` distinction matters: `query`/`mutate` expect a JSON object at the envelope key and hand it to `fromJson`, whereas `queryList` expects a JSON **list** and maps `fromJson` over each element (or casts raw scalars when no decoder is given). Choosing the wrong verb for `availableCountries` would fail the decoder, so the system repository's use of `queryList` is a correctness requirement, not a style choice — the contract is documented on the port itself.

Sources: [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L53-L65), [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L138-L182), [get_available_countries_query.dart](lib/src/queries/get_available_countries_query.dart#L3-L11)

Facet documents compose `facetFragment` from the shared fragment file, and `FacetListOptions` carries the same `filter`/`filterOperator`/`skip`/`sort`/`take` shape as the catalog's option objects. `getFacets` serializes those options into the `options` variable exactly as the catalog repository does, keeping the pagination contract uniform across groups.

Sources: [get_facets_query.dart](lib/src/queries/get_facets_query.dart#L3-L14), [facet_list_options.dart](lib/src/domain/entities/facet_list_options/facet_list_options.dart#L13-L19), [data_system_repository.dart](lib/src/data/repositories/data_system_repository.dart#L30-L39)

## Shared Mechanics Across the Three Groups
Although the three groups expose different vocabularies, they ride identical infrastructure, which is why a developer who learns one can predict the others. Every data repository method follows the same four-argument convention — **document, variables, `fromJson`, `expectedDataType`** — and the `expectedDataType` string is the single source of truth for envelope unwrapping. The GraphQL adapter splits the expected key on dots to navigate nested paths and, when the key is `null`, falls back to the document's single root field; a present-but-null root field counts as a legitimate answer rather than an error.

Sources: [data_catalog_repository.dart](lib/src/data/repositories/data_catalog_repository.dart#L21-L30), [data_customer_repository.dart](lib/src/data/repositories/data_customer_repository.dart#L23-L32), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L39), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L560-L586)

The **runtime setters** on the facade indirectly steer all three groups. Calling `Vendure.setLanguageCode`, `setChannelToken`, or `setApiKey` mutates the shared context the transport reads when assembling headers per request, so a catalog browse or customer read issued after a setter change is routed to the new channel/language without re-initializing. The setters and their getters are defined on the facade and exercised by the lifecycle tests.

Sources: [vendure.dart](lib/src/vendure/vendure.dart#L543-L569), [facade_suite_test.dart](test/facade_suite_test.dart#L78-L93)

The **entity vocabulary** these groups return is zorphy-generated from the schema manifest and re-exported through a single barrel. `Product`, `Collection`, `Customer`, `Address`, `Country`, `Facet`, `SearchResponse`, and the option/input types (`ProductListOptions`, `SearchInput`, `UpdateCustomerInput`, `CreateAddressInput`, `UpdateAddressInput`, `FacetListOptions`) all live under `lib/src/domain/entities` and are surfaced together, so a single `import 'package:vendure/vendure.dart'` gives access to every type these methods produce or consume. The generation and manifest story is told in [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest).

Sources: [exports.dart](lib/src/domain/entities/exports.dart#L1-L27), [vendure.dart](lib/vendure.dart#L17-L38), [product_list_options.dart](lib/src/domain/entities/product_list_options/product_list_options.dart#L10-L19)

## Testing These Groups Offline
Because every repository call funnels through the `VendureDataSource` port, all three groups are testable in pure Dart with **no server** by binding the `InMemoryVendureDataSource`. Tests `script` a payload keyed by the same `expectedDataType` the repository declares, invoke a group method, and then assert both the decoded entity and the recorded outbound request (document, variables, headers, mutation flag). A scripted miss resolves to an empty map, and an optional `error` forces the port's single failure path. This is the seam the whole suite relies on and is detailed in [Scripted Testing with the In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource).

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L31-L113), [vendure.dart](lib/src/vendure/vendure.dart#L346-L369), [facade_suite_test.dart](test/facade_suite_test.dart#L47-L61)

The facade lifecycle test confirms all three groups are constructed and exposed as the correct types (`vendure.catalog` is `CatalogOperations`, `vendure.customer` is `CustomerOperations`, `vendure.system` is `SystemOperations`), which is the contract every downstream test builds on. What each suite pins down across the whole package is catalogued in [Test Suite Map: What Each Suite Pins Down](26-test-suite-map-what-each-suite-pins-down).

Sources: [facade_suite_test.dart](test/facade_suite_test.dart#L47-L61)

## Where to Go Next
With the read-side groups mapped, the natural next step is the group that closes the loop on raw access: [Custom Group: Raw Documents, Pagination, and Header Extraction](25-custom-group-raw-documents-pagination-and-header-extraction). To understand the transport that actually carries these documents — endpoint routing, header vocabulary, and the link chain — read [Request Assembly: Endpoint Routing, Header Vocabulary, and Link Chain](14-request-assembly-endpoint-routing-header-vocabulary-and-link-chain), and for how the envelope is cracked open see [Response Envelope Extraction and Root-Field Resolution](15-response-envelope-extraction-and-root-field-resolution). The catalog browse flows introduced here are expanded end-to-end in [Browsing the Catalog: Products, Collections, Facets, and Search](5-browsing-the-catalog-products-collections-facets-and-search), and the customer session/stream is set up in [Opening a Customer Session: Native, Firebase, Custom, and API-Key Entry Points](3-opening-a-customer-session-native-firebase-custom-and-api-key-entry-points).