# vendure v8 architecture audit — SWOT, gaps and filed issues

Audited `lib/src/v8/` (41 files, 10,877 LOC), the generated `lib/src/domain/` vocabulary (571 files), `example/` (6 files, 6,534 LOC), tests, tooling and docs at `7f0dc94` (local checkout was fast-forwarded mid-audit; see Disproved). Verified against `zuraffa_core@8.0.0-dev.70`, `zuraffa_graphql@8.0.0-dev.70`, `zuraffa_codegen@8.0.0-dev.65`, `zorphy_annotation@3.11.8`. Excluded open issues #106, #100, #74. Working tree clean; nothing tracked was edited.

## Validation run

- `dart analyze --fatal-infos` and `dart format --output=none --set-exit-if-changed`: clean. Last completed CI on `7f0dc94`: success.
- `dart test -j 2`: **187 passed, 0 failed**.
- `cd example && dart run`: **exit 1 at REQ-05** — `Drift probe (#94): the shipped document selects \`rate\`` (`example/bin/src/req_commerce.dart:793`). Base-red.
- Probe harness in `/tmp/zv-audit/`: generated document-exact `*DataMockData` wires through every domain decoder; SDL validation of all 53 documents; generated-entity contract checks for `CurrentUser`, `ShippingMethodQuote`, `PaymentMethodQuote`.

## SWOT

**Strengths**
- Layered kernel: `ZfaPipeline` (circuit breaker, idempotency, flight recorder), typed `AppFailure` vocabulary, `ZfaStore`-backed repositories and offline outbox, cancellation-aware HTTP (`vendure_client.dart`).
- Deterministic zero-network harness (`FakeVendureClient`, virtual clock, in-memory server) and 187 green tests, pinned `api.txt`, coverage ratchets, strict lints.
- Document-exact decoding pattern already exists and works where applied: `mapSearchCatalogData` (`vendure_search_mapping.dart`), summary mappers (`vendure_catalog_mapping.dart`), cart mapper (`vendure_order_mapping.dart`).
- Generated vocabulary is regenerable from committed SDLs (`tool/generate_shop_api.dart`); admin registry decodes via generated DTOs (`vendure_admin_registry.dart`).
- Market-aware channel interceptor with per-market pooled WebSocket transports and explicit conflict refusal.

**Weaknesses**
- Hand-written fragments select strict subsets while the facade decodes with full-schema entities; recursive non-nullable relations (`OrderLine.order`, `ProductVariant.product`, `Country.parent`) can never be satisfied by `fromWire`. Every detail decoder fails on real server responses (probes M1–M8).
- No schema validation and no document-exact decode test; fixtures are full-entity mocks that mask the mismatch (`VendureFixtures.*Wire()`).
- Workaround process drift: fixes land without reverting probes/markers/records (#96, #1983 union-root, now #94/#95), making the example base-red; the example is not in CI.
- Two incompatible public `GraphqlOperation` types; generated descriptors are unused by runtime; stale architecture docs (`MIGRATION-V8.md` §4/§5, `CHANGELOG.md`, `specs/001`).
- Client lifecycle gaps: malformed `errors[]` casts throw raw `TypeError`; `stop()` can throw and leak the HTTP client; cancellation listeners leak per request; single-port state not reset on dispose; empty `currencyCode`/`apiKey` injected.

**Opportunities**
- Route every detail decoder through the established document-shape mapper pattern (#128–#130) and quote entities (#131).
- Add merged-SDL schema validation to CI (#144), then a document-exact wire matrix per domain.
- Gate `example/` in CI once the stale probes are reverted (#145, #140, #141, #142).
- Rename the commerce `GraphqlOperation` (#137) and correct the written architecture record (#143).

**Threats**
- Real Vendure deployments fail on auth, product detail, facet detail, cart/order, customer, addresses and shipping/payment methods with `Err(BoundaryViolation)` while the unit suite stays green.
- Closed-without-landing or fix-without-revert loops erode the tracker and the example's contract role.
- `zuraffa_codegen` pin and `src/` imports (#106) plus remaining `json-scalar-object-mock` workaround keep codegen-related churn open.
- Public API churn (`GraphqlOperation` rename, quote return types) requires coordinated `api.txt`/example updates.

## Gaps → issues (all created via the oracle-create-issue format)

Decode blockers (High):
- **#127** auth: `resetPassword` selects nonexistent `PasswordValidationFailedError`, decodes success as `PasswordReset`/`Success` (real member `CurrentUser`), and all five auth documents omit `CurrentUserChannel.permissions`.
- **#128** order: `activeOrder`/`orderByCode` fail on 22+ unselected/recursive fields; add `orderDetailFromWire` mapper.
- **#129** catalog: `productById`/`productBySlug`/`getFacet` fail (`collections`, nested facet values/translations, option groups, variant `product`/`taxRateApplied`); add product/facet detail mappers.
- **#130** customer: `activeCustomer`/`updateCustomer` (`Customer.orders`), `availableCountries` (`Country.parent`), address create/update/list, and `getOrderHistory` (depends on #128).
- **#131** order: `getShippingMethods`/`getPaymentMethods` decode `ShippingMethod`/`PaymentMethod` instead of `ShippingMethodQuote`/`PaymentMethodQuote`.

Contract and client/lifecycle:
- **#144** add merged-SDL document validation test + `taxRates` fixture field (depends on #127).
- **#132** malformed `errors[].path` / non-string `extensions.code` throw raw `_TypeError`; align `_failureFor` with `_isUnauthenticated`.
- **#133** `VendureModule.stop()` can throw and leaks the owned `http.Client` (violates `ZfaModule.stop` no-throw contract).
- **#134** `_raceWithCancellation` leaks one listener per request on shared `onCancel`.
- **#135** factory subscription counted before listen; single-port state not reset on `dispose()`.
- **#136** `variablesFor` injects `currencyCode: ''`; `headersFor` sends empty `apiKey`.
- **#137** rename commerce `GraphqlOperation` → `VendureGraphqlOperation` (collides with `zuraffa_graphql`; 9 files `hide` it).

Example, CI and docs:
- **#145** revert #94/#95 workaround probes and records (fixes merged in PR #102/#99; example now fails at REQ-05).
- **#140** revert #96 bool-envelope drift probes (fix landed in PR #101).
- **#141** revert #1983 union-root workaround probes (fix landed in PR #98; keep `json-scalar-object-mock`).
- **#142** run `example/` (`dart pub get`, `dart analyze`, `dart run`) in `.github/workflows/ci.yaml`; depends on #145, #140, #141.
- **#143** correct stale claims in `MIGRATION-V8.md`, `CHANGELOG.md` (phantom `tool/extract_api.dart`), `specs/001` and `contracts/facade.md`.

Closed as superseded: **#138** (tax-rates fix landed in PR #102) and **#139** (product refresh landed in PR #99) — both filed from the pre-merge checkout; remaining probe/record work is #145.

## Disproved / withdrawn

- "Issues #94/#95 were closed without landing": disproved by `git fetch` — PRs #102/#99 merged into master at 06:06/06:08Z after my initial checkout at `437360d`. #138/#139 were closed, their bodies' line anchors re-verified on `7f0dc94`.
- "The example fails only at REQ-08": disproved on current master — it fails earlier at REQ-05 on the stale #94 drift probe.
- "`activeChannel` and list/summary decoders are broken": disproved — `Channel.fromWire` on `GetActiveChannelDataMockData` returns `BoundaryOk`; list decoders intentionally use summary mappers.
- "Widening shipping/payment fragments fixes the entity decode": disproved by SDL — roots are `ShippingMethodQuote`/`PaymentMethodQuote`, and quote entities decode doc-exact wires with `BoundaryOk`.

## Not verified

- No live Vendure server was called; "real server" failures are proven against generated document-exact DTO wires plus the committed SDL.
- `Query.taxRates` is absent from the committed admin fixture slice (addressed in #144); its field fix is verified against the shop SDL `TaxRate` definition only.
- `cd example && dart analyze` was not run separately (the example compiled and ran to REQ-05).
- Pool task state was not read (pool requires a bearer token; not attempted).
