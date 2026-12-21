// The Admin API registry operations: each one runs its own generated
// document through the commerce gateway and decodes into its typed entity at
// the wire boundary, so a consumer never supplies a GraphQL document.
import 'package:test/test.dart';
import 'package:vendure/src/v8/testing/fake_graphql_port.dart';
import 'package:vendure/src/v8/testing/fake_vendure_client.dart';
import 'package:vendure/vendure.dart';

Map<String, Object?> _channelListPayload() => <String, Object?>{
  'items': <Object?>[
    <String, Object?>{
      'id': 'channel-1',
      'code': 'eu',
      'token': 'token-eu',
      'defaultLanguageCode': 'en',
      'availableLanguageCodes': <Object?>['en', 'de'],
      'defaultCurrencyCode': 'EUR',
      'availableCurrencyCodes': <Object?>['EUR'],
      'pricesIncludeTax': true,
      'defaultTaxZone': <String, Object?>{'id': 'zone-1', 'name': 'EU'},
      'defaultShippingZone': <String, Object?>{'id': 'zone-1', 'name': 'EU'},
      'seller': <String, Object?>{'id': 'seller-1', 'name': 'Acme'},
    },
  ],
  'totalItems': 1,
};

void main() {
  late FakeVendureClient fake;

  setUp(() => fake = FakeVendureClient());

  test('channels decodes the channel list into its typed entity', () async {
    fake.server.set('channels', _channelListPayload());

    final result = await fake.commerce.registry.channels();

    expect(result.errorOrNull, isNull);
    final list = result.valueOrNull!.channels;
    expect(list.totalItems, 1);
    final channel = list.items.single;
    expect(channel.code, 'eu');
    expect(channel.token, 'token-eu');
    expect(channel.defaultTaxZone?.name, 'EU');
    expect(channel.defaultLanguageCode.name, 'en');
  });

  test(
    'the registry dispatches over the admin port when one is given',
    () async {
      final shop = FakeGraphqlPort();
      final admin = FakeGraphqlPort();
      admin.enqueue('channels', <String, Object?>{
        'channels': _channelListPayload(),
      });
      final commerce = VendureCommerce.create(port: shop, adminPort: admin);

      final result = await commerce.registry.channels();

      expect(result.errorOrNull, isNull);
      expect(admin.count('channels'), 1);
      expect(shop.sent, isEmpty);
    },
  );

  test('url endpoints decode every selected field', () async {
    final endpoint = GetAllUrlEndpointsDataGetAllUrlEndpointsMockData.single(
      seed: 3,
    );
    fake.server.set('getAllUrlEndpoints', <Object?>[endpoint.toWire()]);

    final result = await fake.commerce.registry.urlEndpoints();

    expect(result.errorOrNull, isNull);
    expect(result.valueOrNull!.getAllUrlEndpoints.single, endpoint);
    expect(fake.port.count('getAllUrlEndpoints'), 1);
  });

  test('one endpoint by id sends the id and decodes it', () async {
    final endpoint = GetUrlEndpointDataGetUrlEndpointMockData.single(seed: 4);
    fake.server.set('getUrlEndpoint', endpoint.toWire());

    final result = await fake.commerce.registry.urlEndpoint('endpoint-1');

    expect(result.errorOrNull, isNull);
    expect(result.valueOrNull!.getUrlEndpoint, endpoint);
    expect(fake.port.sent.single.variables, <String, Object?>{
      'id': 'endpoint-1',
    });
  });

  test('update sends the typed input and decodes the answer', () async {
    final endpoint = UpdateUrlEndpointDataUpdateUrlEndpointMockData.single(
      seed: 5,
    );
    fake.server.set('updateUrlEndpoint', endpoint.toWire());
    final input = UpdateUrlEndpointInput.fromTrusted(
      name: 'renamed',
      timeout: 2500,
    );

    final result = await fake.commerce.registry.updateUrlEndpoint(
      'endpoint-1',
      input,
    );

    expect(result.errorOrNull, isNull);
    expect(result.valueOrNull!.updateUrlEndpoint, endpoint);
    final call = fake.port.sent.single;
    expect(call.kind, 'mutation');
    expect(call.variables['id'], 'endpoint-1');
    final wireInput = call.variables['input']! as Map<String, Object?>;
    expect(wireInput['name'], 'renamed');
    expect(wireInput['timeout'], 2500);
  });
}
