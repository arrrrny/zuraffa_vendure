# vendure

The Zuraffa reimplementation of the Vendure Flutter SDK — a GraphQL commerce
seam built on the `zuraffa_graphql` runtime, the `zuraffa_core` kernel and
Zorphy v3 entities.

## Query the catalog

```dart
import 'package:vendure/vendure.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

Future<void> main() async {
  final module = VendureModule(
    config: const VendureConfig(
      endpoint: 'https://shop.example.com/shop-api',
      channelToken: 'channel-eu',
    ),
    credentialStore: mySecureCredentialService,
  );
  final context = ZfaContext.root(
    market: const ZfaMarketContext(
      languageTag: 'en',
      countryCode: 'US',
      currencyCode: 'USD',
      timeZoneId: 'America/New_York',
      isRtl: false,
    ),
  );
  await module.start(context);

  final products = await module.client.execute(
    GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
      document: 'query { products { totalItems } }',
      decodeData: (data) =>
          BoundaryOk(data['products'] as Map<String, Object?>),
    ),
    context: context,
  );

  products.fold(
    (envelope) => print(envelope.data?['totalItems']),
    (failure) => print(failure.message),
  );
  await module.stop();
}
```

## Authenticate a customer

The session token rides the `vendure-auth-token` response header; the session
interceptor captures it, persists it and republishes it on
`module.client.session`:

```dart
await module.client.execute(
  GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
    document:
        r'mutation Login($username: String!, $password: String!) {'
        ' login(username: $username, password: $password) { __typename } }',
    kind: GraphqlOperationKind.mutation,
    decodeData: (data) => BoundaryOk(data),
  ),
  variables: <String, Object?>{'username': 'a@b.com', 'password': 'secret'},
  context: context,
);
print(module.client.session.value.isAuthenticated); // true
```
