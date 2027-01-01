import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/operations/search_catalog_operation.dart';
import '../../domain/entities/types/collection.dart';
import '../../domain/entities/types/facet.dart';
import '../../domain/entities/types/product.dart';
import '../../domain/entities/types/search_response.dart';
import 'vendure_catalog_mapping.dart';
import 'vendure_commerce_decode.dart';
import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';
import 'vendure_commerce_usecase.dart';
import 'vendure_search_mapping.dart';
import 'vendure_store_repository.dart';
import 'vendure_product_mapping.dart';

/// A paginated answer: the page's items and the server's total count.
typedef VendurePage<T> = ({List<T> items, int totalItems});

/// Drops `null` entries so a GraphQL input object only carries what the
/// caller actually set.
Map<String, Object?> pruneNulls(Map<String, Object?> values) =>
    <String, Object?>{
      for (final entry in values.entries)
        if (entry.value != null) entry.key: entry.value,
    };

/// Decodes a `{items, totalItems}` connection into a [VendurePage].
Object _principalId(VendureCommerceIntent intent) {
  final id = intent.variables['id'];
  if (id == null) {
    throw AppFailure.unexpected(
      message: 'The ${intent.operation.name} intent carries no id variable',
      code: 'vendure.missing_id',
    );
  }
  return id;
}

VendurePage<T> decodeConnection<T>(
  Map<String, Object?> connection, {
  required String path,
  required T Function(Map<String, Object?> item, String itemPath) decodeItem,
}) {
  final rawItems = commerceList(connection['items'], path: '$path/items');
  final items = <T>[
    for (var index = 0; index < rawItems.length; index++)
      decodeItem(
        commerceObject(rawItems[index], path: '$path/items[$index]'),
        '$path/items[$index]',
      ),
  ];
  final total = connection['totalItems'];
  return (
    items: List<T>.unmodifiable(items),
    totalItems: total is num ? total.toInt() : items.length,
  );
}

/// The catalog domain: products, collections, facets and search, read through
/// the [ZfaStore].
///
/// List answers decode the lean list documents into summaries and do NOT
/// write them into the full-entity store: a summary has the unselected
/// relations empty, and a cache-first detail read must never serve it as the
/// detail. Detail answers are true read-through: a cached full entity is
/// served without a request, and [VendureCachedUseCase] replaces it on
/// refresh.
final class VendureCatalog {
  /// Wires the catalog use cases over [gateway].
  VendureCatalog({
    required VendureCommerceGateway gateway,
    required this.productStore,
    required this.collectionStore,
    required this.facetStore,
  }) : getProducts = VendureCommerceUseCase<VendurePage<Product>>(
         gateway: gateway,
         operation: VendureCommerceOperation.products,
         decode: (payload) => decodeConnection(
           commerceField(payload, 'products'),
           path: '/products',
           decodeItem: (item, path) => productSummaryFromWire(item, path: path),
         ),
       ),
       getProductById = VendureCachedUseCase<Product>(
         gateway: gateway,
         operation: VendureCommerceOperation.productById,
         repository: productStore,
         keyOf: (intent) => _principalId(intent),
         decode: (payload) => _decodeOneMapped<Product>(
           payload,
           'product',
           productDetailFromWire,
         ),
       ),
       getProductBySlug = VendureCommerceUseCase<Product>(
         gateway: gateway,
         operation: VendureCommerceOperation.productBySlug,
         onValue: (product, ctx) => productStore.put(product, ctx),
         decode: (payload) => _decodeOneMapped<Product>(
           payload,
           'product',
           productDetailFromWire,
         ),
       ),
       getCollections = VendureCommerceUseCase<VendurePage<Collection>>(
         gateway: gateway,
         operation: VendureCommerceOperation.collections,
         decode: (payload) => decodeConnection(
           commerceField(payload, 'collections'),
           path: '/collections',
           decodeItem: (item, path) =>
               collectionSummaryFromWire(item, path: path),
         ),
       ),
       getFacets = VendureCommerceUseCase<VendurePage<Facet>>(
         gateway: gateway,
         operation: VendureCommerceOperation.facets,
         decode: (payload) => decodeConnection(
           commerceField(payload, 'facets'),
           path: '/facets',
           decodeItem: (item, path) => facetSummaryFromWire(item, path: path),
         ),
       ),
       getFacet = VendureCachedUseCase<Facet>(
         gateway: gateway,
         operation: VendureCommerceOperation.facet,
         repository: facetStore,
         keyOf: (intent) => _principalId(intent),
         decode: (payload) =>
             _decodeOneMapped<Facet>(payload, 'facet', facetDetailFromWire),
       ),
       searchCatalog = VendureCommerceUseCase<SearchResponse>(
         gateway: gateway,
         operation: VendureCommerceOperation.search,
         // The document selects exactly the generated SearchCatalogData DTO;
         // decoding the full-schema SearchResponse straight from it fails at
         // the boundary on every relation the document does not select.
         decode: (payload) => mapSearchCatalogData(
           commerceEntity(SearchCatalogData.fromWire(payload), path: '/search'),
         ),
       );

  /// The store-backed product cache.
  final VendureStoreRepository<Product> productStore;

  /// The store-backed collection cache.
  final VendureStoreRepository<Collection> collectionStore;

  /// The store-backed facet cache.
  final VendureStoreRepository<Facet> facetStore;

  /// Products with offset pagination.
  final VendureCommerceUseCase<VendurePage<Product>> getProducts;

  /// One product by id, read through the store.
  final VendureCachedUseCase<Product> getProductById;

  /// One product by slug.
  final VendureCommerceUseCase<Product> getProductBySlug;

  /// Collections with offset pagination.
  final VendureCommerceUseCase<VendurePage<Collection>> getCollections;

  /// Facets with offset pagination.
  final VendureCommerceUseCase<VendurePage<Facet>> getFacets;

  /// One facet by id, read through the store (cache-first).
  ///
  /// [VendureCachedUseCase] serves a cached facet without a request; to
  /// bypass the cache and re-fetch, run it with an intent carrying
  /// `refresh: true`, e.g.
  /// `await getFacet.call(vendureIntent(VendureCommerceOperation.facet, variables: {'id': id}, refresh: true), ctx)`.
  final VendureCachedUseCase<Facet> getFacet;

  /// Full-text catalog search.
  final VendureCommerceUseCase<SearchResponse> searchCatalog;

  /// Fetches one page of products.
  Future<Result<VendurePage<Product>, AppFailure>> products({
    int take = 20,
    int skip = 0,
    Map<String, Object?>? filter,
    Map<String, Object?>? sort,
    ZfaContext? context,
  }) => getProducts(
    vendureIntent(
      VendureCommerceOperation.products,
      variables: <String, Object?>{
        'options': pruneNulls(<String, Object?>{
          'take': take,
          'skip': skip,
          'filter': filter,
          'sort': sort,
        }),
      },
    ),
    context ?? ZfaContext.root(),
  );

  /// Fetches one product by id (cache-first; `refresh` bypasses the cache).
  Future<Result<Product, AppFailure>> productById(
    String id, {
    bool refresh = false,
    ZfaContext? context,
  }) => getProductById(
    vendureIntent(
      VendureCommerceOperation.productById,
      variables: <String, Object?>{'id': id},
      refresh: refresh,
    ),
    context ?? ZfaContext.root(),
  );

  /// Fetches one product by slug.
  Future<Result<Product, AppFailure>> productBySlug(
    String slug, {
    ZfaContext? context,
  }) => getProductBySlug(
    vendureIntent(
      VendureCommerceOperation.productBySlug,
      variables: <String, Object?>{'slug': slug},
    ),
    context ?? ZfaContext.root(),
  );

  /// Searches the catalog.
  Future<Result<SearchResponse, AppFailure>> search(
    Map<String, Object?> input, {
    ZfaContext? context,
  }) => searchCatalog(
    vendureIntent(
      VendureCommerceOperation.search,
      variables: <String, Object?>{'input': input},
    ),
    context ?? ZfaContext.root(),
  );
}

/// Decodes the single object under [field] through a detail mapper that
/// returns the entity directly and raises `vendure.boundary` itself on a
/// malformed wire, keeping the `vendure.not_found` on a null root.
T _decodeOneMapped<T>(
  VendureCommercePayload payload,
  String field,
  T Function(Map<String, Object?> raw, {required String path}) decode,
) {
  final raw = payload[field];
  if (raw == null) {
    throw AppFailure.notFound(
      message: 'No $field in the response',
      code: 'vendure.not_found',
    );
  }
  return decode(commerceObject(raw, path: '/$field'), path: '/$field');
}
