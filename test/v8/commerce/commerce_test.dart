import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart' show PatchValue;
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

void main() {
  group('intent', () {
    test('replaySafe is true for queries and only keyed mutations', () {
      const query = VendureCommerceIntent(VendureCommerceOperation.products);
      const mutation = VendureCommerceIntent(VendureCommerceOperation.addItem);
      const keyed = VendureCommerceIntent(
        VendureCommerceOperation.addItem,
        idempotencyKey: 'k',
      );

      expect(query.replaySafe, isTrue);
      expect(mutation.replaySafe, isFalse);
      expect(keyed.replaySafe, isTrue);
    });

    test('toString names the operation and the key when there is one', () {
      expect(
        const VendureCommerceIntent(VendureCommerceOperation.products)
            .toString(),
        'VendureCommerceIntent(products)',
      );
      expect(
        const VendureCommerceIntent(
          VendureCommerceOperation.addItem,
          idempotencyKey: 'k',
        ).toString(),
        'VendureCommerceIntent(addItem, key: k)',
      );
    });

    test('toWire carries the operation, root field, variables and key', () {
      const keyed = VendureCommerceIntent(
        VendureCommerceOperation.addItem,
        variables: <String, Object?>{'productVariantId': 'v1'},
        idempotencyKey: 'k',
      );
      const plain = VendureCommerceIntent(VendureCommerceOperation.products);

      expect(keyed.toWire(), <String, Object?>{
        'operation': 'addItem',
        'operationName': 'addItem',
        'kind': 'mutation',
        'rootField': 'addItemToOrder',
        'variables': <String, Object?>{'productVariantId': 'v1'},
        'idempotencyKey': 'k',
      });
      expect(plain.toWire(), <String, Object?>{
        'operation': 'products',
        'operationName': 'products',
        'kind': 'list',
        'rootField': 'products',
        'variables': <String, Object?>{},
      });
    });

    test('the digest is stable over meaning, not identity', () {
      const first = VendureCommerceIntent(
        VendureCommerceOperation.addItem,
        variables: <String, Object?>{'quantity': 1, 'productVariantId': 'v1'},
      );
      const second = VendureCommerceIntent(
        VendureCommerceOperation.addItem,
        variables: <String, Object?>{'productVariantId': 'v1', 'quantity': 1},
      );
      const different = VendureCommerceIntent(
        VendureCommerceOperation.addItem,
        variables: <String, Object?>{'quantity': 2, 'productVariantId': 'v1'},
      );

      expect(first.intentDigest(), second.intentDigest());
      expect(first.intentDigest(), isNot(different.intentDigest()));
    });
  });

  group('catalog', () {
    test('products decode the page without caching a hollow summary', () async {
      final client = FakeVendureClient();
      final wire = VendureFixtures.productWire();
      client.server.set(
        'products',
        VendureFixtures.connection(<Map<String, Object?>>[wire]),
      );

      final page = valueOf(await client.commerce.catalog.products());

      expect(page.items, hasLength(1));
      expect(page.totalItems, 1);
      expect(client.port.count('products'), 1);
      // The list document is lean: its summary must not enter the
      // full-entity cache, or a detail read would serve it as the product.
      expect(client.commerce.catalog.productStore.cachedAll(), isEmpty);
    });

    test(
      'productById serves a cached entity without a second request',
      () async {
        final client = FakeVendureClient();
        final product = VendureFixtures.product();
        client.server.set('product', product.toWire());

        final first = valueOf(
          await client.commerce.catalog.productById(product.id),
        );
        final second = valueOf(
          await client.commerce.catalog.productById(product.id),
        );

        expect(first.id, product.id);
        expect(second.id, product.id);
        expect(client.port.count('product'), 1);
      },
    );

    test('a missing product is a typed notFound failure', () async {
      final client = FakeVendureClient();
      client.server.set('product', null);

      final failure = failureOf(
        await client.commerce.catalog.productById('missing'),
      );

      expect(failure, isA<NotFoundFailure>());
    });
  });

  group('auth', () {
    test(
      'authenticate caches the user and rotates the session token',
      () async {
        final client = FakeVendureClient();
        client.server.set('authenticate', VendureFixtures.currentUser());

        final user = valueOf(
          await client.commerce.auth.authenticateNative(
            'shopper@example.com',
            'secret',
            contextOf(client),
            renewToken: () async => 'token-1',
          ),
        );

        expect(user.id, 'id-0');
        expect(client.session.token, 'token-1');
        expect(client.commerce.auth.currentUsers.cached('id-0'), isNotNull);
      },
    );

    test(
      'invalid credentials answer a typed unauthenticated failure',
      () async {
        final client = FakeVendureClient();
        client.server.set('authenticate', VendureFixtures.invalidCredentials());

        final failure = failureOf(
          await client.commerce.auth.authenticateNative(
            'shopper@example.com',
            'wrong',
            contextOf(client),
          ),
        );

        expect(failure, isA<UnauthenticatedFailure>());
        expect(failure.code, 'INVALID_CREDENTIALS_ERROR');
        expect(client.session.token, isNull);
      },
    );

    test('logout clears the session', () async {
      final client = FakeVendureClient();
      client.session.rotate('token-1');
      client.server.set('logout', true);

      expect(
        valueOf(await client.commerce.auth.logoutAndClear(contextOf(client))),
        isTrue,
      );
      expect(client.session.token, isNull);
    });
  });

  group('order', () {
    test('activeOrder is cached in the store', () async {
      final client = FakeVendureClient();
      final order = VendureFixtures.order();
      client.server.set('activeOrder', order.toWire());

      final first = valueOf(await client.commerce.order.activeOrder());
      final second = valueOf(await client.commerce.order.activeOrder());

      expect(first?.id, order.id);
      expect(second?.id, order.id);
      expect(client.port.count('activeOrder'), 1);
    });

    test('addVariant applies a successful mutation', () async {
      final client = FakeVendureClient();
      client.server.set('addItemToOrder', VendureFixtures.orderWire());

      final outcome = await client.commerce.order.addVariant(
        'variant-1',
        2,
        context: contextOf(client),
      );

      expect(outcome, isA<VendureApplied<Order>>());
      expect(client.port.count('addItemToOrder'), 1);
    });

    test('an error union is a typed rejection, not a crash', () async {
      final client = FakeVendureClient();
      client.server.set(
        'addItemToOrder',
        VendureFixtures.errorUnion(
          'InsufficientStockError',
          errorCode: 'INSUFFICIENT_STOCK_ERROR',
        ),
      );

      final outcome = await client.commerce.order.addVariant(
        'variant-1',
        99,
        context: contextOf(client),
      );

      expect(outcome, isA<VendureRejected<Order>>());
      expect(
        (outcome as VendureRejected<Order>).failure.code,
        'INSUFFICIENT_STOCK_ERROR',
      );
    });

    test('an offline edit is queued and drained later', () async {
      final client = FakeVendureClient();
      client.goOffline();

      final queued = await client.commerce.order.addVariant(
        'variant-1',
        1,
        context: contextOf(client),
        idempotencyKey: 'cart-edit-1',
      );

      expect(queued, isA<VendureQueued<Order>>());
      expect(await client.outbox.pendingCount, 1);

      client.goOnline();
      client.server.set('addItemToOrder', VendureFixtures.orderWire());
      final pushed = valueOf(
        await client.commerce.order.drainOutbox(context: contextOf(client)),
      );

      expect(pushed, 1);
      expect(await client.outbox.pendingCount, 0);
    });

    test('a keyed mutation is not sent twice', () async {
      final client = FakeVendureClient();
      client.server.set('addItemToOrder', VendureFixtures.orderWire());

      await client.commerce.order.addVariant(
        'variant-1',
        1,
        context: contextOf(client),
        idempotencyKey: 'checkout-1',
      );
      await client.commerce.order.addVariant(
        'variant-1',
        1,
        context: contextOf(client),
        idempotencyKey: 'checkout-1',
      );

      expect(client.port.count('addItemToOrder'), 1);
    });
  });

  group('customer', () {
    test('active customer is cached and watchable', () async {
      final client = FakeVendureClient();
      final wire = VendureFixtures.customerWire();
      client.server.set('activeCustomer', wire);

      final customer = valueOf(await client.commerce.customer.activeCustomer());
      final watched = await client.commerce.customer
          .watchActiveCustomer(
            const VendureCommerceIntent(
              VendureCommerceOperation.activeCustomer,
            ),
            contextOf(client),
          )
          .first;

      expect(customer?.id, isNotEmpty);
      expect(watched?.id, customer?.id);
      expect(client.port.count('activeCustomer'), 1);
    });

    test('an anonymous session is a null success', () async {
      final client = FakeVendureClient();
      client.server.set('activeCustomer', null);

      expect(
        await client.commerce.customer.activeCustomer(),
        isA<Ok<Customer?, AppFailure>>(),
      );
      expect(valueOf(await client.commerce.customer.activeCustomer()), isNull);
    });

    test(
      'an absent envelope key is a boundary failure, not an empty one',
      () async {
        final client = FakeVendureClient();
        client.port.enqueue('activeCustomer', const <String, Object?>{});

        final failure = failureOf(
          await client.commerce.customer.activeCustomer(),
        );

        expect(failure.code, 'vendure.boundary');
      },
    );
  });

  group('system', () {
    test('currencies project the active channel policy', () async {
      final client = FakeVendureClient();
      client.server.set('activeChannel', <String, Object?>{
        'id': 'channel-1',
        'defaultCurrencyCode': 'USD',
        'availableCurrencyCodes': <String>['USD', 'EUR'],
      });

      final policy = valueOf(
        await client.commerce.system.getCurrencies(
          const VendureCommerceIntent(VendureCommerceOperation.currencies),
          contextOf(client),
        ),
      );

      expect(policy.defaultCurrencyCode, 'USD');
      expect(policy.availableCurrencyCodes, <String>['USD', 'EUR']);
    });

    test('tax regions project the configured rates', () async {
      final client = FakeVendureClient();
      client.server.set('taxRates', <String, Object?>{
        'items': <Map<String, Object?>>[
          <String, Object?>{
            'id': 'tax-1',
            'name': 'VAT',
            'enabled': true,
            'value': 20.0,
            'zone': <String, Object?>{'name': 'EU'},
          },
        ],
        'totalItems': 1,
      });

      final regions = valueOf(
        await client.commerce.system.getTaxRegions(
          const VendureCommerceIntent(VendureCommerceOperation.taxRates),
          contextOf(client),
        ),
      );

      expect(regions, hasLength(1));
      expect(regions.single.name, 'VAT');
      expect(regions.single.zoneName, 'EU');
    });
  });

  group('custom operations', () {
    test('a consumer document runs through the gateway', () async {
      final client = FakeVendureClient();
      client.server.set('ping', 'pong');

      final answer = valueOf(
        await client.commerce.custom.query<void, String>(
          GraphqlOperation<void, String>(
            document: 'query Ping { ping }',
            variables: null,
            encodeVariables: (_) => const <String, Object?>{},
            decode: (data) => '${data['ping']}',
          ),
          contextOf(client),
        ),
      );

      expect(answer, 'pong');
    });
  });

  group('gateway', () {
    test(
      'the circuit breaker opens after repeated retryable failures',
      () async {
        final client = FakeVendureClient();
        client.goOffline();

        for (var attempt = 0; attempt < 3; attempt++) {
          failureOf(await client.commerce.order.activeOrder());
        }
        final sentBefore = client.port.sent.length;
        final failure = failureOf(await client.commerce.order.activeOrder());

        expect(failure.code, 'circuit_open');
        expect(client.port.sent.length, sentBefore);
      },
    );

    test('a 401 is a typed unauthenticated failure', () async {
      final client = FakeVendureClient();
      client.requireToken('token-1');
      client.expireToken();
      client.server.set('activeOrder', VendureFixtures.orderWire());

      final failure = failureOf(await client.commerce.order.activeOrder());

      expect(failure, isA<UnauthenticatedFailure>());
    });

    test('the flight recorder captures a failed intent', () async {
      final client = FakeVendureClient();
      client.goOffline();
      failureOf(await client.commerce.order.activeOrder());

      final recorder = client.commerce.gateway.flightRecorder;
      expect(recorder, isNotNull);
      expect(recorder!.entryCount, greaterThan(0));
    });

    test('the virtual clock advances deterministically', () {
      final client = FakeVendureClient();
      final before = client.clock.now;
      client.advance(const Duration(minutes: 5));
      expect(client.clock.now.difference(before), const Duration(minutes: 5));
    });
  });

  group('store repository', () {
    test(
      'readAllThrough caches the fetched list and refreshes on demand',
      () async {
        final client = FakeVendureClient();
        final repository = client.commerce.catalog.productStore;
        final product = VendureFixtures.product();
        var fetches = 0;
        Future<Result<List<Product>, AppFailure>> fetch() async {
          fetches++;
          return Ok<List<Product>, AppFailure>(<Product>[product]);
        }

        expect(valueOf(await repository.readAllThrough(fetch)), hasLength(1));
        expect(valueOf(await repository.readAllThrough(fetch)), hasLength(1));
        expect(fetches, 1);
        expect(repository.cachedAll(), hasLength(1));

        expect(
          valueOf(await repository.readAllThrough(fetch, refresh: true)),
          hasLength(1),
        );
        expect(fetches, 2);
      },
    );

    test('readThrough refreshes on demand', () async {
      final client = FakeVendureClient();
      final repository = client.commerce.catalog.productStore;
      final product = VendureFixtures.product();
      var fetches = 0;
      Future<Result<Product, AppFailure>> fetch() async {
        fetches++;
        return Ok<Product, AppFailure>(product);
      }

      valueOf(await repository.readThrough(product.id, fetch));
      valueOf(await repository.readThrough(product.id, fetch));
      expect(fetches, 1);
      valueOf(await repository.readThrough(product.id, fetch, refresh: true));
      expect(fetches, 2);
    });
  });

  group('store repository', () {
    test(
      'watch emits the cached entity first and on every store change',
      () async {
        final client = FakeVendureClient();
        final repository = client.commerce.catalog.productStore;
        final first = ProductMockData.single(seed: 0);
        final updated = first.copyWith(enabled: !first.enabled);
        repository.put(first);

        final events = <Product?>[];
        final subscription = repository.watch(first.id).listen(events.add);
        await pumpEventQueue();
        expect(events, <Product?>[first]);

        repository.put(updated);
        await pumpEventQueue();
        expect(events, <Product?>[first, updated]);

        await subscription.cancel();
      },
    );

    test('evicting a singleton key stops it retargeting', () async {
      final client = FakeVendureClient();
      final repository = client.commerce.catalog.productStore;
      final first = ProductMockData.single(seed: 0);
      final second = ProductMockData.single(seed: 1);
      final third = ProductMockData.single(seed: 2);

      valueOf(
        await repository.readThrough(
          'active-product',
          () async => Ok<Product, AppFailure>(first),
          singleton: true,
        ),
      );
      repository.evict('active-product');

      // A later non-singleton read of the same logical key must not
      // re-register the slot evict just dropped.
      valueOf(
        await repository.readThrough(
          'active-product',
          () async => Ok<Product, AppFailure>(second),
        ),
      );
      repository.put(third);

      expect(repository.cached('active-product'), isNull);
    });

    test('a page write never retargets a singleton slot', () async {
      final client = FakeVendureClient();
      final repository = client.commerce.catalog.productStore;
      final first = ProductMockData.single(seed: 0);
      final second = ProductMockData.single(seed: 1);

      valueOf(
        await repository.readThrough(
          'active-product',
          () async => Ok<Product, AppFailure>(first),
          singleton: true,
        ),
      );
      repository.putAll(<Product>[second]);

      expect(repository.cached('active-product')?.id, first.id);
      expect(repository.cached(second.id)?.id, second.id);

      repository.evict('active-product');
      expect(repository.cached('active-product'), isNull);
    });
  });

  group('offline queue', () {
    test(
      'a partial drain retires what landed before stamping the retry',
      () async {
        final client = FakeVendureClient();
        client.goOffline();
        await client.commerce.order.addVariant(
          'variant-1',
          1,
          context: contextOf(client),
        );
        await client.commerce.order.addVariant(
          'variant-2',
          1,
          context: contextOf(client),
          idempotencyKey: 'k-2',
        );
        expect(await client.outbox.pendingCount, 2);

        final pushed = <VendureCommerceIntent>[];
        final result = await client.outbox.drain(
          context: contextOf(client),
          push: (intent) async {
            pushed.add(intent);
            if (pushed.length == 2) {
              return Err<void, AppFailure>(
                AppFailure.network(message: 'flaky'),
              );
            }
            return const Ok<void, AppFailure>(null);
          },
        );

        expect(result, isA<Err<int, AppFailure>>());
        expect(pushed, hasLength(2));
        expect(pushed.every((intent) => intent.idempotencyKey != null), isTrue);
        expect(await client.outbox.pendingCount, 1);
      },
    );

    test(
      'an unkeyed queued edit is identified by its canonical digest',
      () async {
        final client = FakeVendureClient();
        client.goOffline();

        final outcome = await client.commerce.order.addVariant(
          'variant-1',
          1,
          context: contextOf(client),
        );

        expect(outcome, isA<VendureQueued<Order>>());
        expect(
          (outcome as VendureQueued<Order>).requestId,
          startsWith('auto-'),
        );
      },
    );

    test('a keyed queued edit keeps its idempotency key', () async {
      final client = FakeVendureClient();
      client.goOffline();

      await client.commerce.order.addVariant(
        'variant-1',
        1,
        context: contextOf(client),
        idempotencyKey: 'k-9',
      );

      final entry = (await client.outboxStorage.readPending()).single;
      final patch = QueuedOrderMutationPatch.fromWire(entry.patchWire)
          .getOrThrow();
      final mutation = patch.apply(
        QueuedOrderMutation.fromTrusted(
          id: '',
          operation: '',
          queuedAtMillis: 0,
        ),
      );
      expect(mutation.idempotencyKey, 'k-9');
    });

    test('a failed drain stamps the retry instant one backoff ahead', () async {
      final client = FakeVendureClient();
      client.goOffline();
      await client.commerce.order.addVariant(
        'variant-1',
        1,
        context: contextOf(client),
        idempotencyKey: 'k-retry',
      );
      final before = client.clock.nowMillis;

      final result = await client.outbox.drain(
        context: contextOf(client),
        push: (_) async =>
            Err<void, AppFailure>(AppFailure.network(message: 'still offline')),
      );

      expect(result, isA<Err<int, AppFailure>>());
      final entry = (await client.outboxStorage.readPending()).single;
      expect(entry.nextRetryAtMillis, before + 30000);
    });

    test(
      'a queued unknown operation stamps the retry instant and never runs',
      () async {
        final client = FakeVendureClient();
        final outbox = client.outbox.outbox;
        await outbox.enqueue(
          'ghost',
          QueuedOrderMutationPatch(
            id: const PatchValue<String>.set('ghost'),
            operation: const PatchValue<String>.set('ghostOperation'),
            queuedAtMillis: PatchValue<int>.set(client.clock.nowMillis),
          ),
          requestId: 'ghost',
          context: contextOf(client),
        );
        final before = client.clock.nowMillis;

        final result = await client.outbox.drain(
          context: contextOf(client),
          push: (_) async =>
              throw StateError('an unknown operation must not be'),
        );

        expect(result, isA<Err<int, AppFailure>>());
        expect(
          (result as Err<int, AppFailure>).failure.code,
          'vendure.outbox.unknown_operation',
        );
        final entry = (await client.outboxStorage.readPending()).single;
        expect(entry.nextRetryAtMillis, before + 30000);
      },
    );
  });
}
