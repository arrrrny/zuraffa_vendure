// Pins the cart mutation documents and their mapping: a cart mutation must
// stay shallow enough for a Vendure complexity budget (the full Order
// fragment is rejected live with `Query is too complex`), select only what
// the facade decodes, and map that selection onto the Order entity.
import 'package:test/test.dart';
import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_core/runtime.dart';

ZfaContext contextOf(FakeVendureClient client) =>
    ZfaContext.root(clock: client.clock);

/// Every operation that answers a cart edit with the active order.
const Map<VendureCommerceOperation, String> cartOperations =
    <VendureCommerceOperation, String>{
      VendureCommerceOperation.addItem: 'AddItemToOrder',
      VendureCommerceOperation.adjustOrderLine: 'AdjustOrderLine',
      VendureCommerceOperation.removeOrderLine: 'RemoveOrderLine',
      VendureCommerceOperation.removeAllOrderLines: 'RemoveAllOrderLines',
      VendureCommerceOperation.applyCoupon: 'ApplyCouponCode',
      VendureCommerceOperation.removeCoupon: 'RemoveCouponCode',
      VendureCommerceOperation.setShippingMethod: 'SetOrderShippingMethod',
      VendureCommerceOperation.setShippingAddress: 'SetOrderShippingAddress',
      VendureCommerceOperation.setBillingAddress: 'SetOrderBillingAddress',
      VendureCommerceOperation.addPayment: 'AddPaymentToOrder',
      VendureCommerceOperation.transitionOrderState: 'TransitionOrderToState',
      VendureCommerceOperation.setCustomerForOrder: 'SetCustomerForOrder',
    };

/// Selections only the full `orderFragment` spreads: a cart selection must
/// never carry one of them.
const List<String> fullOrderOnlySelections = <String>[
  'fragment Order on Order',
  '...Order',
  'payments {',
  'refunds',
  'fulfillments',
  'history {',
  'shippingAddress',
  'billingAddress',
  'promotions',
  'facetValues',
  'options {',
  'translations',
  'assets {',
];

/// The live server rejects the full-Order documents; the cart documents keep
/// a wide margin under the old 5886-character `addItemToOrder` document.
const int maxCartDocumentCharacters = 2000;

const String _createdAt = '2026-01-01T00:00:00.000Z';
const String _updatedAt = '2026-01-02T00:00:00.000Z';

/// The wire a Vendure shop API answers the bounded cart selection with.
Map<String, Object?> cartOrderWire() => <String, Object?>{
  '__typename': 'Order',
  'id': 'order-1',
  'code': 'ORDER-1',
  'state': 'AddingItems',
  'active': true,
  'type': 'Regular',
  'createdAt': _createdAt,
  'updatedAt': _updatedAt,
  'currencyCode': 'USD',
  'couponCodes': <String>['SAVE10'],
  'totalQuantity': 3,
  'subTotal': 30.0,
  'subTotalWithTax': 33.0,
  'shipping': 5.0,
  'shippingWithTax': 5.5,
  'total': 35.0,
  'totalWithTax': 38.5,
  'discounts': <Map<String, Object?>>[
    <String, Object?>{
      '__typename': 'Discount',
      'adjustmentSource': 'promotion:1',
      'type': 'PROMOTION',
      'description': 'Ten off',
      'amount': 10.0,
      'amountWithTax': 11.0,
    },
  ],
  'taxSummary': <Map<String, Object?>>[
    <String, Object?>{
      'description': 'Standard',
      'taxRate': 10.0,
      'taxBase': 30.0,
      'taxTotal': 3.0,
    },
  ],
  'lines': <Map<String, Object?>>[
    <String, Object?>{
      '__typename': 'OrderLine',
      'id': 'line-1',
      'quantity': 2,
      'orderPlacedQuantity': 2,
      'unitPrice': 5.0,
      'unitPriceWithTax': 5.5,
      'discountedUnitPrice': 4.5,
      'discountedUnitPriceWithTax': 5.0,
      'proratedUnitPrice': 4.5,
      'proratedUnitPriceWithTax': 4.95,
      'linePrice': 10.0,
      'linePriceWithTax': 11.0,
      'discountedLinePrice': 9.0,
      'discountedLinePriceWithTax': 10.0,
      'proratedLinePrice': 9.0,
      'proratedLinePriceWithTax': 9.9,
      'lineTax': 1.0,
      'taxRate': 10.0,
      'productVariant': <String, Object?>{
        '__typename': 'ProductVariant',
        'id': 'variant-1',
        'name': 'Variant One',
        'sku': 'SKU-1',
        'price': 5.0,
        'priceWithTax': 5.5,
        'currencyCode': 'USD',
        'featuredAsset': <String, Object?>{
          '__typename': 'Asset',
          'id': 'asset-1',
          'preview': 'https://cdn.example/preview.jpg',
        },
      },
      'discounts': <Map<String, Object?>>[],
      'taxLines': <Map<String, Object?>>[
        <String, Object?>{'description': 'Standard', 'taxRate': 10.0},
      ],
    },
  ],
  'shippingLines': <Map<String, Object?>>[
    <String, Object?>{
      '__typename': 'ShippingLine',
      'id': 'shipping-1',
      'price': 5.0,
      'priceWithTax': 5.5,
      'discountedPrice': 5.0,
      'discountedPriceWithTax': 5.5,
      'discounts': <Map<String, Object?>>[],
      'shippingMethod': <String, Object?>{
        '__typename': 'ShippingMethod',
        'id': 'method-1',
        'code': 'standard',
        'name': 'Standard Shipping',
      },
    },
  ],
};

void main() {
  group('cart documents', () {
    test('every cart mutation selects the cart fragment', () {
      for (final MapEntry<VendureCommerceOperation, String> entry
          in cartOperations.entries) {
        expect(
          entry.key.document,
          contains('fragment CartOrder on Order'),
          reason: '${entry.key.name} must select the bounded cart order',
        );
      }
    });

    test('no cart mutation spreads the full Order graph', () {
      for (final MapEntry<VendureCommerceOperation, String> entry
          in cartOperations.entries) {
        for (final String selection in fullOrderOnlySelections) {
          expect(
            entry.key.document,
            isNot(contains(selection)),
            reason:
                '${entry.key.name} carries `$selection` from the full order '
                'fragment',
          );
        }
      }
    });

    test('every cart mutation stays under the complexity budget', () {
      for (final MapEntry<VendureCommerceOperation, String> entry
          in cartOperations.entries) {
        expect(
          entry.key.document.length,
          lessThan(maxCartDocumentCharacters),
          reason:
              '${entry.key.name} emits ${entry.key.document.length} '
              'characters',
        );
      }
    });

    test('every cart mutation parses to exactly its operation', () {
      for (final MapEntry<VendureCommerceOperation, String> entry
          in cartOperations.entries) {
        final parsed = GraphqlDocumentParser.parse(entry.key.document);
        expect(parsed.operations, hasLength(1));
        expect(parsed.operations.single.name, entry.value);
        expect(parsed.operations.single.kind.name, 'mutation');
      }
    });
  });

  group('cart mapping', () {
    test('addVariant emits the cart document and applies the order', () async {
      final client = FakeVendureClient();
      client.server.set('addItemToOrder', cartOrderWire());

      final outcome = await client.commerce.order.addVariant(
        'variant-1',
        2,
        context: contextOf(client),
      );

      expect(outcome, isA<VendureApplied<Order>>());
      final call = client.port.sent.single;
      expect(call.document, VendureCommerceOperation.addItem.document);
      expect(call.document.length, lessThan(maxCartDocumentCharacters));

      final order = (outcome as VendureApplied<Order>).value;
      expect(order.id, 'order-1');
      expect(order.code, 'ORDER-1');
      expect(order.state, 'AddingItems');
      expect(order.active, isTrue);
      expect(order.currencyCode, CurrencyCode.USD);
      expect(order.totalWithTax, 38.5);
      expect(order.couponCodes, <String>['SAVE10']);
      expect(order.discounts.single.description, 'Ten off');
      expect(order.taxSummary.single.taxTotal, 3.0);
      expect(order.lines.single.quantity, 2);
      expect(order.lines.single.orderPlacedQuantity, 2);
      expect(order.lines.single.linePriceWithTax, 11.0);
      expect(order.lines.single.proratedUnitPrice, 4.5);
      expect(order.lines.single.proratedUnitPriceWithTax, 4.95);
      expect(order.lines.single.proratedLinePrice, 9.0);
      expect(order.lines.single.proratedLinePriceWithTax, 9.9);
      expect(
        order.lines.single.proratedUnitPriceWithTax,
        greaterThanOrEqualTo(order.lines.single.proratedUnitPrice),
      );
      expect(order.lines.single.productVariant.name, 'Variant One');
      expect(
        order.lines.single.productVariant.featuredAsset?.preview,
        'https://cdn.example/preview.jpg',
      );
      expect(
        order.shippingLines.single.shippingMethod.name,
        'Standard Shipping',
      );
    });

    test('unselected relations map to their empty value', () async {
      final client = FakeVendureClient();
      client.server.set('addItemToOrder', cartOrderWire());

      final outcome = await client.commerce.order.addVariant(
        'variant-1',
        1,
        context: contextOf(client),
      );
      final order = (outcome as VendureApplied<Order>).value;

      expect(order.payments, isNull);
      expect(order.fulfillments, isNull);
      expect(order.promotions, isEmpty);
      expect(order.surcharges, isEmpty);
      expect(order.history.items, isEmpty);
      expect(order.history.totalItems, 0);
      expect(order.lines.single.order.id, 'order-1');
      expect(order.lines.single.productVariant.product.translations, isEmpty);
    });

    test('a missing selected field is a typed boundary failure', () async {
      final client = FakeVendureClient();
      client.server.set('addItemToOrder', cartOrderWire()..remove('total'));

      final outcome = await client.commerce.order.addVariant(
        'variant-1',
        1,
        context: contextOf(client),
      );

      expect(outcome, isA<VendureRejected<Order>>());
      expect(
        (outcome as VendureRejected<Order>).failure.code,
        'vendure.boundary',
      );
    });
  });
}
