# vendure — runnable example

A pub.dev-style, self-verifying example for `package:vendure` built from the
repository's `EXAMPLE_PLAN.md`. It exercises every requirement the plan
enumerates (`REQ-01`..`REQ-16`): the v8 runtime (config, module, client,
interceptors, session), the commerce layer (gateway, intents, use cases, auth,
catalog, orders, outbox, store repository), the `testing.dart` harness, and
all 47 generated GraphQL operation descriptors with their union decoders.

The example is **offline and deterministic**: no sockets, no wall clock, no
credentials. Everything runs on `FakeVendureClient` (a scripted
`FakeGraphqlPort` in front of an `InMemoryVendureServer` on a
`ZfaVirtualClock`), except REQ-02..04, which bind an ephemeral loopback
`HttpServer` on `127.0.0.1` to assert real wire behavior (headers, status
codes, malformed bodies, token rotation).

## Setup and run

Requires the Dart SDK the package declares (`^3.13.1`).

```bash
cd example
dart pub get                      # resolves the local path dependency (../)
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart run                          # prints one [PASS]/[WORKAROUND] line per REQ
```

There is no code generation step: the example declares no Zorphy archetypes of
its own, it only consumes the package's generated ones.

`example/pubspec.yaml` is `publish_to: none` and depends on the working copy
through `vendure: { path: ../ }`, never a published version.

## Output contract

- `[PASS] REQ-XX: <title>` for a requirement whose every assertion held.
- `[WORKAROUND arrrrrny/<repo>#N] REQ-XX: <title>` for a requirement that
  passes only because a filed package/generator gap is worked around in the
  example (see Known gaps below). Each such site carries a
  `WORKAROUND(<slug>): <issue> — .workarounds/<slug>/workaround.md` marker.
- Any unexpected assertion throws, the process prints `FAIL: ...` with the
  stack and exits non-zero.
- On success it ends with `Summary: N PASS, M WORKAROUND, K BLOCKED` and
  `ALL CHECKS PASSED` (exit 0).

Current result: `Summary: 9 PASS, 7 WORKAROUND, 0 BLOCKED`.

## Feature × public surface × assertions

| REQ | Feature area | Public surface | What is asserted | Status |
| --- | ------------ | -------------- | ---------------- | ------ |
| REQ-01 | Config, module & money | `VendureConfig`, `vendureLanguageCodeFor`, `VendureModule`, `vendureEntityDescriptors`, `vendureMoneyToZfaMoney`, `zfaMoneyToVendureMinor` | `client` before `start()` throws; descriptors register `Product`/`Order`/`Customer`; idempotent `stop()`; `endpointFor` query param; BCP-47 → `LanguageCode` incl. `zh-Hant`/`zh-Hans`/unknown fallback; minor-unit round-trips over zero, negative, large and multi-exponent values; fractional/blank rejected | PASS |
| REQ-02 | Client & exchange wire | `VendureClient`, `PooledSubscriptionPort`, `VendureRequest`, `VendureGraphqlError`, `VendureResponse`, `VendureOperationKind`, `GraphqlOperation` | Loopback HTTP: valid → `Ok(data)`; GraphQL errors → `Err(code)`; HTTP 500 → `NetworkFailure`; malformed JSON and malformed error lists → typed `Err`, never a throw; value types keep kind/path/extensions/status; pooled port shares upstream, closes once after the last cancel | PASS |
| REQ-03 | Channel & App Check interceptors | `VendureChannelInterceptor`, `VendureAppCheckTokenProvider`, `VendureChannelTokenResolver` | `vendure-token` from the market resolver with default fallback; `Accept-Language`, `X-Country-Code`, `X-Currency-Code`, `X-Language-Code`; App Check header present, omitted when null/empty; `languageCode` query param; `$languageCode`/`$currencyCode` injected only when declared; explicit caller values win | PASS |
| REQ-04 | Session rotation & credentials | `VendureMemoryCredentialProvider`, `VendureSessionExpiredCallback`, `VendureSessionState`, `VendureSessionInterceptor`, `vendureAuthTokenHeader` | Mixed-case `Vendure-Auth-Token` captured, persisted and published on the signal; `Authorization: Bearer` replayed; rotation replaces token and store; 401 → `UnauthenticatedFailure`, expiry callback once, state and store cleared; next guest call carries no stale header | PASS |
| REQ-05 | Commerce gateway & decode helpers | `VendureCommerce`, `defaultCommerceDescriptors`, `VendureCommercePayload`, `VendureCommerceGateway`, `VendurePage`, `pruneNulls`, `decodeConnection`, `vendureErrorTypenames`, `commerceObject`/`List`/`Field`/`FieldList`/`Entity`, `isVendureErrorPayload`, `commerceUnionError`, `commerceUnion`, `VendureAdminRegistry`, `VendureCustomOperations`, `VendureSystem` | Seven descriptors registered, incomplete store refused; one-level `pruneNulls` keeps `false`/`0`/`''`; `decodeConnection` totals and unmodifiable items; every decode helper raises typed `AppFailure`; 26 error typenames and the full code → failure-kind mapping; gateway decoder throws → `Err`, keyed intent sent once, empty subscription typed; registry list/fetch/save wire; custom ops object vs scalar roots; system cache-first/refresh, countries, currency policy, tax regions | WORKAROUND `arrrrny/zuraffa_vendure#94` |
| REQ-06 | Intents & built-in queries | `VendureCommerceIntent`, `VendureCommerceIntentWireCodecs`, `VendureCommerceIntentSemantics`, `vendureIntent`, `vendureCustomIntent`, `vendureIntentFromWire`, `VendureCommerceKind`, `VendureCommerceOperation`, `getCurrenciesQuery`, `getTaxRatesQuery`, `getCustomerOrderHistoryQuery`, `getCustomerAddressesQuery` | 52-entry operation catalog; intent semantics (replay safety, queueability, root/kind/name overrides); lossless wire round-trips through both the generated codec and the codec table; `copyWith`; stable digests; legacy wire rehydrates, bad wires → `StateError`; the four documents compose their fragments and execute | PASS |
| REQ-07 | Use cases, caching & streams | `VendureCommerceUseCase`, `VendureCachedUseCase`, `VendureCommerceStreamUseCase`, `unwrapCommerceResult`, `emptyAsNull`, `checkCommerceOperation`, `watchAsStream` | `onValue` with context; mismatch → `vendure.operation_mismatch`; decoder throws → `Err`; cache hit skips the port, no TTL, intent `refresh` re-fetches, different key misses; store watch emits current then per change, dedups nothing, cancels cleanly; `vendure.empty` → `null` by code | PASS |
| REQ-08 | Auth, customer & policy facades | `VendureAuth`, `decodeCurrentUserUnion`, `decodeUnionSuccess`, `VendureAuthSession`, `VendureCustomer`, `VendureCurrencyPolicy`, `VendureTaxRegion` | Union decoders on success, `InvalidCredentialsError`, `NotVerifiedError`, malformed; session rotate/clear/change stream; login/authenticate cache + rotate; every bool mutation's variables and error branch; logout keeps/clears session per `Ok`; guest upgrade; customer cache-first/guest null, profile update writes store, address CRUD; EUR policy and disabled tax region | WORKAROUND `arrrrny/zuraffa_vendure#96` |
| REQ-09 | Catalog, orders, outbox & repository | `VendureCatalog`, `VendureOrder`, `VendureOrderOutcome`, `VendureApplied`/`VendureQueued`/`VendureRejected`, `QueuedOrderMutation`, `VendureOrderOutbox`, `buildVendureOrderOutbox`, `VendureStoreRepository` | Pagination options pruned; by-id cache-first/refresh; slug read stored, missing → `vendure.not_found`; search mapped; order reads incl. empty cart → `null`; applied writes store, error unions → `Rejected`, offline → `Queued` (keyed and auto ids), `queueWhenOffline: false` → `Rejected`; three offline failures open the breaker, drain fails fast, virtual-clock reset drains idempotently; `QueuedOrderMutation` wire/copyWith/patch round-trips; standalone outbox enqueue/drain/backoff/unknown op; repository put/evict/watch/read-through/singleton | WORKAROUND `arrrrny/zuraffa_vendure#95` |
| REQ-10 | Testing harness | `FakeGraphqlCall`, `FakeGraphqlPort`, `rootFieldOf`, `FakeVendureClient`, `InMemoryVendureServer`, `VendureFixtures` | `rootFieldOf` on comments, variables, aliases, fragments, whitespace; spread-led set → `null`; server seed/get/clear/calls and token gate; port script FIFO, failure script, `clearScript`, offline, handler fallback/throw, boundary violation vs cast crash, one-event subscribe, latency on the virtual clock, token per request; every fixture decodes and round-trips; client knobs, clock epoch, offline/online, `requireToken`/`rotateToken`/`expireToken`, outbox storage | PASS |
| REQ-11 | Catalog, collections, facets & search ops | `getProducts`/`getProductById`/`getProductBySlug`/`getCollections`/`getFacet`/`getFacets`/`searchCatalog` operations + documents, APQ hashes, variables, data | All 7 descriptors (document, declared name, hash, JSON-encodable variables, valid/invalid decode); `SearchResultPrice` both branches, unknown member, wrapper codec; 15 entity round-trips; enums; null asset probes; live execute of products and search | PASS |
| REQ-12 | Cart & order-line ops | `getActiveOrder`, `getOrderByCode`, `getNextOrderStates`, `addItemToOrder`, `adjustOrderLine`, `removeOrderLine`, `removeAllOrderLines`, `applyCouponCode`, `removeCouponCode` | All 9 descriptors; `ActiveOrderResult`, `UpdateOrderItemsResult` (all 4 errors with fields), `RemoveOrderItemsResult`, `ApplyCouponCodeResult` (3 coupon errors) on success/error/unknown; order companions; live cart flow | WORKAROUND `arrrrny/zuraffa_codegen#1983` |
| REQ-13 | Checkout, shipping & payment ops | `setCustomerForOrder`, `setOrderShippingAddress`, `setOrderBillingAddress`, `getShippingMethods`, `setOrderShippingMethod`, `getPaymentMethods`, `addPaymentToOrder`, `transitionOrderToState` | All 8 descriptors; four union decoders over every member incl. `OrderStateTransitionError.{fromState,toState,transitionError}`; payment/shipping/fulfillment/refund round-trips; live shipping + transition; entity wire refused where the DTO needs quote fields | WORKAROUND `arrrrny/zuraffa_codegen#1983` |
| REQ-14 | Customer auth & verification ops | `authenticate`, `login`, `logout`, `getCurrentUser`, `registerCustomerAccount`, `verifyCustomerAccount`, `refreshCustomerVerification`, `requestPasswordReset`, `resetPassword` | All 9 descriptors; seven auth union decoders over every success and error member with exact `errorCode`/`message`/`validationErrorMessage`; auth companions; dynamic `AuthenticationInput`; live login + current user | WORKAROUND `arrrrny/zuraffa_codegen#1983` |
| REQ-15 | Customer profile & address ops | `getActiveCustomer`, `updateCustomer`, `updateCustomerPassword`, `requestUpdateCustomerEmailAddress`, `updateCustomerEmailAddress`, `createCustomerAddress`, `updateCustomerAddress`, `deleteCustomerAddress` | All 8 descriptors; three email/password union decoders over every member; address inputs encode nullable fields cleanly; `DeletionResult`; live delete through the DTO | WORKAROUND `arrrrny/zuraffa_codegen#1983` |
| REQ-16 | Channels, countries & URL endpoints | `getActiveChannel`, `getChannelList`, `getAvailableCountries`, `getAllUrlEndpoints`, `getUrlEndpoint`, `updateUrlEndpoint` | All 6 descriptors; all 9 `CustomFieldConfig` variants decode distinctly, unknown member; 35 schema/config round-trips incl. `Channel`, `Country`, `TaxRate`, `UrlEndpoint`; operator inputs; nested zone/member translation path; live channels/countries/endpoints; admin `Channel` wire refused for the shop document | PASS |

## Known gaps & workarounds

Every gap below was hit by this example, filed against its owning repository,
and tracked in the repo's `.workarounds/<slug>/workaround.md`. The example
carries a full `WORKAROUND(<slug>)` marker at every site and a **drift probe**
asserting today's behavior, so it fails loudly once the fix lands and the
marker is still present. Nothing under `lib/` was changed to make it pass.

| Issue | Owning repo | Gap | Example workaround |
| ----- | ----------- | --- | ------------------ |
| [`arrrrny/zuraffa_vendure#94`](https://github.com/arrrrny/zuraffa_vendure/issues/94) | `arrrrny/zuraffa_vendure` | `getTaxRatesQuery` selects `TaxRate.rate`; the schema field is `value`, so a real server rejects the query and the decoded rate is always `0`. | Seeds `value` (the schema/decoder key) and probes the shipped document for `rate`. `.workarounds/tax-rates-query-rate-field/` |
| [`arrrrny/zuraffa_vendure#95`](https://github.com/arrrrny/zuraffa_vendure/issues/95) | `arrrrny/zuraffa_vendure` | `VendureCatalog.productById(id, refresh: true)` drops `refresh`; the cached entity is served. | Drives refresh through `getProductById` with the flag on the intent; probes the convenience method. `.workarounds/catalog-product-by-id-refresh/` |
| [`arrrrny/zuraffa_vendure#96`](https://github.com/arrrrny/zuraffa_vendure/issues/96) | `arrrrny/zuraffa_vendure` | `logout` and `deleteCustomerAddress` decoders compare the `{success}` envelope to `true`, so both return `Ok(false)` on every success. | Seeds the real envelope and asserts today's `false` with a drift probe. `.workarounds/bool-decode-of-object-envelope/` |
| [`arrrrny/zuraffa_codegen#1983`](https://github.com/arrrrny/zuraffa_codegen/issues/1983) | `arrrrny/zuraffa_codegen` | Union-rooted mutation `*Data` DTOs type the root as `Object`/`Object?`: the typed `*Result` decoder is not wired in and `<X>DataMockData.single()` throws. | Hand-composes the wire as a server answers it, applies the typed decoder explicitly, probes the mock. `.workarounds/union-root-data-object-mock/` |
| [`arrrrny/zuraffa_codegen#1983`](https://github.com/arrrrny/zuraffa_codegen/issues/1983) (second trigger) | `arrrrny/zuraffa_codegen` | Non-nullable `JSON` scalars map to `Object` and the mock emitter refuses them (`PaymentInput.metadata`, `HistoryEntry.data`). | Builds those inputs from trusted constructors with a JSON literal; probes the mocks. `.workarounds/json-scalar-object-mock/` |

## Layout

```text
example/
├── bin/vendure_example.dart     # runner: one runReq per requirement, summary, exit code
├── bin/src/req_helpers.dart     # expect*/unwrap* helpers, structural equality, shared constants
├── bin/src/reqs_runtime.dart    # REQ-01..04 (loopback HTTP server, module, interceptors, session)
├── bin/src/req_commerce.dart    # REQ-05..09 (gateway, intents, use cases, auth, orders/outbox)
├── bin/src/req_testing.dart     # REQ-10 (the testing.dart harness)
├── bin/src/req_domain_ops.dart  # REQ-11..16 (checkOp over the 47 generated descriptors, unions)
├── analysis_options.yaml
├── pubspec.yaml                 # publish_to: none, vendure via path: ../
└── pubspec.lock
```
