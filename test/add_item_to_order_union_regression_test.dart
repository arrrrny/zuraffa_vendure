import 'package:test/test.dart';
import 'package:vendure/src/domain/entities/operations/add_item_to_order_operation.dart';
import 'package:vendure/src/domain/entities/types/update_order_items_result.dart';

// #1983 regression: a mutation root whose GraphQL type is a union must be
// typed as the emitted sealed union root (not `Object`), so the DTO's fromWire
// decodes it through the union's __typename codec and the mock seeds it.
// Mirrors the #1328 SearchResult regression (test/search_result_union_regression_test.dart).
void main() {
  test('AddItemToOrderDataMockData.single seeds addItemToOrder as the sealed union root', () {
    final data = AddItemToOrderDataMockData.single();
    final UpdateOrderItemsResult result =
        data.addItemToOrder; // no-cast assignability
    expect(result, isNotNull);
  });

  test(
    'AddItemToOrderData.fromWire decodes __typename into the sealed union root',
    () {
      final seeded = AddItemToOrderDataMockData.single();
      final wire = seeded.toWire();
      final decoded = AddItemToOrderData.fromWire(wire).valueOrNull;
      expect(decoded, isNotNull);
      final UpdateOrderItemsResult result =
          decoded!.addItemToOrder; // no-cast assignability
      expect(result, isNotNull);
    },
  );
}
