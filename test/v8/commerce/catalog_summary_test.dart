// Pins the lean list selections and their domain mappings: a list document
// must stay shallow enough for a Vendure complexity budget (the full-entity
// fragments trip `Query is too complex`), and its mapping must decode exactly
// that selection into a domain entity whose unselected relations are empty.
import 'package:test/test.dart';
import 'package:vendure/src/v8/commerce/vendure_commerce_documents.dart';
import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart';
import 'package:zuraffa_core/runtime.dart';

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw TestFailure('$failure'),
};

const String _createdAt = '2026-01-01T00:00:00.000Z';
const String _updatedAt = '2026-01-02T00:00:00.000Z';

void main() {
  group('lean documents', () {
    test('the product list does not spread the deep entity fragments', () {
      expect(getProductsSummaryQuery, isNot(contains('fragment Asset')));
      expect(
        getProductsSummaryQuery,
        isNot(contains('fragment ProductVariant')),
      );
      expect(getProductsSummaryQuery, isNot(contains('taxRateApplied')));
      expect(getProductsSummaryQuery, contains('fragment ProductSummary'));
      expect(getProductsSummaryQuery, contains('variantList'));
    });

    test('the collection list selects no assets or variants', () {
      expect(getCollectionsSummaryQuery, isNot(contains('fragment Asset')));
      expect(getCollectionsSummaryQuery, isNot(contains('productVariants')));
      expect(
        getCollectionsSummaryQuery,
        contains('fragment CollectionSummary'),
      );
    });

    test('the facet list selects no values', () {
      expect(getFacetsSummaryQuery, isNot(contains('values {')));
      expect(getFacetsSummaryQuery, isNot(contains('valueList')));
      expect(getFacetsSummaryQuery, contains('fragment FacetSummary'));
    });
  });

  group('summary mappings', () {
    test('a ProductSummary selection decodes with empty relations', () async {
      final client = FakeVendureClient();
      client.server.set('products', <String, Object?>{
        'items': <Map<String, Object?>>[
          <String, Object?>{
            '__typename': 'Product',
            'id': 'product-1',
            'createdAt': _createdAt,
            'updatedAt': _updatedAt,
            'languageCode': 'en',
            'name': 'Product One',
            'slug': 'product-one',
            'description': 'The first product',
            'enabled': true,
            'variantList': <String, Object?>{'totalItems': 3},
          },
        ],
        'totalItems': 1,
      });

      final page = valueOf(await client.commerce.catalog.products());
      final product = page.items.single;

      expect(product.id, 'product-1');
      expect(product.name, 'Product One');
      expect(product.variants, isEmpty);
      expect(product.assets, isEmpty);
      expect(product.facetValues, isEmpty);
      expect(product.featuredAsset, isNull);
      expect(product.variantList.totalItems, 3);
      expect(product.variantList.items, isEmpty);
    });

    test(
      'a CollectionSummary selection decodes its selected relations',
      () async {
        final client = FakeVendureClient();
        client.server.set('collections', <String, Object?>{
          'items': <Map<String, Object?>>[
            <String, Object?>{
              '__typename': 'Collection',
              'id': 'collection-1',
              'createdAt': _createdAt,
              'updatedAt': _updatedAt,
              'languageCode': 'en',
              'name': 'Collection One',
              'slug': 'collection-one',
              'description': 'The first collection',
              'position': 2,
              'parentId': 'collection-0',
              'breadcrumbs': <Map<String, Object?>>[
                <String, Object?>{
                  'id': 'collection-0',
                  'name': 'Parent',
                  'slug': 'parent',
                },
              ],
              'translations': <Map<String, Object?>>[
                <String, Object?>{
                  'createdAt': _createdAt,
                  'updatedAt': _updatedAt,
                  'id': 'translation-1',
                  'languageCode': 'en',
                  'name': 'Collection One',
                  'slug': 'collection-one',
                  'description': 'The first collection',
                },
              ],
            },
          ],
          'totalItems': 1,
        });

        final page = valueOf(
          await client.commerce.catalog.getCollections(
            const VendureCommerceIntent(VendureCommerceOperation.collections),
            ZfaContext.root(),
          ),
        );
        final collection = page.items.single;

        expect(collection.id, 'collection-1');
        expect(collection.parentId, 'collection-0');
        expect(collection.breadcrumbs.single.name, 'Parent');
        expect(collection.translations.single.slug, 'collection-one');
        expect(collection.assets, isEmpty);
        expect(collection.productVariants.items, isEmpty);
      },
    );

    test('a FacetSummary selection decodes with empty values', () async {
      final client = FakeVendureClient();
      client.server.set('facets', <String, Object?>{
        'items': <Map<String, Object?>>[
          <String, Object?>{
            '__typename': 'Facet',
            'id': 'facet-1',
            'createdAt': _createdAt,
            'updatedAt': _updatedAt,
            'languageCode': 'en',
            'code': 'brand',
            'name': 'Brand',
            'translations': <Map<String, Object?>>[
              <String, Object?>{
                'id': 'translation-1',
                'languageCode': 'en',
                'name': 'Brand',
                'createdAt': _createdAt,
                'updatedAt': _updatedAt,
              },
            ],
          },
        ],
        'totalItems': 1,
      });

      final page = valueOf(
        await client.commerce.catalog.getFacets(
          const VendureCommerceIntent(VendureCommerceOperation.facets),
          ZfaContext.root(),
        ),
      );
      final facet = page.items.single;

      expect(facet.id, 'facet-1');
      expect(facet.translations.single.name, 'Brand');
      expect(facet.values, isEmpty);
      expect(facet.valueList, isNull);
    });

    test('a list summary never satisfies a cache-first detail read', () async {
      final client = FakeVendureClient();
      client.server.set('products', <String, Object?>{
        'items': <Map<String, Object?>>[
          <String, Object?>{
            '__typename': 'Product',
            'id': 'product-1',
            'createdAt': _createdAt,
            'updatedAt': _updatedAt,
            'languageCode': 'en',
            'name': 'Product One',
            'slug': 'product-one',
            'description': 'The first product',
            'enabled': true,
            'variantList': <String, Object?>{'totalItems': 3},
          },
        ],
        'totalItems': 1,
      });
      final full = VendureFixtures.product();
      client.server.set('product', full.toWire());

      valueOf(await client.commerce.catalog.products());
      final detail = valueOf(
        await client.commerce.catalog.productById(full.id),
      );

      expect(detail.id, full.id);
      expect(detail.variants, isNotEmpty);
      expect(client.port.count('product'), 1);
    });
  });
}
