# Migrating to the v8 runtime surface

This receipt covers the runtime half of
[arrrrny/zuraffa_vendure#29](https://github.com/arrrrny/zuraffa_vendure/issues/29):
the static facade and the duplicated v8 kernel are gone, replaced by an
instance-scoped client on `zuraffa_core` + `zuraffa_graphql`.

## 1. What changed

| Before | After |
|---|---|
| `Vendure.initialize…` + `static Vendure? _instance` + static setters | `VendureModule(config: …)` → `module.start(context)` → `module.client` |
| `VendureContext`, `VendureExecutionContext`, `VendureCancellationToken`, `VendureDeadline` | `ZfaContext` / `CancellationToken` / `ZfaMarketContext` from `zuraffa_core` |
| `VendureFailure`, `VendureOutcome`, `VendureResult`, `VendureWireResult` | `AppFailure` / `Result<T, AppFailure>` |
| `VendureIntent`, `VendureTransport`, `VendureV8DataSource` | `GraphqlPort` (`execute` / `subscribe` over a `GraphqlOperation`) implemented by `VendureClient` |
| `VendureRetryPolicy`, `VendureClock` | the kernel's retry/clock seams (`zuraffa_core`) |
| `TokenManager`, `sessionEnded` callbacks | `VendureSessionInterceptor` + `ZfaSignal<VendureSessionState>` + `SecureCredentialService` |
| `Vendure.instance` singleton | one `VendureClient` per `VendureModule` instance, no static state |
| direct `graphql_plus`, `json_annotation` | removed (the transport is `GraphqlPort`; enums are plain Dart enums) |

The ZikZak-specific scraper/listing projections (`CanonicalScraperConfigBundle`,
`NormalizedListing`, `SellerKey`, `SellerScopedFixture`) were removed from this
generic commerce SDK; they belong to the consumer.

## 2. Consumer migration

1. Build one module per channel/profile instead of initializing a singleton:

   ```dart
   final module = VendureModule(config: config, credentialStore: credentials);
   final context = ZfaContext.root(market: marketContext);
   await module.start(context);
   ```

   The module owns the app-level session its interceptor bridges to the wire:
   hand it to a facade that needs it (or rotate/clear it directly) and every
   request it drives carries the live token:

   ```dart
   final commerce = VendureCommerce.create(port: module.client, session: module.authSession);
   ```

2. Replace `vendure.order.addItemToOrder(...)`-style calls with a document
   through the port (or your generated operation descriptor):

   ```dart
   final result = await module.client.execute(
     GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
       document: document,
       kind: GraphqlOperationKind.mutation,
       decodeData: (data) => BoundaryOk(data),
     ),
     variables: variables,
     context: context,
   );
   ```

3. Replace `Vendure.setLanguageCode` / `setChannelToken` / `setApiKey` with a
   new `ZfaMarketContext` on the call's `ZfaContext`, or a new `VendureConfig`
   for the channel-level values. Nothing is mutated globally.

4. Replace token-manager calls with the signal and the store:

   ```dart
   module.client.session.value;          // VendureSessionState
   await module.client.restoreSession();  // load the persisted token
   await module.client.clearSession();    // logout
   ```

5. Release the client with `await module.stop()` instead of `Vendure.destroy()`.

## 3. What did not change

The Zorphy v3 entity vocabulary under `lib/src/domain/entities/types/` is still
exported from `package:vendure/vendure.dart`: entities still decode at the wire
boundary with `fromWire`. What changed is the mapping below it — the enums now
carry the exact Vendure wire names as members (`CurrencyCode.USD`,
`OrderType.Regular`, `ErrorCode.ALREADY_LOGGED_IN_ERROR`) with `fromWire` /
`toWire` on the enum itself, so the hand-rolled `enum_wire.dart` normalization
layer is gone.

## 4. The remaining acceptance item

Issue #29's second acceptance criterion asks for the Shop API entity layer,
error unions and pre-printed `GraphqlOperation<V, D>` descriptors to be
**generated** by `zuraffa_codegen` over Zorphy v3.

The entity and error-union half is delivered: `lib/src/domain/entities/types/`
is generated from the committed Shop API SDL
(`tool/fixtures/vendure-shop-api.graphql`) by `tool/generate_shop_api.dart`
(zuraffa_codegen's GraphQL slice generator), as Zorphy v3 archetypes with
Vendure's numeric `Money` scalar mapped to `double` and `fromWire` boundary
codecs. `ZfaMoney` cannot model this wire: Vendure sends a bare number and the
currency is the channel's, never in the payload.

The SDL fixture is zuraffa_codegen's test fixture with ten members backported
from this repo's schema manifest. Reduced coverage remains for three error
typenames the v8 runtime handles by name (`CustomerNotVerifiedError`,
`OrderInterceptorError`, `OrderTaxModeError`): they have no union variant in
the fixture.

The descriptor half is still blocked upstream on `zuraffa_codegen`'s operation
emitter, measured at 8.0.0-dev.44 (and still present on master): the printed
document constant is emitted as a non-raw Dart string, so `$variable`
interpolates and every operation with variables fails to compile
(`undefined_identifier`), and `__typename` is emitted as a data-class field
which zorphy turns into invalid private named parameters
(zuraffa_codegen#866 and #867). No
`GraphqlOperation<V, D>` descriptors are generated here until those are fixed;
the generated operation files are not committed.

## 5. Evidence

```
$ dart analyze lib/src/domain/entities/types
No issues found!

$ dart test -j 2 test/entity_enum_wire_test.dart test/api_surface_test.dart
00:09 +6: All tests passed!
```

The full suite is green on the current `zuraffa_graphql 8.0.0-dev.45`:
`dart test -j 2` → `+94: All tests passed!`. The v8 runtime was originally
written against 8.0.0-dev.33, whose `GraphqlPort` took raw documents; the
`execute` / `subscribe` alignment landed with
[arrrrny/zuraffa_vendure#35](https://github.com/arrrrny/zuraffa_vendure/issues/35).
