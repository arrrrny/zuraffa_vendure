import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/operations/search_catalog_operation.dart';
import '../../domain/entities/types/asset.dart';
import '../../domain/entities/types/asset_type.dart';
import '../../domain/entities/types/collection.dart';
import '../../domain/entities/types/collection_breadcrumb.dart';
import '../../domain/entities/types/collection_result.dart';
import '../../domain/entities/types/collection_translation.dart';
import '../../domain/entities/types/config_arg.dart';
import '../../domain/entities/types/configurable_operation.dart';
import '../../domain/entities/types/coordinate.dart';
import '../../domain/entities/types/facet.dart';
import '../../domain/entities/types/facet_translation.dart';
import '../../domain/entities/types/facet_value.dart';
import '../../domain/entities/types/facet_value_result.dart';
import '../../domain/entities/types/facet_value_translation.dart';
import '../../domain/entities/types/price_range.dart';
import '../../domain/entities/types/product_variant_list.dart';
import '../../domain/entities/types/search_response.dart';
import '../../domain/entities/types/search_result.dart';
import '../../domain/entities/types/search_result_asset.dart';
import '../../domain/entities/types/search_result_price.dart';
import '../../domain/entities/types/single_price.dart';
import '../../domain/entities/types/tag.dart';

/// Maps the generated `SearchCatalog` DTO onto the domain [SearchResponse].
///
/// The DTO is generated from the SearchCatalog document, so it is the exact
/// selection the server answers; the domain entity is full-schema and would
/// reject that selection at the boundary (it expects e.g.
/// `Collection.productVariants`, `Facet.translations` and `Facet.values`).
/// Relations the document does not select are mapped to their empty value,
/// which says "not asked", never "does not exist".
SearchResponse mapSearchCatalogData(SearchCatalogData data) {
  final search = data.search;
  return SearchResponse.fromTrusted(
    collections: <CollectionResult>[
      for (final entry in search.collections)
        CollectionResult.fromTrusted(
          collection: collectionFromSearch(entry.collection),
          count: entry.count,
        ),
    ],
    facetValues: <FacetValueResult>[
      for (final entry in search.facetValues)
        FacetValueResult.fromTrusted(
          facetValue: facetValueFromSearch(entry.facetValue),
          count: entry.count,
        ),
    ],
    items: <SearchResult>[
      for (final item in search.items) searchResultFromSearch(item),
    ],
    totalItems: search.totalItems,
  );
}

/// Maps one SearchCatalog collection entry onto the domain [Collection].
Collection collectionFromSearch(
  SearchCatalogDataSearchCollectionsCollection collection,
) => Collection.fromTrusted(
  assets: <Asset>[
    for (final asset in collection.assets)
      _asset(
        createdAt: asset.createdAt,
        updatedAt: asset.updatedAt,
        id: asset.id,
        name: asset.name,
        type: asset.type,
        fileSize: asset.fileSize,
        mimeType: asset.mimeType,
        width: asset.width,
        height: asset.height,
        source: asset.source,
        preview: asset.preview,
        focalPoint: asset.focalPoint == null
            ? null
            : Coordinate.fromTrusted(
                x: asset.focalPoint!.x,
                y: asset.focalPoint!.y,
              ),
        tags: <Tag>[
          for (final tag in asset.tags)
            Tag.fromTrusted(
              createdAt: tag.createdAt,
              id: tag.id,
              updatedAt: tag.updatedAt,
              value: tag.value,
            ),
        ],
      ),
  ],
  breadcrumbs: <CollectionBreadcrumb>[
    for (final breadcrumb in collection.breadcrumbs)
      CollectionBreadcrumb.fromTrusted(
        id: breadcrumb.id,
        name: breadcrumb.name,
        slug: breadcrumb.slug,
      ),
  ],
  createdAt: collection.createdAt,
  description: collection.description,
  featuredAsset: collection.featuredAsset == null
      ? null
      : _asset(
          createdAt: collection.featuredAsset!.createdAt,
          updatedAt: collection.featuredAsset!.updatedAt,
          id: collection.featuredAsset!.id,
          name: collection.featuredAsset!.name,
          type: collection.featuredAsset!.type,
          fileSize: collection.featuredAsset!.fileSize,
          mimeType: collection.featuredAsset!.mimeType,
          width: collection.featuredAsset!.width,
          height: collection.featuredAsset!.height,
          source: collection.featuredAsset!.source,
          preview: collection.featuredAsset!.preview,
          focalPoint: collection.featuredAsset!.focalPoint == null
              ? null
              : Coordinate.fromTrusted(
                  x: collection.featuredAsset!.focalPoint!.x,
                  y: collection.featuredAsset!.focalPoint!.y,
                ),
          tags: <Tag>[
            for (final tag in collection.featuredAsset!.tags)
              Tag.fromTrusted(
                createdAt: tag.createdAt,
                id: tag.id,
                updatedAt: tag.updatedAt,
                value: tag.value,
              ),
          ],
        ),
  filters: <ConfigurableOperation>[
    for (final filter in collection.filters)
      ConfigurableOperation.fromTrusted(
        args: <ConfigArg>[
          for (final arg in filter.args)
            ConfigArg.fromTrusted(name: arg.name, value: arg.value),
        ],
        code: filter.code,
      ),
  ],
  id: collection.id,
  languageCode: collection.languageCode,
  name: collection.name,
  parentId: collection.parentId,
  position: collection.position,
  // The search selection carries no variants; an empty list is the honest
  // answer for "not selected", and a detail query fills it.
  productVariants: ProductVariantList.fromTrusted(
    items: const [],
    totalItems: 0,
  ),
  slug: collection.slug,
  translations: <CollectionTranslation>[
    for (final translation in collection.translations)
      CollectionTranslation.fromTrusted(
        createdAt: translation.createdAt,
        description: translation.description,
        id: translation.id,
        languageCode: translation.languageCode,
        name: translation.name,
        slug: translation.slug,
        updatedAt: translation.updatedAt,
      ),
  ],
  updatedAt: collection.updatedAt,
);

/// Maps one SearchCatalog facet-value entry onto the domain [FacetValue].
FacetValue facetValueFromSearch(
  SearchCatalogDataSearchFacetValuesFacetValue facetValue,
) => FacetValue.fromTrusted(
  facetId: facetValue.facetId,
  code: facetValue.code,
  createdAt: facetValue.createdAt,
  facet: Facet.fromTrusted(
    code: facetValue.facet.code,
    createdAt: facetValue.facet.createdAt,
    id: facetValue.facet.id,
    languageCode: facetValue.facet.languageCode,
    name: facetValue.facet.name,
    translations: const <FacetTranslation>[],
    updatedAt: facetValue.facet.updatedAt,
    values: const <FacetValue>[],
  ),
  id: facetValue.id,
  languageCode: facetValue.languageCode,
  name: facetValue.name,
  translations: <FacetValueTranslation>[
    for (final translation in facetValue.translations)
      FacetValueTranslation.fromTrusted(
        createdAt: translation.createdAt,
        id: translation.id,
        languageCode: translation.languageCode,
        name: translation.name,
        updatedAt: translation.updatedAt,
      ),
  ],
  updatedAt: facetValue.updatedAt,
);

/// Maps one SearchCatalog item onto the domain [SearchResult].
SearchResult searchResultFromSearch(SearchCatalogDataSearchItems item) =>
    SearchResult.fromTrusted(
      inStock: item.inStock,
      collectionIds: item.collectionIds,
      currencyCode: item.currencyCode,
      description: item.description,
      facetIds: item.facetIds,
      facetValueIds: item.facetValueIds,
      price: _price(item.price),
      priceWithTax: _price(item.priceWithTax),
      productAsset: item.productAsset == null
          ? null
          : SearchResultAsset.fromTrusted(
              focalPoint: item.productAsset!.focalPoint == null
                  ? null
                  : Coordinate.fromTrusted(
                      x: item.productAsset!.focalPoint!.x,
                      y: item.productAsset!.focalPoint!.y,
                    ),
              id: item.productAsset!.id,
              preview: item.productAsset!.preview,
            ),
      productId: item.productId,
      productName: item.productName,
      productVariantAsset: item.productVariantAsset == null
          ? null
          : SearchResultAsset.fromTrusted(
              focalPoint: item.productVariantAsset!.focalPoint == null
                  ? null
                  : Coordinate.fromTrusted(
                      x: item.productVariantAsset!.focalPoint!.x,
                      y: item.productVariantAsset!.focalPoint!.y,
                    ),
              id: item.productVariantAsset!.id,
              preview: item.productVariantAsset!.preview,
            ),
      productVariantId: item.productVariantId,
      productVariantName: item.productVariantName,
      score: item.score,
      sku: item.sku,
      slug: item.slug,
    );

/// The union the SearchResult fragment selects inline (`__typename` plus the
/// branch's fields), mapped onto the domain union.
SearchResultPrice _price(Object raw) {
  // The generated DTO (8.0.0-dev.79) hands over an already-typed
  // SearchResultPrice; the raw full-schema wire arrives as a Map. Accept both.
  if (raw is SearchResultPrice) return raw;
  final map = raw is Map ? raw : const <String, Object?>{};
  // zuraffa_codegen 8.0.0-dev.79 emits the union wire with a `kind`
  // discriminator and nested `singlePrice`/`priceRange` payloads; the older
  // full-schema wire inlines `__typename` with the branch fields. Accept both.
  final tag = map['kind'] is String ? map['kind'] : map['__typename'];
  final inner = (map['singlePrice'] is Map)
      ? (map['singlePrice'] as Map).cast<String, Object?>()
      : (map['priceRange'] is Map
            ? (map['priceRange'] as Map).cast<String, Object?>()
            : null);
  switch (tag) {
    case 'search_result_price_price_range':
    case 'PriceRange':
      final priceRange = inner ?? map;
      return SearchResultPricePriceRange.fromTrusted(
        priceRange: PriceRange.fromTrusted(
          min: _asDouble(priceRange['min'], field: 'price.min'),
          max: _asDouble(priceRange['max'], field: 'price.max'),
        ),
      );
    case 'search_result_price_single_price':
    case 'SinglePrice':
      final singlePrice = inner ?? map;
      return SearchResultPriceSinglePrice.fromTrusted(
        singlePrice: SinglePrice.fromTrusted(
          value: _asDouble(singlePrice['value'], field: 'price.value'),
        ),
      );
  }
  throw AppFailure.unexpected(
    message: 'Unsupported SearchResult price selection: $raw',
    code: 'vendure.boundary',
  );
}

double _asDouble(Object? value, {required String field}) {
  if (value is num) return value.toDouble();
  throw AppFailure.unexpected(
    message: 'Expected a number at $field, got ${value.runtimeType}',
    code: 'vendure.boundary',
  );
}

Asset _asset({
  required DateTime createdAt,
  required DateTime updatedAt,
  required String id,
  required String name,
  required AssetType type,
  required int fileSize,
  required String mimeType,
  required int width,
  required int height,
  required String source,
  required String preview,
  required Coordinate? focalPoint,
  required List<Tag> tags,
}) => Asset.fromTrusted(
  createdAt: createdAt,
  fileSize: fileSize,
  focalPoint: focalPoint,
  height: height,
  id: id,
  mimeType: mimeType,
  name: name,
  preview: preview,
  source: source,
  tags: tags,
  type: type,
  updatedAt: updatedAt,
  width: width,
);
