import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:vendure/v8.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

const VendureConfig _config = VendureConfig(
  endpoint: 'https://shop.example.com/shop-api',
  channelToken: 'channel-eu',
);

void main() {
  group('VendureModule', () {
    test('M1: start builds the client and restores the session', () async {
      final store = VendureMemoryCredentialStore(<String, String>{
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
        credentialStore: VendureMemoryCredentialStore(),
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
        credentialStore: VendureMemoryCredentialStore(),
      );
      await module.start(ZfaContext.root());

      await module.stop();
      await module.stop();

      expect(() => module.client, throwsStateError);
    });

    test('M4: registerDescriptors registers the entity vocabulary', () {
      final module = VendureModule(
        config: _config,
        credentialStore: VendureMemoryCredentialStore(),
      );
      final registry = ZfaTypeRegistry();

      module.registerDescriptors(registry);

      expect(registry.contains('Address'), isTrue);
      expect(registry.contains('Order'), isTrue);
      expect(registry.contains('Product'), isTrue);
      expect(registry.typeNames.length, vendureEntityDescriptors.length);
    });

    test('M5: two modules are isolated instances', () async {
      final first = VendureModule(
        config: _config,
        httpClient: MockClient(
          (request) async => http.Response('{"data": {}}', 200),
        ),
        credentialStore: VendureMemoryCredentialStore(),
      );
      final second = VendureModule(
        config: const VendureConfig(
          endpoint: 'https://other.example.com/shop-api',
          channelToken: 'channel-us',
        ),
        httpClient: MockClient(
          (request) async => http.Response('{"data": {}}', 200),
        ),
        credentialStore: VendureMemoryCredentialStore(),
      );
      await first.start(ZfaContext.root());
      await second.start(ZfaContext.root());

      expect(first.client.config.channelToken, 'channel-eu');
      expect(second.client.config.channelToken, 'channel-us');
      await first.stop();
      await second.stop();
    });
  });
}
