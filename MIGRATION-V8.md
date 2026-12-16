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
| `VendureIntent`, `VendureTransport`, `VendureV8DataSource` | `GraphqlPort` (`query` / `mutate` / `subscribe`) implemented by `VendureClient` |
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

2. Replace `vendure.order.addItemToOrder(...)`-style calls with a document
   through the port (or your generated operation descriptor):

   ```dart
   final result = await module.client.mutate<Map<String, dynamic>>(
     document, variables: variables, context: context, parse: (data) => data,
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

The Zorphy v3 entity vocabulary under `lib/src/domain/entities/` is still
exported from `package:vendure/vendure.dart`: entities decode at the wire
boundary with `fromWire`, and `enum_wire.dart` still normalizes Vendure's
SCREAMING_SNAKE enum values to Dart enum names.

## 4. The remaining acceptance item

Issue #29's second acceptance criterion asks for the Shop API entity layer,
error unions and pre-printed `GraphqlOperation<V, D>` descriptors to be
**generated** by `zuraffa_codegen` over Zorphy v3 and `ZfaMoney`. That is not
delivered here: the published `zuraffa_graphql` 8.0.0-dev.33 generator emits
`$Entity` classes with hand-rolled `fromJson`/`toJson`, not Zorphy v3 boundary
codecs, emits no `GraphqlOperation<V, D>` descriptors at all, and no SDL or
introspection document is committed to this repo to drive it. The existing
entity layer is kept unchanged rather than half-regenerated.

## 5. Evidence

```
$ dart analyze
No issues found!

$ dart test -j 2
00:01 +41: All tests passed!
```
