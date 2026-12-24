import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:vendure/v8.dart' hide GraphqlOperation;
import 'package:zorphy_annotation/zorphy_annotation.dart';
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
  'Order',
  'OrderLine',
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
  'ShippingLine',
  'ShippingMethod',
  'ShippingMethodQuote',
  'ShippingMethodTranslation',
  'Surcharge',
  'Tag',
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
      expect(registry.typeNames.toSet(), _expectedTypeNames);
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
  });
}
