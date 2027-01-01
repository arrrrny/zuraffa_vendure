import 'package:test/test.dart';
import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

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
  group('auth flows', () {
    test('register, reset and email-change unions decode as success', () async {
      final client = FakeVendureClient();
      final auth = client.commerce.auth;
      final ctx = contextOf(client);
      const success = <String, Object?>{'__typename': 'Success'};
      client.server.set('registerCustomerAccount', success);
      client.server.set('requestPasswordReset', success);
      client.server.set('updateCustomerPassword', success);
      client.server.set('requestUpdateCustomerEmailAddress', success);
      client.server.set('updateCustomerEmailAddress', success);
      client.server.set('refreshCustomerVerification', success);
      client.server.set('resetPassword', <String, Object?>{
        '__typename': 'CurrentUser',
        'id': 'u1',
        'identifier': 'a@b.c',
        'channels': [
          {
            'id': 'c1',
            'token': 't1',
            'code': 'default',
            'permissions': <Object?>[],
          },
        ],
      });
      client.server.set('verifyCustomerAccount', VendureFixtures.currentUser());
      client.server.set('setCustomerForOrder', VendureFixtures.orderWire());

      expect(
        valueOf(
          await auth.register('a@b.c', ctx, firstName: 'A', lastName: 'B'),
        ),
        isTrue,
      );
      expect(
        valueOf(
          await auth.requestPasswordReset(
            intentOf(VendureCommerceOperation.requestPasswordReset),
            ctx,
          ),
        ),
        isTrue,
      );
      expect(
        valueOf(
          await auth.resetPassword(
            intentOf(VendureCommerceOperation.resetPassword),
            ctx,
          ),
        ),
        isTrue,
      );
      expect(
        valueOf(
          await auth.updateCustomerPassword(
            intentOf(VendureCommerceOperation.updateCustomerPassword),
            ctx,
          ),
        ),
        isTrue,
      );
      expect(
        valueOf(
          await auth.requestUpdateCustomerEmailAddress(
            intentOf(
              VendureCommerceOperation.requestUpdateCustomerEmailAddress,
            ),
            ctx,
          ),
        ),
        isTrue,
      );
      expect(
        valueOf(
          await auth.updateCustomerEmailAddress(
            intentOf(VendureCommerceOperation.updateCustomerEmailAddress),
            ctx,
          ),
        ),
        isTrue,
      );
      expect(
        valueOf(
          await auth.refreshCustomerVerification(
            intentOf(VendureCommerceOperation.refreshCustomerVerification),
            ctx,
          ),
        ),
        isTrue,
      );
      expect(
        valueOf(
          await auth.verifyCustomerAccount(
            intentOf(VendureCommerceOperation.verifyCustomerAccount),
            ctx,
          ),
        ).id,
        'id-0',
      );
      expect(
        valueOf(
          await auth.upgradeGuest(
            intentOf(VendureCommerceOperation.setCustomerForOrder),
            ctx,
          ),
        ).id,
        isNotEmpty,
      );
    });

    test('resetPassword decodes the CurrentUser success as true and the validation error as typed', () async {
      final ok = FakeVendureClient();
      // Merged with the PR's inline mock: the resetPassword decode predicate
      // needs `__typename: CurrentUser` + channel permissions in the wire,
      // which VendureFixtures.currentUser() does not emit (master refactor).
      ok.server.set('resetPassword', <String, Object?>{
        '__typename': 'CurrentUser',
        'id': 'u1',
        'identifier': 'a@b.c',
        'channels': [
          {
            'id': 'c1',
            'token': 't1',
            'code': 'default',
            'permissions': <Object?>[],
          },
        ],
      });
      expect(
        valueOf(
          await ok.commerce.auth.resetPassword(
            vendureIntent(
              VendureCommerceOperation.resetPassword,
              variables: {'token': 't', 'password': 'p'},
            ),
            contextOf(ok),
          ),
        ),
        isTrue,
      );

      final err = FakeVendureClient();
      err.server.set(
        'resetPassword',
        VendureFixtures.errorUnion(
          'PasswordValidationError',
          errorCode: 'PASSWORD_VALIDATION_ERROR',
        ),
      );
      final failure = failureOf(
        await err.commerce.auth.resetPassword(
          vendureIntent(
            VendureCommerceOperation.resetPassword,
            variables: {'token': 't', 'password': 'p'},
          ),
          contextOf(err),
        ),
      );
      expect(failure.code, 'PASSWORD_VALIDATION_ERROR');
    });

    test('a login union error is typed', () async {
      final client = FakeVendureClient();
      client.server.set('login', VendureFixtures.invalidCredentials());

      final failure = failureOf(
        await client.commerce.auth.loginNative(
          'a@b.c',
          'wrong',
          contextOf(client),
        ),
      );

      expect(failure, isA<UnauthenticatedFailure>());
    });

    test(
      'a resetPassword PasswordValidationError is a typed failure',
      () async {
        final client = FakeVendureClient();
        client.server.set('resetPassword', <String, Object?>{
          '__typename': 'PasswordValidationError',
          'errorCode': 'PASSWORD_VALIDATION_ERROR',
          'message': 'weak',
          'validationErrorMessage': 'min 8',
        });

        final failure = failureOf(
          await client.commerce.auth.resetPassword(
            intentOf(VendureCommerceOperation.resetPassword),
            contextOf(client),
          ),
        );

        expect(failure.code, 'PASSWORD_VALIDATION_ERROR');
      },
    );

    test(
      'document-exact auth decode: authenticate, login, verify and me',
      () async {
        final client = FakeVendureClient();
        final userWire = <String, Object?>{
          '__typename': 'CurrentUser',
          ...CurrentUserMockData.single(seed: 0).toWire(),
        };
        client.server.set('authenticate', userWire);
        client.server.set('login', userWire);
        client.server.set('verifyCustomerAccount', userWire);
        client.server.set(
          'me',
          GetCurrentUserDataMockData.single(seed: 0).toWire()['me'],
        );

        final authenticated = valueOf(
          await client.commerce.auth.authenticateNative(
            'a@b.c',
            'pw',
            contextOf(client),
          ),
        );
        expect(authenticated.id, CurrentUserMockData.single(seed: 0).id);

        final loggedIn = valueOf(
          await client.commerce.auth.loginNative(
            'a@b.c',
            'pw',
            contextOf(client),
          ),
        );
        expect(loggedIn.id, CurrentUserMockData.single(seed: 0).id);

        final verified = valueOf(
          await client.commerce.auth.verifyCustomerAccount(
            intentOf(VendureCommerceOperation.verifyCustomerAccount),
            contextOf(client),
          ),
        );
        expect(verified.id, CurrentUserMockData.single(seed: 0).id);

        final current = valueOf(await client.commerce.customer.currentUser());
        expect(current?.id, CurrentUserMockData.single(seed: 0).id);
      },
    );
  });

  group('catalog flows', () {
    test('collections decode the page without caching a summary', () async {
      final client = FakeVendureClient();
      client.server.set(
        'collections',
        VendureFixtures.connection(<Map<String, Object?>>[
          VendureFixtures.collectionWire(),
        ]),
      );

      final page = valueOf(
        await client.commerce.catalog.getCollections(
          intentOf(VendureCommerceOperation.collections),
          contextOf(client),
        ),
      );

      expect(page.items, hasLength(1));
      // A lean list summary is not a full Collection: it stays out of the
      // store so a cache-first read never serves it as one.
      expect(
        valueOf(
          client.commerce.catalog.collectionStore.cachedAll(contextOf(client)),
        ),
        isEmpty,
      );
    });

    test('productBySlug writes the product into the store', () async {
      final client = FakeVendureClient();
      final product = VendureFixtures.product();
      client.server.set('product', product.toWire());

      final decoded = valueOf(
        await client.commerce.catalog.productBySlug(product.slug),
      );

      expect(decoded.id, product.id);
      expect(
        valueOf(
          client.commerce.catalog.productStore.cached(
            product.id,
            contextOf(client),
          ),
        ),
        isNotNull,
      );
    });
  });

  group('order flows', () {
    test('orderByCode decodes the order', () async {
      final client = FakeVendureClient();
      final order = VendureFixtures.order();
      client.server.set('orderByCode', order.toWire());

      final decoded = valueOf(
        await client.commerce.order.getOrderByCode(
          intentOf(VendureCommerceOperation.orderByCode, <String, Object?>{
            'code': order.code,
          }),
          contextOf(client),
        ),
      );

      expect(decoded.id, order.id);
    });

    test('next order states decode as strings', () async {
      final client = FakeVendureClient();
      client.server.set('nextOrderStates', <String>['ArrangingPayment']);

      final states = valueOf(
        await client.commerce.order.getNextOrderStates(
          intentOf(VendureCommerceOperation.nextOrderStates),
          contextOf(client),
        ),
      );

      expect(states, <String>['ArrangingPayment']);
    });

    test('shipping and payment quotes decode as the quote entities a real server answers', () async {
      final client = FakeVendureClient();
      final ctx = contextOf(client);

      // A real server answers eligibleShippingMethods with ShippingMethodQuote
      // payloads (id, name, code, description, price, priceWithTax, metadata),
      // never a full ShippingMethod entity.
      final shippingQuote = ShippingMethodQuoteMockData.single();
      client.server.set('eligibleShippingMethods', <Object?>[
        shippingQuote.toWire(),
      ]);
      final shipping = valueOf(
        await client.commerce.order.getShippingMethods(
          intentOf(VendureCommerceOperation.eligibleShippingMethods),
          ctx,
        ),
      );
      expect(shipping.single.id, shippingQuote.id);

      final paymentQuote = PaymentMethodQuoteMockData.single();
      client.server.set('eligiblePaymentMethods', <Object?>[
        paymentQuote.toWire(),
      ]);
      final payment = valueOf(
        await client.commerce.order.getPaymentMethods(
          intentOf(VendureCommerceOperation.eligiblePaymentMethods),
          ctx,
        ),
      );
      expect(payment.single.id, paymentQuote.id);

      // Negative control: a full ShippingMethod wire is NOT what this field
      // returns, so the strict quote decoder must reject it with a boundary
      // error rather than shell the missing entity fields.
      client.server.set('eligibleShippingMethods', <Object?>[
        ShippingMethodMockData.single().toWire(),
      ]);
      final failure = failureOf(
        await client.commerce.order.getShippingMethods(
          intentOf(VendureCommerceOperation.eligibleShippingMethods),
          ctx,
        ),
      );
      expect(failure.code, 'vendure.boundary');
    });

    test('every order mutation decodes and caches the order', () async {
      final client = FakeVendureClient();
      final order = VendureFixtures.order();
      final wire = order.toWire();
      final operations =
          <VendureCommerceOperation, VendureCommerceUseCase<Order>>{
            VendureCommerceOperation.adjustOrderLine:
                client.commerce.order.adjustOrderLine,
            VendureCommerceOperation.removeOrderLine:
                client.commerce.order.removeOrderLine,
            VendureCommerceOperation.removeAllOrderLines:
                client.commerce.order.removeAllOrderLines,
            VendureCommerceOperation.applyCoupon:
                client.commerce.order.applyCoupon,
            VendureCommerceOperation.removeCoupon:
                client.commerce.order.removeCoupon,
            VendureCommerceOperation.setShippingMethod:
                client.commerce.order.setShippingMethod,
            VendureCommerceOperation.setShippingAddress:
                client.commerce.order.setShippingAddress,
            VendureCommerceOperation.setBillingAddress:
                client.commerce.order.setBillingAddress,
            VendureCommerceOperation.addPayment:
                client.commerce.order.addPayment,
            VendureCommerceOperation.transitionOrderState:
                client.commerce.order.transitionOrderState,
          };
      for (final entry in operations.entries) {
        client.server.set(entry.key.rootField, wire);
        final decoded = valueOf(
          await entry.value(intentOf(entry.key), contextOf(client)),
        );
        expect(decoded.id, order.id, reason: entry.key.name);
      }
      expect(
        valueOf(client.commerce.order.orderStore.cachedAll(contextOf(client))),
        isNotEmpty,
      );
    });

    registerErrorUnionTests();
  });

  group('customer flows', () {
    test('updateProfile decodes the customer union', () async {
      final client = FakeVendureClient();
      final customer = VendureFixtures.customerWire();
      client.server.set('updateCustomer', customer);

      final decoded = valueOf(
        await client.commerce.customer.updateProfile(<String, Object?>{
          'firstName': 'A',
        }),
      );

      expect(decoded.id, '${customer['id']}');
      expect(
        valueOf(
          client.commerce.customer.customerStore.cachedAll(contextOf(client)),
        ),
        hasLength(1),
      );
    });

    test('addresses decode from the creation and update mutations', () async {
      final client = FakeVendureClient();
      final address = VendureFixtures.address();
      client.server.set('createCustomerAddress', address.toWire());
      client.server.set('updateCustomerAddress', address.toWire());
      client.server.set('deleteCustomerAddress', {'success': true});

      final created = valueOf(
        await client.commerce.customer.createAddress(
          intentOf(VendureCommerceOperation.createAddress),
          contextOf(client),
        ),
      );
      final updated = valueOf(
        await client.commerce.customer.updateAddress(
          intentOf(VendureCommerceOperation.updateAddress),
          contextOf(client),
        ),
      );
      final deleted = valueOf(
        await client.commerce.customer.deleteAddress(
          intentOf(VendureCommerceOperation.deleteAddress),
          contextOf(client),
        ),
      );

      expect(created.id, address.id);
      expect(updated.id, address.id);
      expect(deleted, isTrue);
    });

    test('order history and addresses decode from activeCustomer', () async {
      final client = FakeVendureClient();
      client.server.set('activeCustomer', <String, Object?>{
        'id': 'customer-1',
        'orders': VendureFixtures.connection(<Map<String, Object?>>[
          VendureFixtures.orderWire(),
        ]),
        'addresses': <Map<String, Object?>>[VendureFixtures.addressWire()],
      });

      final orders = valueOf(
        await client.commerce.customer.getOrderHistory(
          intentOf(VendureCommerceOperation.customerOrderHistory),
          contextOf(client),
        ),
      );
      final addresses = valueOf(
        await client.commerce.customer.getAddresses(
          intentOf(VendureCommerceOperation.customerAddresses),
          contextOf(client),
        ),
      );

      expect(orders, hasLength(1));
      expect(addresses, hasLength(1));
    });

    test('currentUser decodes and caches the user', () async {
      final client = FakeVendureClient();
      client.server.set('me', VendureFixtures.currentUser());

      final user = valueOf(await client.commerce.customer.currentUser());

      expect(user?.id, 'id-0');
      expect(
        valueOf(
          client.commerce.customer.currentUserStore.cached(
            'id-0',
            contextOf(client),
          ),
        ),
        isNotNull,
      );
    });
  });

  group('system flows', () {
    test('activeChannel decodes, caches and refreshes the channel', () async {
      final client = FakeVendureClient();
      final channel = ChannelMockData.single(seed: 0);
      client.server.set('activeChannel', channel.toWire());

      final decoded = valueOf(await client.commerce.system.activeChannel());

      expect(decoded.id, channel.id);
      expect(
        valueOf(
          client.commerce.system.channelStore.cachedAll(contextOf(client)),
        ),
        hasLength(1),
      );

      valueOf(await client.commerce.system.activeChannel());
      expect(client.port.count('activeChannel'), 1);

      valueOf(await client.commerce.system.activeChannel(refresh: true));
      expect(client.port.count('activeChannel'), 2);
    });

    test('availableCountries decodes the country list', () async {
      final client = FakeVendureClient();
      final country = CountryMockData.single(seed: 0);
      client.server.set('availableCountries', <Map<String, Object?>>[
        country.toWire(),
      ]);

      final countries = valueOf(
        await client.commerce.system.getAvailableCountries(
          intentOf(VendureCommerceOperation.availableCountries),
          contextOf(client),
        ),
      );

      expect(countries.single.code, country.code);
    });
  });

  group('fake port', () {
    GraphqlOperation<Map<String, Object?>, Map<String, Object?>> probe() =>
        GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
          document: 'query Probe { probe }',
          decodeData: (Map<String, Object?> data) =>
              BoundaryOk<Map<String, Object?>>(data),
        );

    test('scripts responses and failures per root field', () async {
      final port = FakeGraphqlPort();
      final context = ZfaContext.root();
      port.enqueue('probe', const <String, Object?>{'probe': 1});

      final answer = await port
          .execute<Map<String, Object?>, Map<String, Object?>>(
            probe(),
            context: context,
          );
      expect(answer.valueOrNull?.data, <String, Object?>{'probe': 1});

      port.enqueueFailure('probe', AppFailure.network(message: 'boom'));
      final failure = await port
          .execute<Map<String, Object?>, Map<String, Object?>>(
            probe(),
            context: context,
          );
      expect(failure.errorOrNull, isA<NetworkFailure>());
      expect(port.count('probe'), 2);

      port.clearScript();
      final fallback = await port
          .execute<Map<String, Object?>, Map<String, Object?>>(
            probe(),
            context: context,
          );
      expect(fallback.errorOrNull, isA<NotFoundFailure>());
    });
  });
}

void registerErrorUnionTests() {
  test('an order modification error is a typed conflict', () async {
    final client = FakeVendureClient();
    client.server.set(
      'adjustOrderLine',
      VendureFixtures.errorUnion(
        'OrderModificationError',
        errorCode: 'ORDER_MODIFICATION_ERROR',
      ),
    );

    final failure = failureOf(
      await client.commerce.order.adjustOrderLine(
        intentOf(VendureCommerceOperation.adjustOrderLine),
        contextOf(client),
      ),
    );

    expect(failure, isA<ConflictFailure>());
  });

  test('a forbidden union error is policy denied', () async {
    final client = FakeVendureClient();
    client.server.set(
      'adjustOrderLine',
      VendureFixtures.errorUnion(
        'ForbiddenError',
        errorCode: 'FORBIDDEN_ERROR',
      ),
    );

    final failure = failureOf(
      await client.commerce.order.adjustOrderLine(
        intentOf(VendureCommerceOperation.adjustOrderLine),
        contextOf(client),
      ),
    );

    expect(failure, isA<PolicyDeniedFailure>());
  });
}
