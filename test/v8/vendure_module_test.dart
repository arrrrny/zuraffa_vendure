import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:vendure/v8.dart';
// The real generated mock for the admin-slice entity the M4b hydration test
// seeds through a module-populated registry (real boundary, no stub).
import 'package:vendure/vendure.dart' show UrlEndpointMockData;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

const VendureConfig _config = VendureConfig(
  endpoint: 'https://shop.example.com/shop-api',
  channelToken: 'channel-eu',
);

const ZfaMarketContext _europe = ZfaMarketContext(
  languageTag: 'de_AT',
  countryCode: 'AT',
  currencyCode: 'EUR',
  timeZoneId: 'Europe/Vienna',
  isRtl: false,
);

final ZfaContext _context = ZfaContext.root(market: _europe);

/// The exact entity names [VendureModule.registerDescriptors] must register.
///
/// Pinned as names, not a count: a descriptor that silently disappears must
/// fail this test. `UpdateAddressInput` is absent because zuraffa_codegen emits
/// it as a `@ZorphyValue` and zorphy emits no descriptor for value nodes
/// (arrrrny/zorphy#1167).
const Set<String> _expectedTypeNames = <String>{
  'Address',
  'Asset',
  'AuthenticationMethod',
  'Channel',
  'ChannelConfig',
  'ChannelSeller',
  'Collection',
  'CollectionBreadcrumb',
  'CollectionTranslation',
  'Country',
  'CurrentUser',
  'CurrentUserChannel',
  'Customer',
  'CustomerGroup',
  'Facet',
  'FacetTranslation',
  'FacetValue',
  'FacetValueTranslation',
  'Fulfillment',
  'HistoryEntry',
  'Node',
  'Order',
  'OrderLine',
  'Parser',
  'Payment',
  'PaymentMethod',
  'PaymentMethodQuote',
  'PaymentMethodTranslation',
  'Product',
  'ProductOption',
  'ProductOptionGroup',
  'ProductOptionGroupTranslation',
  'ProductOptionTranslation',
  'ProductTranslation',
  'ProductUrlTemplate',
  'ProductVariant',
  'ProductVariantTranslation',
  'Promotion',
  'PromotionTranslation',
  'Province',
  'Refund',
  'Region',
  'RegionTranslation',
  'Role',
  'SearchResultAsset',
  'Seller',
  'SellerTranslation',
  'ShippingLine',
  'ShippingMethod',
  'ShippingMethodQuote',
  'ShippingMethodTranslation',
  'Surcharge',
  'Tag',
  'UrlEndpoint',
  'UrlEndpointVersion',
  'UrlTemplate',
  'TaxCategory',
  'TaxRate',
  'User',
  'Zone',
};

/// A credential store whose read fails, as a locked keychain does.
final class _FailingReadCredentialStore implements SecureCredentialService {
  @override
  Future<Result<String?, AppFailure>> read(String key) async =>
      Err<String?, AppFailure>(
        AppFailure.unexpected(message: 'keychain locked', code: 'locked'),
      );

  @override
  Future<Result<void, AppFailure>> write(String key, String secret) async =>
      const Ok<void, AppFailure>(null);

  @override
  Future<Result<void, AppFailure>> delete(String key) async =>
      const Ok<void, AppFailure>(null);
}

void main() {
  group('VendureModule', () {
    test('M1: start builds the client and restores the session', () async {
      final store = VendureMemoryCredentialProvider(<String, String>{
        'vendure.authToken': 'persisted',
      });
      final module = VendureModule(
        config: _config,
        httpClient: MockClient(
          (request) async => http.Response('{"data": {}}', 200),
        ),
        credentialStore: store,
      );

      final started = await module.start(ZfaContext.root());

      expect(started.isOk, isTrue);
      expect(module.client.session.value.authToken, 'persisted');
      await module.stop();
    });

    test('M2: start is idempotent and returns the same client', () async {
      final module = VendureModule(
        config: _config,
        httpClient: MockClient(
          (request) async => http.Response('{"data": {}}', 200),
        ),
        credentialStore: VendureMemoryCredentialProvider(),
      );

      await module.start(ZfaContext.root());
      final first = module.client;
      final second = await module.start(ZfaContext.root());

      expect(second.isOk, isTrue);
      expect(module.client, same(first));
      await module.stop();
    });

    test('M3: stop releases the client and is idempotent', () async {
      final module = VendureModule(
        config: _config,
        httpClient: MockClient(
          (request) async => http.Response('{"data": {}}', 200),
        ),
        credentialStore: VendureMemoryCredentialProvider(),
      );
      await module.start(ZfaContext.root());

      await module.stop();
      await module.stop();

      expect(() => module.client, throwsStateError);
    });

    test('M4: registerDescriptors registers the entity vocabulary', () {
      final module = VendureModule(
        config: _config,
        credentialStore: VendureMemoryCredentialProvider(),
      );
      final registry = ZfaTypeRegistry();

      module.registerDescriptors(registry);

      expect(registry.contains('Address'), isTrue);
      expect(registry.contains('Order'), isTrue);
      expect(registry.contains('Product'), isTrue);
      // The count, not a hand-copied subset: the generator emits 60 single-key
      // descriptors and all 60 must be registered.
      expect(vendureEntityDescriptors.length, 60);
      expect(registry.typeNames.toSet(), _expectedTypeNames);
      // The nine admin-slice entities are named explicitly so a silent drop
      // fails with a named reason, not just a set mismatch.
      for (final name in <String>[
        'ChannelConfig',
        'ChannelSeller',
        'Node',
        'Parser',
        'ProductUrlTemplate',
        'SellerTranslation',
        'UrlEndpoint',
        'UrlEndpointVersion',
        'UrlTemplate',
      ]) {
        expect(
          registry.contains(name),
          isTrue,
          reason: 'admin-slice entity $name must be hydratable',
        );
      }
    });

    test('M4b: a persisted admin-slice record hydrates through the module registry', () {
      final module = VendureModule(
        config: _config,
        credentialStore: VendureMemoryCredentialProvider(),
      );
      final registry = ZfaTypeRegistry();

      module.registerDescriptors(registry);

      // A descriptor that is present but not wired into the store's codec
      // would throw here (ZfaStore.require + strict fromWire); the count
      // proves the record was actually seeded.
      final store = ZfaStore(registry: registry);
      final seeded = store.seedFromWire('UrlEndpoint', <Map<String, Object?>>[
        UrlEndpointMockData.single().toWire(),
      ]);

      expect(seeded, 1);
    });

    test('M5: two modules are isolated instances', () async {
      final first = VendureModule(
        config: _config,
        httpClient: MockClient(
          (request) async => http.Response('{"data": {}}', 200),
        ),
        credentialStore: VendureMemoryCredentialProvider(),
      );
      final second = VendureModule(
        config: const VendureConfig(
          endpoint: 'https://other.example.com/shop-api',
          channelToken: 'channel-us',
        ),
        httpClient: MockClient(
          (request) async => http.Response('{"data": {}}', 200),
        ),
        credentialStore: VendureMemoryCredentialProvider(),
      );
      await first.start(ZfaContext.root());
      await second.start(ZfaContext.root());

      expect(first.client.config.channelToken, 'channel-eu');
      expect(second.client.config.channelToken, 'channel-us');
      await first.stop();
      await second.stop();
    });

    test('M6: a failed restore leaves the module stopped', () async {
      final module = VendureModule(
        config: _config,
        httpClient: MockClient(
          (request) async => http.Response('{"data": {}}', 200),
        ),
        credentialStore: _FailingReadCredentialStore(),
      );

      final first = await module.start(ZfaContext.root());

      expect(first.errorOrNull, isNotNull);
      expect(() => module.client, throwsStateError);
      // The next start must rebuild instead of short-circuiting to Ok with no
      // restored session.
      final second = await module.start(ZfaContext.root());
      expect(second.errorOrNull, isNotNull);
      expect(() => module.client, throwsStateError);
      await module.stop();
    });

    test(
      'M7: the WS transport resolves auth and market params per connect',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        final inits = <Map<String, Object?>>[];
        final sockets = <WebSocket>[];
        final firstInit = Completer<void>();
        final secondInit = Completer<void>();
        server.listen((request) async {
          final socket = await WebSocketTransformer.upgrade(request);
          sockets.add(socket);
          socket.listen((message) {
            final decoded =
                jsonDecode(message as String) as Map<String, dynamic>;
            switch (decoded['type']) {
              case 'connection_init':
                inits.add((decoded['payload'] as Map).cast<String, Object?>());
                if (inits.length == 1 && !firstInit.isCompleted) {
                  firstInit.complete();
                }
                if (inits.length == 2 && !secondInit.isCompleted) {
                  secondInit.complete();
                }
                socket.add(
                  jsonEncode(<String, Object?>{'type': 'connection_ack'}),
                );
              case 'subscribe':
                socket.add(
                  jsonEncode(<String, Object?>{
                    'type': 'next',
                    'id': decoded['id'],
                    'payload': <String, Object?>{
                      'data': <String, Object?>{'ok': true},
                    },
                  }),
                );
              case 'ping':
                socket.add(jsonEncode(<String, Object?>{'type': 'pong'}));
            }
          });
        });
        addTearDown(() async {
          for (final socket in sockets) {
            await socket.close();
          }
          await server.close(force: true);
        });

        final module = VendureModule(
          config: VendureConfig(
            endpoint: 'https://shop.example.com/shop-api',
            channelToken: 'channel-eu',
            wsEndpoint: 'ws://127.0.0.1:${server.port}/graphql',
          ),
          httpClient: MockClient(
            (request) async => http.Response('{"data": {}}', 200),
          ),
          credentialStore: VendureMemoryCredentialProvider(<String, String>{
            'vendure.authToken': 'first',
          }),
        );
        await module.start(ZfaContext.root());
        final subscription = module.client
            .subscribe(
              GraphqlOperation<Map<String, Object?>, bool>(
                document: 'subscription { ok }',
                decodeData: (data) => BoundaryOk(data['ok'] as bool),
              ),
              context: _context,
            )
            .listen((_) {});
        addTearDown(subscription.cancel);

        await firstInit.future;
        expect(inits.first['Authorization'], 'Bearer first');
        expect(inits.first['vendure-token'], 'channel-eu');
        expect(inits.first['Accept-Language'], 'de_AT');

        await module.client.sessionInterceptor.capture(<String, String>{
          'vendure-auth-token': 'second',
        });
        await sockets.first.close();
        await secondInit.future;

        expect(inits[1]['Authorization'], 'Bearer second');
        expect(inits[1]['vendure-token'], 'channel-eu');
        expect(inits[1]['Accept-Language'], 'de_AT');

        await module.stop();
      },
    );

    test('M9: two markets on one module get isolated WS connections that keep '
        'their own headers and the rotated token on reconnect', () async {
      const europeMarket = ZfaMarketContext(
        languageTag: 'de_AT',
        countryCode: 'AT',
        currencyCode: 'EUR',
        timeZoneId: 'Europe/Vienna',
        isRtl: false,
      );
      const americaMarket = ZfaMarketContext(
        languageTag: 'en_US',
        countryCode: 'US',
        currencyCode: 'USD',
        timeZoneId: 'America/New_York',
        isRtl: false,
      );

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final inits = <Map<String, Object?>>[];
      final sockets = <WebSocket>[];
      final twoInits = Completer<void>();
      final thirdInit = Completer<void>();
      server.listen((request) async {
        final socket = await WebSocketTransformer.upgrade(request);
        sockets.add(socket);
        socket.listen((message) {
          final decoded = jsonDecode(message as String) as Map<String, dynamic>;
          switch (decoded['type']) {
            case 'connection_init':
              inits.add((decoded['payload'] as Map).cast<String, Object?>());
              if (inits.length == 2 && !twoInits.isCompleted) {
                twoInits.complete();
              }
              if (inits.length == 3 && !thirdInit.isCompleted) {
                thirdInit.complete();
              }
              socket.add(
                jsonEncode(<String, Object?>{'type': 'connection_ack'}),
              );
            case 'subscribe':
              socket.add(
                jsonEncode(<String, Object?>{
                  'type': 'next',
                  'id': decoded['id'],
                  'payload': <String, Object?>{
                    'data': <String, Object?>{'ok': true},
                  },
                }),
              );
            case 'ping':
              socket.add(jsonEncode(<String, Object?>{'type': 'pong'}));
          }
        });
      });
      addTearDown(() async {
        for (final socket in sockets) {
          await socket.close();
        }
        await server.close(force: true);
      });

      final module = VendureModule(
        config: VendureConfig(
          endpoint: 'https://shop.example.com/shop-api',
          channelToken: 'channel-eu',
          wsEndpoint: 'ws://127.0.0.1:${server.port}/graphql',
        ),
        httpClient: MockClient(
          (request) async => http.Response('{"data": {}}', 200),
        ),
        credentialStore: VendureMemoryCredentialProvider(<String, String>{
          'vendure.authToken': 'first',
        }),
      );
      await module.start(ZfaContext.root());

      final europeSub = module.client
          .subscribe(
            GraphqlOperation<Map<String, Object?>, bool>(
              document: 'subscription { ok }',
              decodeData: (data) => BoundaryOk(data['ok'] as bool),
            ),
            context: ZfaContext.root(market: europeMarket),
          )
          .listen((_) {});
      final americaSub = module.client
          .subscribe(
            GraphqlOperation<Map<String, Object?>, bool>(
              document: 'subscription { ok }',
              decodeData: (data) => BoundaryOk(data['ok'] as bool),
            ),
            context: ZfaContext.root(market: americaMarket),
          )
          .listen((_) {});
      addTearDown(() {
        europeSub.cancel();
        americaSub.cancel();
      });

      // Two isolated connections, one per market, on the same channel token.
      await twoInits.future;
      expect(inits.length, 2);
      expect(inits.map((p) => p['Accept-Language']).toSet(), {
        'de_AT',
        'en_US',
      });
      for (final p in inits) {
        expect(p['vendure-token'], 'channel-eu');
        expect(p['Authorization'], 'Bearer first');
      }

      // Rotate the token and force ONE connection (Europe, sockets[0]) to
      // reconnect: it must come back with its OWN market + the new token,
      // while America's connection is not rebound under Europe.
      await module.client.sessionInterceptor.capture(<String, String>{
        'vendure-auth-token': 'second',
      });
      await sockets[0].close();
      await thirdInit.future;
      expect(inits.length, 3);
      expect(inits[2]['Accept-Language'], 'de_AT');
      expect(inits[2]['Authorization'], 'Bearer second');
      expect(inits[1]['Accept-Language'], 'en_US');
      expect(inits[1]['Authorization'], 'Bearer first');

      await module.stop();
    });

    test(
      'M10: module.stop() closes every pooled per-market transport',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        final sockets = <WebSocket>[];
        server.listen((request) async {
          final socket = await WebSocketTransformer.upgrade(request);
          sockets.add(socket);
          socket.listen((message) {
            final decoded =
                jsonDecode(message as String) as Map<String, dynamic>;
            if (decoded['type'] == 'connection_init') {
              socket.add(
                jsonEncode(<String, Object?>{'type': 'connection_ack'}),
              );
            } else if (decoded['type'] == 'subscribe') {
              socket.add(
                jsonEncode(<String, Object?>{
                  'type': 'next',
                  'id': decoded['id'],
                  'payload': <String, Object?>{
                    'data': <String, Object?>{'ok': true},
                  },
                }),
              );
            }
          });
        });
        addTearDown(() async {
          for (final socket in sockets) {
            await socket.close();
          }
          await server.close(force: true);
        });

        final module = VendureModule(
          config: VendureConfig(
            endpoint: 'https://shop.example.com/shop-api',
            channelToken: 'channel-eu',
            wsEndpoint: 'ws://127.0.0.1:${server.port}/graphql',
          ),
          httpClient: MockClient(
            (request) async => http.Response('{"data": {}}', 200),
          ),
        );
        await module.start(ZfaContext.root());

        final subs = [
          module.client.subscribe(
            GraphqlOperation<Map<String, Object?>, bool>(
              document: 'subscription { ok }',
              decodeData: (data) => BoundaryOk(data['ok'] as bool),
            ),
            context: ZfaContext.root(
              market: const ZfaMarketContext(
                languageTag: 'de_AT',
                countryCode: 'AT',
                currencyCode: 'EUR',
                timeZoneId: 'Europe/Vienna',
                isRtl: false,
              ),
            ),
          ),
          module.client.subscribe(
            GraphqlOperation<Map<String, Object?>, bool>(
              document: 'subscription { ok }',
              decodeData: (data) => BoundaryOk(data['ok'] as bool),
            ),
            context: ZfaContext.root(
              market: const ZfaMarketContext(
                languageTag: 'en_US',
                countryCode: 'US',
                currencyCode: 'USD',
                timeZoneId: 'America/New_York',
                isRtl: false,
              ),
            ),
          ),
        ];
        final List<
          StreamSubscription<Result<GraphqlResponseEnvelope<bool>, AppFailure>>
        >
        subscriptions = [for (final s in subs) s.listen((_) {})];
        addTearDown(() {
          for (final s in subscriptions) {
            s.cancel();
          }
        });

        // Two pooled transports opened (one per market).
        await Future<void>.delayed(const Duration(milliseconds: 500));
        expect(sockets.length, 2);

        // module.stop() closes every pooled transport: every server-side
        // connection is closed.
        await module.stop();
        await Future.wait(
          sockets.map((s) => s.done.timeout(const Duration(seconds: 5))),
        );
        expect(sockets.length, 2);
      },
    );

    test('M8: onSessionExpired is wired through the factory', () async {
      final expired = <VendureSessionState>[];
      final module = VendureModule(
        config: _config,
        httpClient: MockClient(
          (request) async =>
              http.Response('{"errors": [{"message": "expired"}]}', 401),
        ),
        credentialStore: VendureMemoryCredentialProvider(<String, String>{
          'vendure.authToken': 'stale',
        }),
        onSessionExpired: (session) async => expired.add(session),
      );
      await module.start(ZfaContext.root());
      expect(module.client.session.value.authToken, 'stale');

      final result = await module.client.execute(
        GraphqlOperation<Map<String, Object?>, bool>(
          document: 'query { ok }',
          decodeData: (data) => BoundaryOk(data['ok'] as bool),
        ),
        context: _context,
      );

      expect(result.errorOrNull, isA<UnauthenticatedFailure>());
      expect(expired.single.authToken, 'stale');
      expect(module.client.session.value.isAuthenticated, isFalse);
      await module.stop();
    });

    test('M11: module.authSession is the session the owned client bridges to '
        'the wire', () async {
      final recorded = <http.Request>[];
      final module = VendureModule(
        config: _config,
        httpClient: MockClient((request) async {
          recorded.add(request);
          return http.Response('{"data": {}}', 200);
        }),
        credentialStore: VendureMemoryCredentialProvider(),
      );

      await module.start(ZfaContext.root());
      module.authSession.rotate('x');
      final result = await module.client.execute(
        GraphqlOperation<Map<String, Object?>, Object?>(
          document: 'query { x }',
          decodeData: (d) => BoundaryOk<Object?>(d),
        ),
        context: _context,
      );

      expect(result.isOk, isTrue);
      expect(recorded.single.headers['Authorization'], 'Bearer x');
      await module.stop();
    });
  });

  group('VendureModule teardown (issue #133)', () {
    test('stop: a throwing pooled close does not throw and still releases the '
        'owned transport', () async {
      final spy = _CloseTrackingClient();
      final module = VendureModule(
        config: _config,
        httpClient: spy,
        credentialStore: VendureMemoryCredentialProvider(<String, String>{
          'vendure.authToken': 'persisted',
        }),
        subscriptionPortFactory: (
          String key,
          Future<Map<String, Object?>> Function() provider,
        ) => _throwingClosePort(),
      );
      await module.start(ZfaContext.root());

      // Register a subscription so a pooled entry (and its throwing close) exists.
      _subscribeOk(module.client, _context);
      await Future<void>.delayed(const Duration(milliseconds: 500));

      // Pre-fix: dispose() rethrows the pooled close, so stop() throws and skips
      // releasing the transport. Post-fix: stop() completes and releases it.
      await module.stop();

      expect(() => module.client, throwsStateError);
      expect(
        spy.closed,
        isTrue,
        reason:
            'stop() must release the active client '
            'even when dispose() throws (issue #133)',
      );
    });

    test(
      'stop: a second stop after a throwing close completes without throwing',
      () async {
        final spy = _CloseTrackingClient();
        final module = VendureModule(
          config: _config,
          httpClient: spy,
          credentialStore: VendureMemoryCredentialProvider(<String, String>{
            'vendure.authToken': 'persisted',
          }),
          subscriptionPortFactory: (
            String key,
            Future<Map<String, Object?>> Function() provider,
          ) => _throwingClosePort(),
        );
        await module.start(ZfaContext.root());
        _subscribeOk(module.client, _context);
        await Future<void>.delayed(const Duration(milliseconds: 500));

        await module.stop(); // throws on the unfixed tree
        await module.stop(); // idempotent: must complete without throwing

        expect(() => module.client, throwsStateError);
        expect(spy.closed, isTrue);
      },
    );

    test('start: a failed restore returns the Err and releases the client even '
        'when disposal is involved', () async {
      final spy = _CloseTrackingClient();
      final module = VendureModule(
        config: _config,
        httpClient: spy,
        credentialStore: _FailingReadCredentialStore(),
        subscriptionPortFactory: (
          String key,
          Future<Map<String, Object?>> Function() provider,
        ) => _throwingClosePort(),
      );

      final restored = await module.start(ZfaContext.root());

      expect(restored.errorOrNull, isNotNull);
      expect(() => module.client, throwsStateError);
      // The failed-restore cleanup must release the active client instead of
      // leaking it (issue #133).
      expect(
        spy.closed,
        isTrue,
        reason:
            'a failed start must release the active '
            'client even when dispose() throws (issue #133)',
      );
    });
  });
}

/// An [http.Client] that records whether [close] was called, so a test can tell
/// whether the module released the transport it was handed (issue #133).
class _CloseTrackingClient extends http.BaseClient {
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      throw UnimplementedError('the transport spy is never sent to');

  @override
  void close() {
    closed = true;
  }
}

/// A port that answers one Ok and stays open, mirroring the helper in
/// test/v8/vendure_client_test.dart:53-92.
class _StaticPort implements GraphqlPort {
  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) {
    final decoded = operation.decodeData(<String, Object?>{'ok': true});
    return switch (decoded) {
      BoundaryOk<TData>(:final value) => Stream.value(
        Ok<GraphqlResponseEnvelope<TData>, AppFailure>(
          GraphqlResponseEnvelope<TData>(data: value),
        ),
      ),
      BoundaryErr<TData>() => Stream.value(
        Err<GraphqlResponseEnvelope<TData>, AppFailure>(
          AppFailure.unexpected(message: 'decode failed'),
        ),
      ),
    };
  }

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) async => throw UnsupportedError('execute is not the port under test');
}

/// A pooled subscription port whose close throws a [StateError], mirroring the
/// helper in test/v8/vendure_client_test.dart:185-200 (issue #90 semantics: a
/// failing close must not abort the dispose close loop but does surface).
PooledSubscriptionPort _throwingClosePort() {
  return PooledSubscriptionPort(
    _StaticPort(),
    () async => throw StateError('close bug'),
  );
}

void _subscribeOk(VendureClient client, ZfaContext context) {
  client
      .subscribe(
        GraphqlOperation<Map<String, Object?>, bool>(
          document: 'subscription { ok }',
          decodeData: (data) => BoundaryOk(data['ok'] as bool),
        ),
        context: context,
      )
      .listen((_) {});
}
