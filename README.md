<!-- ZURAFFA-LAUNCH-PROMO (valid until Dec 1, 2026) -->
## 🦒 [Zuraffa Browser](https://zuraffa.com) — now live

<div align="center">
  <a href="https://zuraffa.com"><img src="https://zuraffa.com/img/zuraffa-browser-home.jpg" alt="Zuraffa Browser — 10 Browsers. One window." width="800"></a>
</div>

**[Zuraffa Browser](https://zuraffa.com)** — the multi-tasking browser for AI agents & humans — is live on the [Mac App Store](https://apps.apple.com/app/id6811352058).

🎁 **Launch offer: 6 months free with code `ZURAFFA`** — no credit card, no subscription, no payment. Redeem in-app until **Dec 1, 2026**.

---

# vendure

The Zuraffa reimplementation of the Vendure Flutter SDK — the GraphQL
commerce seam for the Zuraffa ecosystem: authenticate, manage orders, browse
the catalog, manage customers, inspect the system, and run custom operations
against a Vendure shop-api.

Built on the v8 stack: the `zuraffa_graphql` runtime (`GraphqlPort`), the
`zuraffa_core` kernel (`ZfaContext`, `ZfaMarketContext`, `Result`,
`AppFailure`, `ZfaSignal`, `ZfaModule`), and Zorphy v3 entity types with
boundary wire codecs.

## Install

```yaml
dependencies:
  vendure: ^8.0.0-dev.72
```

## Usage

One `VendureModule` owns one `VendureClient`. There is no global instance:
two modules are two isolated clients (two channels, two profiles, two markets)
with no shared static state.

```dart
import 'package:vendure/vendure.dart' hide GraphqlOperation;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

final module = VendureModule(
  config: const VendureConfig(
    endpoint: 'https://shop.example.com/shop-api',
    channelToken: 'channel-eu',
    // apiKey, apiKeyHeaderKey, appCheckTokenProvider, wsEndpoint, timeout…
  ),
  credentialStore: VendureMemoryCredentialProvider(), // in-memory dev store — pass a platform store (Keychain/Keystore) in production
);

final context = ZfaContext.root(
  market: const ZfaMarketContext(
    languageTag: 'de_AT',
    countryCode: 'AT',
    currencyCode: 'EUR',
    timeZoneId: 'Europe/Vienna',
    isRtl: false,
  ),
);

await module.start(context); // restores the persisted session

final orderResult = await module.client.execute<Map<String, Object?>, Map<String, Object?>>(
  GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
    document: r'query ActiveOrder($languageCode: LanguageCode) { activeOrder { id currencyCode } }',
    operationName: 'ActiveOrder',
    decodeData: (data) => BoundaryOk<Map<String, Object?>>(
      (data['activeOrder'] as Map?)?.cast<String, Object?>() ?? const {},
    ),
  ),
  context: context,
);

final addItemResult = await module.client.execute<Map<String, Object?>, Map<String, Object?>>(
  GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
    document: r'mutation AddItem($variantId: ID!, $quantity: Int!) {'
        r' addItemToOrder(productVariantId: $variantId, quantity: $quantity) {'
        r'  ... on Order { id } } }',
    operationName: 'AddItem',
    kind: GraphqlOperationKind.mutation,
    decodeData: (data) => BoundaryOk<Map<String, Object?>>(
      (data['addItemToOrder'] as Map?)?.cast<String, Object?>() ?? const {},
    ),
  ),
  variables: <String, Object?>{'variantId': '42', 'quantity': 2},
  context: context,
);

// Every call answers Result<GraphqlResponseEnvelope<T>, AppFailure>:
// Ok carries the decoded envelope, Err the typed failure — never a raw exception.
switch (orderResult) {
  case Ok(:final value):
    print('activeOrder: ${value.data}');
  case Err(:final failure):
    print('order failed: $failure');
}
switch (addItemResult) {
  case Ok(:final value):
    print('addItemToOrder: ${value.data}');
  case Err(:final failure):
    print('addItem failed: $failure');
}

await module.stop();
```

Every call answers `Result<T, AppFailure>`: a transport failure, an HTTP
status, a malformed envelope and a decode mismatch all arrive as typed
failures in an `Err`, never as a raw exception.

### What the client does with your context

- **`VendureChannelInterceptor`** reads the call's `ZfaContext.market` and
  stamps `vendure-token` (resolved per market by
  `VendureConfig.channelTokenResolver`, falling back to `channelToken`),
  `Accept-Language`, `X-Country-Code`, `X-Currency-Code`, `X-Language-Code`
  (the Vendure `LanguageCode` for the market tag), the API-key header and the
  App Check header; it injects `languageCode` / `currencyCode` variables only
  when the document declares them (an explicit caller value wins). The
  endpoint carries the market language as its `languageCode` query parameter.
- **`VendureSessionInterceptor`** replays `Authorization: Bearer <token>` and
  captures Vendure's rotating `vendure-auth-token` response header into the
  `SecureCredentialService`, publishing every change on
  `module.client.session` — a `ZfaSignal<VendureSessionState>` a
  `ZfaEffect`/`ZfaComputed` observes. That replaces a hand-rolled token
  manager.
- **`VendureClient`** is the `GraphqlPort` of the `zuraffa_graphql` runtime:
  `query`, `mutate` and `subscribe` (subscriptions need `wsEndpoint`, which
  makes the module build the WebSocket transport).

### Entities

The Vendure schema's entities, enums and mutation-result unions are Zorphy v3
types under `lib/src/domain/entities/`, exported by
`package:vendure/vendure.dart`. Each decodes at the wire boundary with
`fromWire`, which reports every violation at its exact JSON pointer instead
of throwing a cast error.

## Architecture

```
VendureModule (ZfaModule lifecycle: descriptors → configure → start/stop)
 └─ VendureClient (GraphqlPort)
     ├─ VendureChannelInterceptor   (ZfaContext.market → channel headers/vars)
     ├─ VendureSessionInterceptor   (Bearer in, vendure-auth-token out,
     │                               ZfaSignal<VendureSessionState>,
     │                               SecureCredentialService persistence)
     └─ HTTP transport (package:http) with a typed AppFailure taxonomy
```

- **No static state.** The client, the session and the signal are owned by
  the module instance; `stop()` releases them.
- **The session token rides a response header** (`vendure-auth-token`); the
  interceptor persists it and republishes it, so a guest session becomes an
  authenticated one without any caller bookkeeping.
- **One failure vocabulary.** Transport exceptions, HTTP statuses, GraphQL
  errors and boundary mismatches are normalized to `AppFailure` inside the
  port.

## Development

```sh
dart pub get
dart run build_runner build --delete-conflicting-outputs  # zorphy gen
dart test -j 2
dart analyze
dart format --set-exit-if-changed lib test
```

A bare clone resolves hosted packages from pub.dev — no sibling checkout is
required. To develop against a local `zuraffa_core` checkout, create an
untracked `pubspec_overrides.yaml` beside `pubspec.yaml`:

```yaml
dependency_overrides:
  zuraffa_core:
    path: ../zuraffa_core
```

The file is gitignored (issue #9): committed overrides must never pin a
sibling path, or an isolated `/tmp` clone fails `dart pub get` at step one.

## Regenerating the entity tree

`lib/src/domain/entities/**` is generated — never hand-edit it. Regenerate it
after touching `tool/fixtures/*.graphql` or the codegen slice:

```sh
dart run tool/generate_shop_api.dart
dart run build_runner build --delete-conflicting-outputs
dart run zuraffa_ci:api_summary --write
```

The regenerated golden is verified by `dart run zuraffa_ci:api_summary --check`
(or `test/api_surface_test.dart`) and the diff reviewed before committing: a
naive regeneration has been observed to drop `toWire` entries and an intent
`call` in some zuraffa_ci resolutions (the pinned 1.5.15 here is byte-identical
to `api.txt`), so never commit a regenerated golden unverified.

`tool/fixtures/*.graphql` are hand-curated inputs (never generated; they must
carry a provenance header), and a wrong emission is a codegen misfire to report
upstream, not a local edit.

## License

MIT — see [LICENSE](LICENSE).
