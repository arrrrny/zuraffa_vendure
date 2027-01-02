// Pins the catalog.search boundary: the SearchCatalog document selects exactly
// the fields of the generated `SearchCatalogData` DTO, so the commerce decoder
// must consume that DTO and map it onto the domain `SearchResponse` instead of
// feeding the partial payload to the full-schema `SearchResponse.fromWire`.
import 'package:test/test.dart';
import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart';
import 'package:zuraffa_core/runtime.dart';

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw TestFailure('$failure'),
};

Object? _deep(Object? value) => switch (value) {
  Map() => <String, Object?>{
    for (final entry in value.entries) '${entry.key}': _deep(entry.value),
  },
  List() => <Object?>[for (final item in value) _deep(item)],
  _ => value,
};

/// The SearchCatalog answer exactly as the document selects it: the DTO wire
/// form, with the inline price union branches the mock emitter cannot seed.
Map<String, Object?> _documentExactSearch() {
  final search = SearchCatalogDataMockData.single(seed: 0).search;
  final data = SearchCatalogData.fromTrusted(
    search: SearchCatalogDataSearch.fromTrusted(
      items: <SearchCatalogDataSearchItems>[
        SearchCatalogDataSearchItems.fromTrusted(
          sku: 'sku-1',
          slug: 'slug-1',
          productId: 'product-1',
          productName: 'Product One',
          productAsset: null,
          productVariantId: 'variant-1',
          productVariantName: 'Variant One',
          productVariantAsset: null,
          price: SearchResultPrice.fromWire(
            <String, Object?>{
              'kind': 'search_result_price_single_price',
              'singlePrice': <String, Object?>{'value': 12.5},
            },
          ).valueOrNull!,
          priceWithTax: SearchResultPrice.fromWire(
            <String, Object?>{
              'kind': 'search_result_price_price_range',
              'priceRange': <String, Object?>{'min': 10.0, 'max': 20.0},
            },
          ).valueOrNull!,
          currencyCode: CurrencyCode.USD,
          description: 'The first result',
          facetIds: const <String>['facet-1'],
          facetValueIds: const <String>['facet-value-1'],
          collectionIds: const <String>['collection-1'],
          score: 1.5,
          inStock: true,
        ),
      ],
      totalItems: search.totalItems,
      facetValues: <SearchCatalogDataSearchFacetValues>[
        SearchCatalogDataSearchFacetValues.fromTrusted(
          facetValue:
              SearchCatalogDataSearchFacetValuesFacetValueMockData.single(
                seed: 0,
              ),
          count: 2,
        ),
      ],
      collections: <SearchCatalogDataSearchCollections>[
        SearchCatalogDataSearchCollections.fromTrusted(
          collection:
              SearchCatalogDataSearchCollectionsCollectionMockData.single(
                seed: 0,
              ),
          count: 3,
        ),
      ],
    ),
  );
  return _deep(data.toWire()['search'])! as Map<String, Object?>;
}

void main() {
  test(
    'the document-exact SearchCatalog selection decodes into SearchResponse',
    () async {
      final client = FakeVendureClient();
      final search = _documentExactSearch();
      client.server.set('search', search);

      final response = valueOf(
        await client.commerce.catalog.search(<String, Object?>{'term': 'x'}),
      );

      expect(response.items, hasLength(1));
      expect(response.totalItems, isA<int>());
      expect(response.collections, hasLength(1));
      expect(response.collections.single.count, 3);
      expect(response.facetValues, hasLength(1));
      expect(response.facetValues.single.count, 2);

      final item = response.items.single;
      expect(item.sku, 'sku-1');
      expect(item.productName, 'Product One');
      expect(item.price, isA<SearchResultPriceSinglePrice>());
      expect(
        (item.price as SearchResultPriceSinglePrice).singlePrice.value,
        12.5,
      );
      expect(item.priceWithTax, isA<SearchResultPricePriceRange>());
      expect(
        (item.priceWithTax as SearchResultPricePriceRange).priceRange.max,
        20.0,
      );
    },
  );
}
