// Pins the document-exact detail decodes: productById / productBySlug /
// getFacet map the deep catalog fragments onto full domain entities through
// vendure_product_mapping.dart, filling every unselected non-nullable relation
// with its documented shell instead of failing the boundary on the first
// unselected field. These wires come from the generated operation mocks, so
// they carry exactly what the server documents select — the shape that made
// Product.fromWire / Facet.fromWire throw BoundaryErr.
import 'package:test/test.dart';
import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart';
import 'package:zuraffa_core/runtime.dart';

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw TestFailure('$failure'),
};

void main() {
  group('catalog detail decodes', () {
    test('productById decodes the document-exact product wire', () async {
      final client = FakeVendureClient();
      final wire =
          GetProductByIdDataMockData.single(seed: 0).toWire()['product']
              as Map<String, Object?>;
      client.server.set('product', wire);
      final id = wire['id'] as String;

      final product = valueOf(
        await client.commerce.catalog.productById(id, refresh: true),
      );

      expect(product.id, id);
      // unselected non-nullable relations are shells, not boundary failures
      expect(product.collections, isEmpty);
      expect(product.variants, isNotEmpty);
      expect(product.variantList.items, isNotEmpty);
      // a variant's selected product { id } becomes a shell carrying that id
      final variant = wire['variants'] as List<Map<String, Object?>>;
      final variantProduct = variant.single['product'] as Map<String, Object?>;
      expect(product.variants.single.product.id, variantProduct['id']);
      // the unselected taxRateApplied is a shell with zero value
      expect(product.variants.single.taxRateApplied.value, 0);
      expect(product.variants.single.taxRateApplied.enabled, isFalse);
    });

    test('productBySlug decodes the document-exact product wire', () async {
      final client = FakeVendureClient();
      final wire =
          GetProductBySlugDataMockData.single(seed: 0).toWire()['product']
              as Map<String, Object?>;
      client.server.set('product', wire);
      final slug = wire['slug'] as String;

      final product = valueOf(
        await client.commerce.catalog.productBySlug(slug),
      );

      expect(product.id, wire['id']);
      expect(product.slug, slug);
      expect(product.collections, isEmpty);
    });

    test('getFacet decodes the document-exact facet wire', () async {
      final client = FakeVendureClient();
      final wire =
          GetFacetDataMockData.single(seed: 0).toWire()['facet']
              as Map<String, Object?>;
      client.server.set('facet', wire);
      final id = wire['id'] as String;

      final facet = valueOf(
        await client.commerce.catalog.getFacet(
          vendureIntent(
            VendureCommerceOperation.facet,
            variables: {'id': id},
            refresh: true,
          ),
          ZfaContext.root(),
        ),
      );

      expect(facet.id, id);
      expect(facet.code, wire['code']);
      expect(facet.values, isNotEmpty);
      // the partial facet object inside a FacetValue carries its id and no
      // values/translations/valueList
      final facetValue = facet.values.single;
      final facetValueWire = wire['values'] as List<Map<String, Object?>>;
      final facetWire = facetValueWire.single['facet'] as Map<String, Object?>;
      expect(facetValue.facet.id, facetWire['id']);
      expect(facetValue.facet.code, facetWire['code']);
      expect(facetValue.facet.values, isEmpty);
      expect(facetValue.facet.translations, isEmpty);
      expect(facetValue.facet.valueList, isNull);
    });

    test('a non-object wire under product raises vendure.boundary', () async {
      final client = FakeVendureClient();
      client.server.set('product', {'id': 1});

      final result = await client.commerce.catalog.productById('anything');

      expect(result, isA<Err<Product, AppFailure>>());
      expect(
        (result as Err<Product, AppFailure>).failure.code,
        'vendure.boundary',
      );
    });
  });
}
