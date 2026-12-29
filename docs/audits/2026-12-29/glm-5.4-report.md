# Zuraffa Vendure (v8) Oracle Audit — `arrrrny/zuraffa_vendure` @ `7f0dc94`

**Scope**: 343 hand-written `lib/` files (~24K LOC), 23 test files (~4.5K LOC), `tool/`, `scripts/`, `.github/`, `specs/`, the example proof runner, and the 272 generated `.zorphy.dart` parts (622K LOC) sampled on every critical path. Your local checkout is 11 commits behind; the audit ran on the `origin/master` tip in a scratch clone `/tmp/vendure-oracle` (tree clean, probe removed).
**Verified against**: `zuraffa_core@8.0.0-dev.70`, `zuraffa_graphql@8.0.0-dev.70`, `zorphy_annotation@3.11.8`, `zuraffa_codegen@8.0.0-dev.65`, `http@1.7.0`, Dart 3.14.0, `tool/fixtures/vendure-shop-api.graphql` (3043 lines) + admin slice.
**Excluded open issues**: #106 (codegen pin), #100 (PR #98 follow-up), #74 (file-size epic). Fixed-at-tip and not re-reported: #63, #94, #95, #96.

**Validation run (Phase 2b)**: `dart analyze --fatal-infos` → 0 issues; `dart format --set-exit-if-changed .` → 647 files, 0 changed; `dart run zuraffa_ci:api_summary --check` → exit 0; `dart test -j 2 --timeout 300s` → **187/187 pass**. Last completed `CI` on master: **success `7f0dc94e` 2026-12-29T06:08Z**. Last completed `Mutation gate`: **failure `ca855539` 2026-12-29T04:33Z — and every scheduled run since Dec 22 (8 nights)**. `dart pub outdated`: `zuraffa_mutation_gate` 0.19.0 → 0.20.1 resolvable (held). Nine additional scratch probes executed against the real code; results quoted per finding.

## 1. SWOT

### Strengths (each with proof)
- **Typed failure discipline end to end**: every layer answers `Result<T, AppFailure>`; the gateway wraps decoders with `on Object` (`vendure_commerce_gateway.dart:109-122`); kernel `ZfaUseCase.call`/`ZfaPipeline.run` catch `AppFailure`. Tests K1–K21, S1–S16, C3–C11 pin it.
- **Instance-scoped, static-free runtime** (`VendureModule`/`VendureClient`); M5 "two modules are isolated instances", K12 "two clients keep separate sessions".
- **Session rotation + expiry with a fenced observer** (`vendure_session_interceptor.dart:122-178`); S13 "a guest 401 does not notify", S16 "concurrent 401s notify once".
- **Per-request market/channel context, nothing stored** (`vendure_channel_interceptor.dart`); C6/C10; BCP-47→`LanguageCode` mapping has its own suite.
- **Subscription pooling per connection key** with conflict refusal and isolated teardown (`vendure_client.dart:149-256, 578-648`); M9/M10, "dispose closes every port even when a close throws".
- **Kernel seams reused, not re-implemented**: idempotency, flight recorder, outbox (`gateway:125-143`, `vendure_order_outbox.dart`); "a keyed mutation is not sent twice", "a failed drain stamps the retry instant one backoff ahead".
- **Generated vocabulary from a committed SDL** with provenance headers (`tool/generate_shop_api.dart`); "documents are pre-printed literals, never interpolated"; `api.txt` golden green.
- **Zero-network deterministic harness** — 187 tests in ~100s, no sockets, virtual clock.
- **Honest null-vs-absent boundary** (`_decodeNullable*`: absent key = boundary violation, explicit null = `vendure.empty`).
- **Exact money bridge** (`vendure_money.dart`) refusing fractional minor units.

### Design weaknesses (the patterns the findings instantiate)
- **W1 — No conformance gate between document, schema and decoder.** `VendureFixtures` is documented as "exactly what the entity's own `fromWire` accepts" (`vendure_fixtures.dart:12-17`): tests prove decoders accept their own mock output, never what the document's selection yields. This single mask produced #63, #94, #96 and today's N2/N3.
- **W2 — Session split-brain.** Two token holders; the public one (`VendureAuthSession`) is unwired (N4/N5).
- **W3 — Lean selections mapped onto full-schema entities via `fromTrusted` shells.** `cartOrderFromWire` hardcodes `LanguageCode.en`, `''`, `0`, `_epoch` for unselected fields (`vendure_order_mapping.dart:118-121, 171, 189, 197`): the entity claims "0 price change", "English". No sentinel for "not asked".
- **W4 — Public-surface bloat.** `exports.dart` exports every merged-schema type (428 descriptors, 622K generated LOC, 95% of the package) including admin plugin types (`Parser`, `Http*`, `UrlCleaner`) through `package:vendure/vendure.dart`; `api_surface_test` takes ~45s × 12 because of it.
- **W5 — The mutation gate is detached from tracking**: 8 red nights, no issue, no pool lock.
- **W6 — Coverage floor 57.81%** on hand-written `lib/` (commerce 80%); quote use cases, `watch*`, `evict`, admin registry barely covered.
- **W7 — String heuristics over GraphQL syntax**: `contains(r'$languageCode')`, the `rootFieldOf` hand tokenizer, `_directFields` regex in tests.
- **W8 — The only spec is a phantom** (v7 facade, see N13).

### Opportunities
- A document↔schema↔decoder conformance gate (N12) — the codegen's `SdlParser`/`GraphqlDocumentParser` are already dev deps and expose `GraphqlInlineFragmentNode`.
- Upstream that validation into `zuraffa_codegen` so every fleet GraphQL package inherits it (cross-repo issue).
- Split the barrel: `vendure/shop.dart` vs `vendure/admin.dart`; shrink `api_surface_test`.
- Route mutation-gate failures through the pool's `externalize` → `locked` so a red night mints an issue.
- Use the generated selection DTOs (`GetProductsDataProductsItems…`) as list/summary types instead of shelled full entities.

### Threats
- Vendure schema drift: `PasswordValidationFailedError` was renamed upstream and nothing failed — the SDL fixture has no version pin.
- Every consumer importing `zuraffa_graphql` beside `v8.dart` already hits `ambiguous_import` (N9); the fix is a breaking rename on a published dev line.
- `zuraffa_graphql: ^8.0.0-dev.70` under a "Pinned exactly" comment silently adopts dev.71+ (prerelease carets allow same-`8.0.0` prereleases).
- The offline queue replaying deterministic server failures (N6/N7) erodes trust in the queue.

## 2. Verified, high-confidence NEW gaps

**N1. A malformed GraphQL envelope escapes `VendureClient.execute` as a raw `TypeError` through every layer.** — High. **Proven** (3 probes: `_TypeError: type 'String' is not a subtype of type 'List<dynamic>?'` ×2, `type 'int' is not a subtype of type 'String?'`).
- `lib/src/v8/vendure_client.dart:490-504` (`envelope['errors'] as List?`, `(error['path'] as List?)`), `:408` (`return _read(response)` outside the `try`), `:296-300`/`:346-359` (`_failureFor` outside the `try` in `_decode`); `lib/src/v8/vendure_exchange.dart:70` (`extensions['code'] as String?`). Kernel: `zuraffa_core …/pipeline/zfa_middleware.dart:33-38` and `…/usecase/zfa_usecase.dart:71-79` catch only abort/`AppFailure`.
- Scenario: any 200 answer with `{"errors":"…"}`, a string `path`, or a numeric `extensions.code` (proxy, non-Vendure backend) → raw `TypeError` to the UI, contradicting three documented guarantees.
- Mask: K6/K7/K8 cover non-JSON, parse `Exception`, well-formed errors — no malformed-shape test.
- Fix: `is List`/`is Map`/`is String` guards → `AppFailure.boundaryViolation(code: 'vendure.boundary')`; `_read` inside the `try`; 3 probe shapes as regression tests.

**N2. `resetPassword` can never succeed against a real server.** — High. **Proven** (probe: `Ok(false)` on a `CurrentUser` success) + schema: `PasswordValidationFailedError` has **0 matches** in shop and admin SDL; `ResetPasswordResult = CurrentUser | NativeAuthStrategyError | NotVerifiedError | PasswordResetTokenExpiredError | PasswordResetTokenInvalidError | PasswordValidationError` (`shop-api.graphql:88`).
- `customer_auth_documents.dart:202-247` (spread `... on PasswordValidationFailedError` at 225-229 → GraphQL validation rejects the whole document; no `__typename` on `CurrentUser`); `vendure_auth.dart:93-103` (decoder returns true only for `'PasswordReset' | 'Success'`).
- Mask: `commerce_domains_test.dart:30` seeds the fake with a `{success:true}` shape the document never selects.
- Fix: document spreads `PasswordValidationError`; decoder: success ⇔ `!isVendureErrorPayload`. Tests for both halves.

**N3. `getShippingMethods`/`getPaymentMethods` decode `*Quote` answers with the full `ShippingMethod`/`PaymentMethod` decoders → guaranteed `BoundaryErr`.** — High. **Proven** (probe: 7 violations `/calculator /checker /createdAt /fulfillmentHandlerCode /languageCode /translations /updatedAt`). Schema `:1222,1224` (`[PaymentMethodQuote!]!`, `[ShippingMethodQuote!]!`).
- `vendure_order.dart:63-80, 386`; documents `order_operations.dart:157-169`, `storefront_reference_documents.dart:142-154` (both select exactly the quote fields).
- Mask: **no test invokes either use case**; `example/bin/src/req_commerce.dart:2297-2321` seeds `ShippingMethodMockData.single().toWire()` — a full entity the server never returns here.
- Fix: return `List<ShippingMethodQuote>`/`List<PaymentMethodQuote>` via the existing generated quote entities; fix the example seed.

**N4. `VendureAuthSession` is unwired: `renewToken` rotations never reach a request, `logoutAndClear` clears a session nothing sends.** — High. **Proven** (probe: `authorization headers=[null]` after `session.rotate('rotated-token')`).
- `vendure_auth_session.dart:11-43` (doc promises "a transport re-reads it before each request"); `vendure_auth.dart:278-289, 266-276`; grep: no production reader outside `/testing/`. Real transport token: `vendure_session_interceptor.dart:51-144`.
- Mask: `fake_vendure_client.dart:37-41` (`tokenProvider: () => session.token`) wires the fake; `commerce_test.dart:381` checks only `client.session.token`.
- Fix (one PR): optional `authSession` on `VendureSessionInterceptor` (read its token first; `capture`→`rotate`; `clear/_expireSession`→`clear`); `VendureModule` mints/exposes `authSession`; `VendureCommerce.create(session: module.authSession)`.

**N5. `logoutAndClear` leaves the `current-user`, `active-customer` and `active-order` singleton slots populated.** — High. **Proven** (probe: previous `CurrentUser` returned, `me` called once).
- `vendure_auth.dart:266-276` (doc: "forgets the cached current user"; only `session.clear()`), `vendure_store_repository.dart:36-45`, keys at `vendure_customer.dart:146-149`, `vendure_order.dart:146`.
- Mask: no test reads any cache after logout.
- Fix: `VendureAuth` takes `customerStore`/`orderStore`; evict the three keys on successful logout; tests assert `Ok(null)` + a second network call.

**N6. `drainOutbox` retires a queued mutation the server answered with an error-union branch — the edit is silently dropped.** — High. **Proven** (probe: `Ok(1)`, pending 0 for an `INSUFFICIENT_STOCK_ERROR` answer).
- `vendure_order.dart:283-308` (`decode: (payload) => payload`), `vendure_order_outbox.dart:153-178` (retire on `Ok`).
- Mask: `commerce_test.dart:445` drains against a successful `orderWire()`.
- Fix: run `commerceUnion` on `effectiveRootField`; retire rejected entries but report them via an `onRejected(intent, failure)` callback (never counted as pushed).

**N7. Every `NetworkFailure` is treated as "offline", and HTTP 5xx maps to `AppFailure.network` — a deterministic server 500 is queued and replayed.** — High. **Proven** (probe: `VendureQueued<Order>` on HTTP 500).
- `vendure_order.dart:320-331`; `vendure_client.dart:550-556`; `NetworkFailure.statusCode` is a nullable field (`zuraffa_core app_failure.zorphy.dart:774-790`).
- Fix: queue only when `statusCode == null` (connection-level) or `Timeout`/`RateLimit`; test: 500 → `VendureRejected`, `goOffline()` still queues.

**N8. Nightly Mutation gate red 8 nights running on one survivor; no tracking issue.** — High (gate). Runs `ca855539, e3a08e8d, 9ff43151, cc362e28, e0fa0ced, f580f8d1, 760b4648, b6a9680a`: `vendure_store_repository.dart:144 removeVoidCall1` (`_singletonKeys.add(key)` in `refreshThroughSingleton`).
- Mask: `commerce_test.dart:717/761` never exercise refresh-singleton → `put` → retarget.
- Fix: a test under `test/v8/commerce/` (the gate's scope): refresh-singleton, then `put(other)`, assert `cached(key) == other`.

**N9. `package:vendure/v8.dart` exports a `GraphqlOperation<V,D>` that collides with `zuraffa_graphql`'s `GraphqlOperation<TVariables,TData>`.** — High (DX). The repo's own test must `hide GraphqlOperation` (`vendure_client_test.dart:6`); the `lib/vendure.dart:16-22` doc example cannot compile without it.
- `vendure_commerce_intent.dart:168` (declaration), `lib/v8.dart:35` (export), `vendure_custom_operations.dart:24-45`.
- Fix: rename to `VendureGraphqlOperation`; regen `api.txt`; update example/tests.

**N10. `registerDescriptors` claims "every generated Vendure entity descriptor" but registers 51 of 60.** — Medium. Missing: `ChannelConfig, ChannelSeller, Node, Parser, ProductUrlTemplate, SellerTranslation, UrlEndpoint, UrlEndpointVersion, UrlTemplate` (admin slice). `vendure_module.dart:18-19, 150-210`; mask: M4 compares a hand-copied `_expectedTypeNames` (`vendure_module_test.dart:159-171`). No consumer today → Medium. Fix: register all 60; M4 asserts the generated set.

**N11. `variablesFor` injects variables by substring (`contains(r'$languageCode')`) and sends `currencyCode: ''` unguarded.** — Medium. `vendure_channel_interceptor.dart:88-95`; `$languageCodes` matches; its own doc says an undeclared variable errors on strict servers. Mask: C3/C4 test exact names only. Fix: `RegExp(r'\$languageCode(?![A-Za-z0-9_])')` + `.isNotEmpty` guard.

**N12. No schema-conformance gate for hand-written documents.** — Medium (root cause of N2/N3/#63/#94/#96). Cart/summary/history/currency/tax documents bypass codegen entirely (`tool/generate_shop_api.dart:46-94`). Fix: `test/v8/commerce/document_schema_conformance_test.dart` over the merged schema via `zuraffa_codegen/src/graphql/sdl/sdl_parser.dart` + `document/graphql_document.dart` (`GraphqlInlineFragmentNode` at line 158): (a) every spread type exists, (b) every spread is possible on its parent union, (c) `rootField → entity` table asserting required wire keys ⊆ selection.

**N13. The only spec is a phantom.** — Medium. `specs/001/spec.md:9-16` "Status: Implemented" yet FR-002/005/007 describe `Vendure.instance`, static `initialize*`, `VendureDatasourcePort`, `getIt`; `contracts/facade.md:3` names `lib/vendure.dart` as source of truth for symbols it no longer has; `entity-manifest.json` has no reader. Same v7 residue: `.zfa.json` (`package:zuraffa/mock.dart`, not a dependency); `scripts/local_ci.sh` pins `zuraffa_ci ^1.4.0` vs pubspec `^1.5.8`. Fix (one chore): mark 001 superseded → `MIGRATION-V8.md`/README; delete `.zfa.json`; align the pin.

**N15. Harness false-pass: `InMemoryVendureServer` answers `{root: null}` for an unseeded root, which `_decodeNullable*` reads as a legitimate "empty".** — Medium. `in_memory_vendure_server.dart:47-52` vs the port's `vendure.fake_unscripted`. Fix: unseeded → throw `AppFailure.notFound(code: 'vendure.fake_unscripted')`; add `seedNull(root)`.

**N14a. commerce hygiene chore** — Low: `logoutAndClear` takes context positionally (every sibling named); `_decodeNullable` duplicated (`vendure_order.dart:353`, `vendure_customer.dart:225`); `_Wire` duplicated with drifting members (`vendure_catalog_mapping.dart:130`, `vendure_order_mapping.dart:302`); `decodeConnection` silently `totalItems = items.length`; `VendureTaxRegion.value` silently `0`; nullable root fields (`removeCouponCode: Order`, `transitionOrderToState`, `requestPasswordReset`) decoded as required objects → `vendure.boundary` instead of `vendure.empty`.

**N14b. config/deps chore** — Low: "Pinned exactly" comment beside a caret (`pubspec.yaml:17-27`); `defaultLanguageCode` is a raw `String?` fed a BCP-47 *tag* mapper; `subscriptionConnectionParams()` doc claims single-port wiring nothing provides; `vendureErrorTypenames` lists 3 types absent from the schema; held upgrade `zuraffa_mutation_gate` 0.19.0→0.20.1 (fleet bump rule).

**X1 (cross-repo, `arrrrny/zuraffa_codegen`).** `GraphqlSliceGenerator` emitted `ResetPasswordData` carrying an unknown inline-fragment type verbatim (`reset_password_operation.dart:21`) — no `KnownTypeNames`/`PossibleTypeSpreads` validation against the schema it was handed. Unlocks a generator-level gate for every fleet GraphQL package.

## 3. Not verified
`WsGraphqlTransport` stream-error semantics (`_firstEvent.toList()` raw-error path); `ZfaSyncOutbox` retry ceiling (no `maxAttempts` found by grep); `UpdateUrlEndpointInput.toWire` null-safety (#63 class); generated `fromWire` on absent nullable keys; `order_fragments.dart` (473 LOC) unread; example runner not executed; `tool/check_coverage*.dart`, `README.md` body, `specs/001/research.md` grep-only; generated parts sampled (`shipping_method`, `reset_password_operation`, descriptors).

## 4. Disproved
D1 `orderByCode` hijacks the active-order slot — it is an uncached use case with no `onValue` (`vendure_order.dart:58-62`). D2 root collections/facets fail on nullable `parentId`/`code` — schema: `ID!`/`String!` (`:215`, `:272`). D3 `login` spreads `NativeAuthStrategyError` outside its union — `login: NativeAuthenticationResult!` includes it (`:637`, `:76`). D4 `logout { success }` invalid — `logout: Success!` (`:639`). D5 stray `types/analysis_options.yaml` — intentional (#32). D6 scraper entities are accidental — intentional admin plugin SDL (`generate_shop_api.dart:96-102`). D7 `checkCommerceOperation`'s throw escapes — `ZfaUseCase.call` catches `AppFailure`. D8 #95 refresh drop — fixed at tip (`vendure_catalog.dart:197-208`). D9 #96 — fixed for logout/deleteAddress; same class survives in N2. D10 #94 — fixed (`value` selected).

## 5. Refutation ledger (abridged)
H1 5xx→network→queued **VERIFIED**(N7) · H3 cancellation leak **DROPPED** (Future.any attaches handlers) · H8 raw escape **VERIFIED**(N1) · H11 `ZfaSignal(owner,initial)` **VERIFIED OK** · H12 substring heuristic **VERIFIED**(N11) · H15 `GraphqlOperation` ctor fields **VERIFIED OK** · H16 use-after-dispose reopens pool **DROPPED**(Low; stale-ref only) · H25 descriptor registry **VERIFIED**(N10) · H27 slot hijack **DISPROVED**(D1) · H32 stream error → **UNVERIFIABLE** (transport unread) · H46 **VERIFIED**(N7) · H47 **VERIFIED**(N6) · H54 name collision **VERIFIED**(N9) · H55 **VERIFIED**(N5) · H56 **VERIFIED**(N4) · H65/H66 nullable `parentId`/`code` **DISPROVED** · H69 **VERIFIED**(N2) · H72/D3/D4 **DISPROVED** · H74/H75 quote vs entity **VERIFIED**(N3) · stray yaml/`.zfa.json` **VERIFIED**(N13/N14b) · mutation survivor **VERIFIED**(N8).

---
Next: `/oracle-create-issue` for N1–N15 + X1 (17 issues; re-listing open issues immediately before creating, `bulk-create-issues --dedup --dry-run` first). Scratch clone to remove at the end: `/tmp/vendure-oracle`.
