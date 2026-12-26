import 'package:test/test.dart';
import 'package:vendure/src/domain/entities/types/search_result.dart';
import 'package:vendure/src/domain/entities/types/search_result_price.dart';

// Temporary acceptance probe for the PR #54 union-typing finding.
// Verifies: (1) SearchResultMockData.single() seeds the union price
// (no "no seedable value" throw), and (2) price is the sealed root and
// assigns to SearchResultPrice without a cast.
void main() {
  test('SearchResultMockData.single seeds price as the sealed union root', () {
    final sr = SearchResultMockData.single();
    final SearchResultPrice price = sr.price; // no-cast assignability
    final SearchResultPrice priceWithTax = sr.priceWithTax;
    expect(price, isNotNull);
    expect(priceWithTax, isNotNull);
  });

  test(
    'SearchResult.fromWire decodes __typename price into the sealed root',
    () {
      // Build the wire form from the mock so the shape is guaranteed correct.
      final seeded = SearchResultMockData.single();
      final wire = seeded.toWire();
      final decoded = SearchResult.fromWire(wire).valueOrNull;
      expect(decoded, isNotNull);
      final SearchResultPrice price = decoded!.price; // no-cast assignability
      expect(price, isNotNull);
      expect(decoded.priceWithTax, isA<SearchResultPrice>());
    },
  );
}
