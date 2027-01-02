// Regression tests for decoding the customer, address, country and
// order-history document shapes through the dedicated `_Wire` mappers in
// `lib/src/v8/commerce/vendure_customer_mapping.dart`.
//
// The bug: the decoders called the full-schema `fromWire` factories
// (Customer.fromWire / Address.fromWire / Country.fromWire) on documents that
// select a subset of the schema, so the unselected non-nullable relations the
// documents do not select (Customer.orders, Country.parent as a full Region)
// raised a boundary failure and the customer use cases answered Err on a real
// server response. The mappers map the selection field-for-field and fill every
// unselected non-nullable relation with the repo's "not selected" convention.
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

VendureCommerceIntent intentOf(
  VendureCommerceOperation operation, [
  Map<String, Object?> variables = const {},
]) => vendureIntent(operation, variables: variables);

void main() {
  group('customer decode from the document shapes', () {
    test('activeCustomer decodes the customerFragment through customerFromWire', () async {
      final client = FakeVendureClient();
      final wire =
          GetActiveCustomerDataMockData.single(seed: 0)
                  .toWire()['activeCustomer']
              as Map<String, Object?>;
      client.server.set('activeCustomer', wire);

      final customer = valueOf(
        await client.commerce.customer.activeCustomer(refresh: true),
      );

      expect(customer, isNotNull);
      expect(customer!.id, wire['id']);
      // The fragment does not select orders: the mapper fills the empty shell.
      expect(customer.orders.totalItems, 0);
      expect(customer.orders.items, isEmpty);
    });

    test('updateProfile decodes the updateCustomer mutation through '
        'customerFromWire', () async {
      final client = FakeVendureClient();
      final wire =
          UpdateCustomerDataMockData.single(seed: 0).toWire()['updateCustomer']
              as Map<String, Object?>;
      client.server.set('updateCustomer', wire);

      final customer = valueOf(
        await client.commerce.customer.updateProfile(<String, Object?>{
          'firstName': 'A',
        }, context: contextOf(client)),
      );

      expect(customer.id, wire['id']);
      expect(customer.firstName, wire['firstName']);
    });

    test(
      'availableCountries decodes each country through countryFromWire',
      () async {
        final client = FakeVendureClient();
        final wire =
            GetAvailableCountriesDataMockData.single(seed: 0)
                    .toWire()['availableCountries']
                as List;
        client.server.set('availableCountries', wire);

        final countries = valueOf(
          await client.commerce.system.getAvailableCountries(
            intentOf(VendureCommerceOperation.availableCountries),
            contextOf(client),
          ),
        );

        expect(countries, isNotEmpty);
        expect(countries.first.id, wire.first['id']);
        // The fragment selects parent { id code } only: the mapper maps that
        // selection into a Region shell instead of failing on the full Region.
        final wireParent = wire.first['parent'];
        if (wireParent is Map) {
          final parent = countries.first.parent;
          expect(parent, isNotNull);
          expect(parent!.id, wireParent['id']);
          expect(parent.code, wireParent['code']);
        }
      },
    );

    test(
      'createAddress/updateAddress decode through addressFromWire',
      () async {
        final client = FakeVendureClient();
        final created =
            CreateCustomerAddressDataMockData.single(seed: 0)
                    .toWire()['createCustomerAddress']
                as Map<String, Object?>;
        final updated =
            UpdateCustomerAddressDataMockData.single(seed: 0)
                    .toWire()['updateCustomerAddress']
                as Map<String, Object?>;
        client.server.set('createCustomerAddress', created);
        client.server.set('updateCustomerAddress', updated);

        final createdAddress = valueOf(
          await client.commerce.customer.createAddress(
            intentOf(VendureCommerceOperation.createAddress),
            contextOf(client),
          ),
        );
        expect(createdAddress.id, created['id']);

        final updatedAddress = valueOf(
          await client.commerce.customer.updateAddress(
            intentOf(VendureCommerceOperation.updateAddress),
            contextOf(client),
          ),
        );
        expect(updatedAddress.id, updated['id']);
      },
    );

    test('getAddresses decodes the list through addressFromWire', () async {
      final client = FakeVendureClient();
      final addressWire =
          CreateCustomerAddressDataMockData.single(seed: 0)
                  .toWire()['createCustomerAddress']
              as Map<String, Object?>;
      client.server.set('activeCustomer', {
        'addresses': [addressWire],
      });

      final addresses = valueOf(
        await client.commerce.customer.getAddresses(
          intentOf(VendureCommerceOperation.customerAddresses),
          contextOf(client),
        ),
      );

      expect(addresses, hasLength(1));
      expect(addresses.first.id, addressWire['id']);
    });

    test(
      'getOrderHistory decodes the items through orderDetailFromWire',
      () async {
        final client = FakeVendureClient();
        final orderWire =
            GetActiveOrderDataMockData.single(seed: 0).toWire()['activeOrder']
                as Map<String, Object?>;
        client.server.set('activeCustomer', {
          'orders': {
            'items': [orderWire],
            'totalItems': 1,
          },
        });

        final orders = valueOf(
          await client.commerce.customer.getOrderHistory(
            intentOf(VendureCommerceOperation.customerOrderHistory),
            contextOf(client),
          ),
        );

        expect(orders, hasLength(1));
        expect(orders.first.id, orderWire['id']);
      },
    );

    test('a wrong-typed customer field raises a boundary failure naming the pointer', () async {
      final client = FakeVendureClient();
      client.server.set('activeCustomer', <String, Object?>{
        'id': '1',
        'createdAt': '2026-01-01T00:00:00Z',
        'updatedAt': '2026-01-01T00:00:00Z',
        'title': null,
        'firstName': 'Ada',
        'lastName': 'Lovelace',
        'phoneNumber': null,
        'emailAddress': 42, // wrong type
      });

      final failure = failureOf(
        await client.commerce.customer.activeCustomer(refresh: true),
      );

      expect(failure.code, 'vendure.boundary');
      expect(failure.message, contains('/activeCustomer/emailAddress'));
    });
  });
}
