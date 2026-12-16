import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/collection/collection.dart';
import '../../domain/entities/facet/facet.dart';
import '../../domain/entities/product/product.dart';
import '../../domain/entities/search_response/search_response.dart';
import 'vendure_commerce_decode.dart';
import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';
import 'vendure_commerce_usecase.dart';
import 'vendure_store_repository.dart';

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
/// List answers write every decoded entity into the store (so a screen can
/// watch them without re-fetching), and detail answers are true read-through:
/// a cached entity is served without a request, and [VendureCachedUseCase]
/// replaces it on refresh.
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
         decode: (payload) {
           final page = decodeConnection(
             commerceField(payload, 'products'),
             path: '/products',
             decodeItem: (item, path) =>
                 commerceEntity(Product.fromWire(item), path: path),
           );
           productStore.putAll(page.items);
           return page;
         },
       ),
       getProductById = VendureCachedUseCase<Product>(
         gateway: gateway,
         operation: VendureCommerceOperation.productById,
         repository: productStore,
         keyOf: (intent) => _principalId(intent),
         decode: (payload) =>
             _decodeOne<Product>(payload, 'product', Product.fromWire),
       ),
       getProductBySlug = VendureCommerceUseCase<Product>(
         gateway: gateway,
         operation: VendureCommerceOperation.productBySlug,
         decode: (payload) {
           final product = _decodeOne<Product>(
             payload,
             'product',
             Product.fromWire,
           );
           productStore.put(product);
           return product;
         },
       ),
       getCollections = VendureCommerceUseCase<VendurePage<Collection>>(
         gateway: gateway,
         operation: VendureCommerceOperation.collections,
         decode: (payload) {
           final page = decodeConnection(
             commerceField(payload, 'collections'),
             path: '/collections',
             decodeItem: (item, path) =>
                 commerceEntity(Collection.fromWire(item), path: path),
           );
           collectionStore.putAll(page.items);
           return page;
         },
       ),
       getFacets = VendureCommerceUseCase<VendurePage<Facet>>(
         gateway: gateway,
         operation: VendureCommerceOperation.facets,
         decode: (payload) {
           final page = decodeConnection(
             commerceField(payload, 'facets'),
             path: '/facets',
             decodeItem: (item, path) =>
                 commerceEntity(Facet.fromWire(item), path: path),
           );
           facetStore.putAll(page.items);
           return page;
         },
       ),
       getFacet = VendureCachedUseCase<Facet>(
         gateway: gateway,
         operation: VendureCommerceOperation.facet,
         repository: facetStore,
         keyOf: (intent) => _principalId(intent),
         decode: (payload) =>
             _decodeOne<Facet>(payload, 'facet', Facet.fromWire),
       ),
       searchCatalog = VendureCommerceUseCase<SearchResponse>(
         gateway: gateway,
         operation: VendureCommerceOperation.search,
         decode: (payload) => commerceEntity(
           SearchResponse.fromWire(commerceField(payload, 'search')),
           path: '/search',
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

  /// One facet by id, read through the store.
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
    VendureCommerceIntent(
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

  /// Fetches one product by id (cache-first).
  Future<Result<Product, AppFailure>> productById(
    String id, {
    bool refresh = false,
    ZfaContext? context,
  }) => getProductById(
    VendureCommerceIntent(
      VendureCommerceOperation.productById,
      variables: <String, Object?>{'id': id},
    ),
    context ?? ZfaContext.root(),
  );

  /// Fetches one product by slug.
  Future<Result<Product, AppFailure>> productBySlug(
    String slug, {
    ZfaContext? context,
  }) => getProductBySlug(
    VendureCommerceIntent(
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
    VendureCommerceIntent(
      VendureCommerceOperation.search,
      variables: <String, Object?>{'input': input},
    ),
    context ?? ZfaContext.root(),
  );
}

/// Decodes the single object under [field], raising `notFound` when absent.
T _decodeOne<T>(
  VendureCommercePayload payload,
  String field,
  ZorphyBoundaryResult<T> Function(Map<String, Object?> wire) decode,
) {
  final raw = payload[field];
  if (raw == null) {
    throw AppFailure.notFound(
      message: 'No $field in the response',
      code: 'vendure.not_found',
    );
  }
  return commerceEntity(
    decode(commerceObject(raw, path: '/$field')),
    path: '/$field',
  );
}
