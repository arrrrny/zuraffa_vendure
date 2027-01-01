import 'package:test/test.dart';
import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart' hide GraphqlOperation;
import 'package:zuraffa_core/runtime.dart';

ZfaContext contextOf(FakeVendureClient client) =>
    ZfaContext.root(clock: client.clock);

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw TestFailure('$failure'),
};

void main() {
  group('eligible quotes decode as quote types', () {
    test('eligibleShippingMethods decodes as ShippingMethodQuote', () async {
      final client = FakeVendureClient();
      final ctx = contextOf(client);
      client.server.set('eligibleShippingMethods', <Object?>[
        <String, Object?>{
          'id': 'sm1',
          'code': 'std',
          'name': 'Standard',
          'description': 'd',
          'price': 1.5,
          'priceWithTax': 1.8,
          'metadata': null,
        },
      ]);

      final quotes = valueOf(
        await client.commerce.order.getShippingMethods(
          vendureIntent(VendureCommerceOperation.eligibleShippingMethods),
          ctx,
        ),
      );

      expect(quotes, hasLength(1));
      expect(quotes.single, isA<ShippingMethodQuote>());
      expect(quotes.single.id, 'sm1');
      expect(quotes.single.price, 1.5);
    });

    test('eligiblePaymentMethods decodes as PaymentMethodQuote', () async {
      final client = FakeVendureClient();
      final ctx = contextOf(client);
      client.server.set('eligiblePaymentMethods', <Object?>[
        <String, Object?>{
          'id': 'pm1',
          'code': 'std',
          'name': 'Standard',
          'description': 'd',
          'isEligible': true,
          'eligibilityMessage': null,
          'customFields': null,
        },
      ]);

      final quotes = valueOf(
        await client.commerce.order.getPaymentMethods(
          vendureIntent(VendureCommerceOperation.eligiblePaymentMethods),
          ctx,
        ),
      );

      expect(quotes, hasLength(1));
      expect(quotes.single, isA<PaymentMethodQuote>());
      expect(quotes.single.id, 'pm1');
      expect(quotes.single.isEligible, isTrue);
    });
  });
}
