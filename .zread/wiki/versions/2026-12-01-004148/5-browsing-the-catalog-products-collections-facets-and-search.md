Browsing is the read-only half of a storefront: a shopper lands on a category page, filters a grid, opens a product, and types into a search box. In this SDK that entire surface lives behind one object — `vendure.catalog` — a typed façade over Vendure's shop-api GraphQL queries. This page walks a beginner through the four things a catalog browser actually does (list products, walk collections, read facets, and search), shows exactly which Dart call maps to which GraphQL document, and explains how the typed result travels back up through the layers. By the end you will be able to render a product grid, a category tree, and a search results page without touching a raw query string.

Sources: [vendure.dart](lib/vendure.dart#L1-L14), [catalog_operations.dart](lib/src/domain/operations/catalog_operations.dart#L4-L54)

## The Catalog Seam at a Glance
Every catalog call follows the same four-layer path, and understanding this one path explains all eleven methods. The `CatalogOperations` object is the public entry point; it forwards to a `CatalogRepository` interface; the `DataCatalogRepository` implements that interface by assembling a GraphQL document plus variables and handing them to the `VendureDataSource` port; and the port's adapter (GraphQL on a device, in-memory in tests) executes the document and decodes the JSON into a typed entity. The repository never knows whether a real server or a scripted map answered it.

```mermaid
flowchart TD
    App["Your app<br/>vendure.catalog.getProducts(...)"] --> Ops["CatalogOperations<br/>(public facade group)"]
    Ops --> Repo["CatalogRepository<br/>(domain interface)"]
    Repo --> Data["DataCatalogRepository<br/>builds document + variables"]
    Data --> Port["VendureDataSource.query&lt;T&gt;<br/>(outbound port)"]
    Port --> GQL["GraphQL adapter<br/>(real device transport)"]
    Port --> Mem["InMemory adapter<br/>(scripted tests)"]
    GQL --> Shop["Vendure shop-api"]
    Shop --> GQL
    GQL --> Entity["Typed entity<br/>ProductList / CollectionList / SearchResponse"]
    Mem --> Entity
```

The key architectural idea for a beginner is that **`expectedDataType` is the bridge between a GraphQL response and a Dart type**. It names the root field the adapter should pull out of the response envelope (`{data: {products: ...}}` → `products`), and the same string is the key an in-memory test script uses to look up its canned payload. The table below is the complete catalog method set and the root field each one extracts.

| Method on `vendure.catalog` | Returns | GraphQL root field (`expectedDataType`) |
|---|---|---|
| `getProducts({options})` | `ProductList` | `products` |
| `getProductById({id})` | `Product` | `product` |
| `getProductBySlug({slug})` | `Product` | `product` |
| `getCollections({options})` | `CollectionList` | `collections` |
| `getCollectionById({id})` | `Collection` | `collection` |
| `getCollectionBySlug({slug})` | `Collection` | `collection` |
| `getCollectionWithParentChildren({id})` | `Collection` | `collection` |
| `getCollectionWithParent({id})` | `Collection` | `collection` |
| `getCollectionWithChildren({id})` | `Collection` | `collection` |
| `getCollectionListWithParentChildren({options})` | `CollectionList` | `collections` |
| `searchCatalog({input})` | `SearchResponse` | `search` |

Sources: [catalog_operations.dart](lib/src/domain/operations/catalog_operations.dart#L9-L53), [data_catalog_repository.dart](lib/src/data/repositories/data_catalog_repository.dart#L21-L142), [vendure_datasource.dart](lib/src/domain/datasources/vendure_datasource.dart#L14-L39)

## Listing and Opening Products
The workhorse call is `getProducts`, which returns a `ProductList` — a thin wrapper of `items` (a `List<Product>`) plus `totalItems` for building pagination controls. Its single optional argument, `ProductListOptions`, carries the four levers every grid needs: `skip` and `take` for paging, `sort` for ordering, and `filter` (with `filterOperator`) for narrowing. Because every field is nullable, calling `getProducts()` with no options returns the shop's default first page.

```dart
final page = await vendure.catalog.getProducts(
  options: ProductListOptions(
    skip: 0,
    take: 20,
    sort: ProductSortParameter(name: SortOrder.ASC),
  ),
);

for (final product in page.items) {
  print('${product.name} — ${product.slug}');
}
print('Showing ${page.items.length} of ${page.totalItems}');
```

Once a shopper taps a card you open a single product either by its stable `id` (`getProductById`) or, more commonly for shareable URLs, by its human-readable `slug` (`getProductBySlug`). Both return a fully-populated `Product` whose `variants` list carries the purchasable units — each `ProductVariant` exposes `price`, `priceWithTax`, `sku`, `stockLevel`, and its own `facetValues`. That is the natural hand-off point to the cart flow: the variant you pick here is what an add-to-cart mutation consumes.

| Option field | Type | Purpose |
|---|---|---|
| `skip` | `int?` | Number of records to skip (page offset) |
| `take` | `int?` | Maximum records to return (page size) |
| `sort` | `ProductSortParameter?` | Order by `name`, `slug`, `createdAt`, `updatedAt`, `id`, `description` |
| `filter` | `ProductFilterParameter?` | Field predicates (`name`, `slug`, `enabled`, `createdAt`, …) |
| `filterOperator` | `LogicalOperator?` | Combine filters with `AND` / `OR` |

Sources: [get_products_query.dart](lib/src/queries/get_products_query.dart#L3-L14), [product_list.dart](lib/src/domain/entities/product_list/product_list.dart#L11-L14), [product_list_options.dart](lib/src/domain/entities/product_list_options/product_list_options.dart#L13-L19), [product.dart](lib/src/domain/entities/product/product.dart#L16-L32), [product_variant.dart](lib/src/domain/entities/product_variant/product_variant.dart#L17-L36), [get_product_by_slug_query.dart](lib/src/queries/get_product_by_slug_query.dart#L3-L11)

## Walking Collections
Collections are Vendure's category tree, and the catalog group gives you two shapes for reading them. The simple pair — `getCollections` and `getCollectionBySlug` / `getCollectionById` — returns flat `Collection` / `CollectionList` objects using the base `Collection` fragment (id, name, slug, breadcrumbs, assets, filters, `parentId`). The `CollectionListOptions` you pass here adds one extra lever beyond the product options: `topLevelOnly`, which restricts the list to root categories for a top navigation menu.

```dart
final roots = await vendure.catalog.getCollections(
  options: CollectionListOptions(topLevelOnly: true),
);

final category = await vendure.catalog.getCollectionBySlug(slug: 'men');
print('${category.name}: ${category.description}');
```

The remaining four methods exist because a category page often needs to render a subtree in one round-trip, and each selects a **different GraphQL fragment** so the response carries exactly the relations you asked for. This is the one place in the catalog where the method name encodes the response shape, so the mapping is worth memorizing.

| Method | Extra data fetched | Fragment used |
|---|---|---|
| `getCollectionWithParent` | the collection's `parent` | `CollectionWithParent` |
| `getCollectionWithChildren` | the collection's `children` | `CollectionWithChildren` |
| `getCollectionWithParentChildren` | both `parent` and `children` | `CollectionWithParentChildren` |
| `getCollectionListWithParentChildren` | a **list** where each item has `parent` + `children` | `CollectionWithParentChildren` |

Sources: [get_collections_query.dart](lib/src/queries/get_collections_query.dart#L3-L90), [collection_list_options.dart](lib/src/domain/entities/collection_list_options/collection_list_options.dart#L13-L20), [collection.dart](lib/src/domain/entities/collection/collection.dart#L16-L35), [catalog_fragment.dart](lib/src/fragments/catalog_fragment.dart#L552-L710)

## Reading Facets (via the System Group)
Here is a detail that surprises most newcomers: **facets are not on `vendure.catalog`**. The typed facet reads — `getFacets({options})` and `getFacet({id})` — live on `vendure.system`, because Vendure models facets as part of the channel's global configuration rather than the product catalog. They return `FacetList` / `Facet` objects, each `Facet` carrying its `values` (a list of `FacetValue`, each with its own `code` and `name`). The practical consequence is that when you build a faceted filter sidebar you call two different groups: `system` to load the facet taxonomy, and `catalog` (via search) to load the products.

```dart
final facets = await vendure.system.getFacets();
for (final facet in facets.items) {
  print('${facet.name}: ${facet.values.map((v) => v.name).join(', ')}');
}
```

Facets also surface *inside* the catalog reads without any extra call: every `Product` and `ProductVariant` exposes its own `facetValues`, and — as the next section shows — a search response returns aggregated `facetValues` with counts. So you have three complementary ways to read facets depending on whether you need the taxonomy, a product's tags, or search-driven counts.

Sources: [system_operations.dart](lib/src/domain/operations/system_operations.dart#L13-L19), [data_system_repository.dart](lib/src/data/repositories/data_system_repository.dart#L30-L50), [get_facets_query.dart](lib/src/queries/get_facets_query.dart#L3-L14), [facet.dart](lib/src/domain/entities/facet/facet.dart#L14-L25)

## Searching the Catalog
Search is the richest catalog call because it returns four things at once. `searchCatalog` takes a `SearchInput` and returns a `SearchResponse` bundling `items` (the matching `SearchResult`s), `totalItems`, aggregated `facetValues` (each with a `count`, perfect for "shirt (12)" labels), and matching `collections`. A single request therefore powers the results grid, the result count, the faceted-refinement sidebar, and the "browse by category" suggestions.

```dart
final response = await vendure.catalog.searchCatalog(
  input: SearchInput(
    term: 'linen shirt',
    inStock: true,
    take: 10,
  ),
);

for (final hit in response.items) {
  print('${hit.productName} (score ${hit.score})');
}
for (final facet in response.facetValues) {
  print('${facet.facetValue.name}: ${facet.count}');
}
```

The `SearchInput` fields map directly onto a typical search bar's needs, and one field is worth calling out: `facetValueFilters` (a list of `FacetValueFilterInput`, each with `and` / `or` string lists) is how you translate a clicked facet chip back into a query. The `SearchResult.price` and `priceWithTax` fields are a **sealed union** — either a `PriceRange` (min/max) or a `SinglePrice` (value) — so you switch on the variant to render a price label correctly.

| `SearchInput` field | Type | Purpose |
|---|---|---|
| `term` | `String?` | Free-text search string |
| `collectionId` / `collectionSlug` | `String?` | Restrict results to one collection |
| `facetValueFilters` | `List<FacetValueFilterInput>?` | Facet-chip refinement (`and` / `or`) |
| `inStock` | `bool?` | Only in-stock variants |
| `groupByProduct` | `bool?` | Collapse variants into their product |
| `skip` / `take` | `int?` | Paging |
| `sort` | `SearchResultSortParameter?` | Order by relevance/price/etc. |

Sources: [search_catalog_query.dart](lib/src/queries/search_catalog_query.dart#L4-L29), [search_input.dart](lib/src/domain/entities/search_input/search_input.dart#L12-L22), [search_response.dart](lib/src/domain/entities/search_response/search_response.dart#L13-L18), [search_result.dart](lib/src/domain/entities/search_result/search_result.dart#L13-L31), [search_result_price.dart](lib/src/domain/entities/search_result_price/search_result_price.dart#L9-L50), [facet_value_filter_input.dart](lib/src/domain/entities/facet_value_filter_input/facet_value_filter_input.dart#L9-L12)

## How the Typed Result Travels Back
Every method on `DataCatalogRepository` is a four-line assembly of the same ingredients: a query document (a shared fragment concatenated with a query string), a `variables` map (`options?.toJson()` for the list calls, `{'id': id}` or `{'slug': slug}` for the single-record calls, `{'input': input.toJson()}` for search), a `fromJson` decoder, and the `expectedDataType` root-field name. The GraphQL adapter then unwraps the response envelope by walking that root-field path and feeds the extracted map to `fromJson`, so a `getProducts` call yields a real `ProductList` and never a raw `Map`.

```mermaid
flowchart LR
    A["getProductsQuery<br/>(fragment + query)"] --> B["variables:<br/>options.toJson()"]
    B --> C["VendureDataSource.query<br/>expectedDataType: 'products'"]
    C --> D["Envelope:<br/>data.products"]
    D --> E["ProductList.fromJson"]
    E --> F["ProductList<br/>items + totalItems"]
```

The fragments themselves are compositional: the `Product` fragment embeds `ProductVariant`, `ProductOptionGroup`, `Asset`, and `FacetValue` fragments, so one `getProducts` document fetches a fully-rendered card in a single request. When you want a leaner or different payload you do not edit these constants — you reach for the custom group's raw documents, which is covered in the deep-dive on the custom group.

Sources: [data_catalog_repository.dart](lib/src/data/repositories/data_catalog_repository.dart#L54-L96), [graphql_vendure_datasource.dart](lib/src/data/datasources/graphql/graphql_vendure_datasource.dart#L680-L727), [catalog_fragment.dart](lib/src/fragments/catalog_fragment.dart#L53-L100), [shared_fragment.dart](lib/src/fragments/shared_fragment.dart#L186-L271)

## Testing Catalog Reads Offline
Because the repository talks only to the `VendureDataSource` port, you can exercise every catalog method in pure Dart with the in-memory adapter — no server, no network. You construct an `InMemoryVendureDataSource` with a `script` map keyed by the same `expectedDataType` strings from the table above (`'products'`, `'collections'`, `'search'`, …), and each call returns the matching canned payload decoded into the real entity type. This is the fastest way to iterate on a storefront UI, and it is the subject of its own guide.

| Production | Offline test |
|---|---|
| `GraphQLVendureDataSource` over HTTP | `InMemoryVendureDataSource(script: {...})` |
| Envelope unwrapped by `expectedDataType` | `script[expectedDataType]` returns the payload |
| Real `ProductList.fromJson` decode | Same `fromJson` decode on the scripted map |

Sources: [in_memory_vendure_datasource.dart](lib/src/data/datasources/in_memory/in_memory_vendure_datasource.dart#L31-L136), [vendure.dart](lib/src/vendure/vendure.dart#L40-L78)

## Where to Go Next
You now have the full read-side vocabulary: `catalog` for products, collections, and search, and `system` for the facet taxonomy. The natural next step is to turn a browsed `ProductVariant` into an order, which the cart-to-checkout flow covers end to end. If you want the full method-by-method reference for these groups (including the customer and system reads that flank the catalog), the operation-groups deep dive is the place; and to see how the generated entities and their filter/sort option types are produced from the schema, read the generated-entity vocabulary page.

- Continue with [Cart to Checkout: Active Order, Items, Addresses, Shipping, Payment](4-cart-to-checkout-active-order-items-addresses-shipping-payment) to convert a browsed variant into an order.
- Go deeper with [Catalog, Customer, and System Groups](24-catalog-customer-and-system-groups) for the complete group reference.
- Understand the types with [Generated Entity Vocabulary and the Schema Manifest](18-generated-entity-vocabulary-and-the-schema-manifest).
- Learn the offline workflow in [Scripted Testing with the In-Memory Datasource](6-scripted-testing-with-the-in-memory-datasource).