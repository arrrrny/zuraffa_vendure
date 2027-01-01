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
import 'package:vendure/vendure.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

final module = VendureModule(
  config: const VendureConfig(
    endpoint: 'https://shop.example.com/shop-api',
    channelToken: 'channel-eu',
    // apiKey, apiKeyHeaderKey, appCheckTokenProvider, wsEndpoint, timeout…
  ),
  credentialStore: mySecureCredentialService, // Keychain / Keystore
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

final order = await module.client.query<Map<String, dynamic>?>(
  r'query ActiveOrder($languageCode: LanguageCode) {'
  ' activeOrder { id currencyCode } }',
  context: context,
  parse: (data) => data['activeOrder'] as Map<String, dynamic>?,
);

await module.client.mutate<Map<String, dynamic>>(
  r'mutation AddItem($variantId: ID!, $quantity: Int!) {'
  ' addItemToOrder(productVariantId: $variantId, quantity: $quantity) {'
  '  ... on Order { id } } }',
  variables: <String, dynamic>{'variantId': '42', 'quantity': 2},
  context: context,
  parse: (data) => data,
);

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

Regenerate the Zorphy entity tree with the repo's own tooling, in this order:

```sh
dart run tool/generate_shop_api.dart                   # SDL in, entity files out
dart run build_runner build --delete-conflicting-outputs  # zorphy parts
tool/extract_api.dart > api.txt                        # api golden
```

`tool/fixtures/*.graphql` are hand-curated inputs, never generated; each keeps
its provenance header. Never edit `lib/src/domain/entities/**` by hand — it is
generator output. If a regenerated tree differs beyond formatting, the generator
misfired: report it upstream rather than patching generated files.

## License

MIT — see [LICENSE](LICENSE).
