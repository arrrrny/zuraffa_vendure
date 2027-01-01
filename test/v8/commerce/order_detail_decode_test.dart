// Regression tests for decoding the `orderFragment` document into the `Order`
// entity through the dedicated `_Wire` mapper in
// `lib/src/v8/commerce/vendure_order_detail_mapping.dart`.
//
// The bug: `Order.fromWire` decodes the FULL schema, but the document only
// selects a subset of the deep relations, so the non-nullable relations the
// document does not select (or that recurse through `OrderLine.order`) raised a
// boundary failure and `activeOrder`/`orderByCode` answered `Err` on a real
// server response. The mapper maps the selection field-for-field and fills the
// unselected non-nullable relations with the repo's "not selected" shells.
import 'package:test/test.dart';
import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart';
import 'package:zuraffa_core/runtime.dart';

ZfaContext contextOf(FakeVendureClient client) =>
    ZfaContext.root(clock: client.clock);

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw TestFailure('$failure'),
};

AppFailure failureOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => throw TestFailure(
    'expected a failure, got $value',
  ),
  Err<T, AppFailure>(:final failure) => failure,
};

/// Decodes a non-null order, failing loudly when the answer is `Ok(null)`.
Order orderOf(Result<Order?, AppFailure> result) =>
    valueOf(result) ??
    (throw TestFailure('expected a non-null order, got null'));

void main() {
  group('order detail decode from the orderFragment document', () {
    test('activeOrder decodes the deep document through orderDetailFromWire', () async {
      final client = FakeVendureClient();
      final wire =
          GetActiveOrderDataMockData.single(seed: 0).toWire()['activeOrder']
              as Map<String, Object?>;
      client.server.set('activeOrder', wire);

      final order = orderOf(
        await client.commerce.order.activeOrder(refresh: true),
      );

      // The id and the scalar selections survive the deep document decode.
      expect(order.id, wire['id']);
      expect(order.code, wire['code']);
      expect(order.state, wire['state']);
      expect(order.totalQuantity, wire['totalQuantity']);
      expect(order.currencyCode.wire, wire['currencyCode']);

      // The nested relations the fragment selects are mapped, not shells.
      final wireLines = wire['lines'] as List;
      final wireLine = wireLines[0] as Map<String, Object?>;
      final wireVariant = wireLine['productVariant'] as Map<String, Object?>;
      expect(order.lines, isNotEmpty);
      expect(order.lines.first.productVariant.id, wireVariant['id']);
      // The line back-reference identifies the order (the "not selected" shell
      // carries the same principal id instead of recursing through `lines`).
      expect(order.lines.first.order.id, order.id);
    });

    test(
      'orderByCode decodes the deep document through orderDetailFromWire',
      () async {
        final client = FakeVendureClient();
        final wire =
            GetOrderByCodeDataMockData.single(seed: 0).toWire()['orderByCode']
                as Map<String, Object?>;
        client.server.set('orderByCode', wire);

        final order = orderOf(
          await client.commerce.order.getOrderByCode(
            vendureIntent(
              VendureCommerceOperation.orderByCode,
              variables: {'code': 'x'},
            ),
            contextOf(client),
          ),
        );

        expect(order.id, wire['id']);
        expect(order.code, wire['code']);
        expect(order.lines, isNotEmpty);
        expect(order.lines.first.order.id, order.id);
      },
    );

    test('an absent activeOrder is Ok(null) through emptyAsNull', () async {
      final client = FakeVendureClient();
      client.server.set('activeOrder', null);

      final result = await client.commerce.order.activeOrder(refresh: true);

      final value = switch (result) {
        Ok<Order?, AppFailure>(:final value) => value,
        Err<Order?, AppFailure>(:final failure) => throw TestFailure(
          '$failure',
        ),
      };
      expect(value, isNull);
    });

    test(
      'a wrong-typed field raises a boundary failure naming the pointer',
      () async {
        final client = FakeVendureClient();
        client.server.set('activeOrder', {'id': 1});

        final failure = failureOf(
          await client.commerce.order.activeOrder(refresh: true),
        );

        expect(failure.code, 'vendure.boundary');
        expect(failure.message, contains('/activeOrder/id'));
      },
    );
  });
}
