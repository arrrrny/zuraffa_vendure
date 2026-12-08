# Migrating to vendure 8.0.0-dev.1 — the v8 SDK surface

This receipt covers issue

> **[VEN-V8-000] feat(v8): consume canonical scraper configs and normalized
> commerce documents** — arrrrny/zuraffa_vendure#19

It records what shipped, how a consumer migrates, what was deliberately left
out (with the measured reason), and the commands that prove each claim. Every
command below was run in the task's clone; the output quoted is the output it
printed.

## 1. What shipped

The v8 layer is **additive**. The 7.x facade (`Vendure.initialize`,
repositories, operations, 179 zorphy entities) is untouched and its 57
characterization tests are unchanged and green. The new surface is
`package:vendure/v8.dart`, re-exported from `package:vendure/vendure.dart`, so a
consumer never imports `package:vendure/src/…`.

| Contract in issue #19 | Where it landed | Proof |
|---|---|---|
| Data sources around a chord-style context (cancellation, deadline, baggage) | `lib/src/v8/vendure_context.dart` (`VendureExecutionContext`, `VendureCancellationToken`, `VendureDeadline`) | `test/v8/mock_scenario_test.dart` M9–M11 |
| Typed intents / results | `lib/src/v8/vendure_intent.dart`, `lib/src/v8/vendure_result.dart`, `lib/src/v8/vendure_failure.dart` | `test/v8/public_surface_test.dart` P2–P3 |
| `fromWire` boundary validation | `lib/src/v8/vendure_wire.dart` + every `fromWire` | `test/v8/wire_boundary_test.dart` W1–W9 |
| Cancellation | `VendureV8DataSource.execute` pre-flight + in-flight race | M9, M10 |
| Retry | `VendureRetryPolicy` on an injectable `VendureClock` | M6–M8 |
| Normalized listing / price projections | `lib/src/v8/normalized_listing.dart` | `test/v8/listing_projection_test.dart` L1–L7 |
| Canonical scraper-config bundle through a public versioned adapter | `lib/src/v8/canonical_scraper_config.dart` | `test/v8/config_adapter_test.dart` C1–C7 |
| Mock GraphQL operations | `lib/src/v8/mock_graphql_operations.dart` (`MockGraphQLOperations`, `VendureMockFrame`, `MockScenarioPolicy`) | M1–M8 |
| Seller-scoped fixtures | `lib/src/v8/seller_scoped_fixture.dart` (`SellerScopedFixture`) | L1–L7, C7 |
| Public exports | `lib/v8.dart` + `export 'v8.dart';` in `lib/vendure.dart` | P1–P4 |

### The canonical config contract is consumed, not recreated

`dart_web_scraper` owns the canonical document (DWS-V8-000/003 `v8_contract` +
`v8_config`, `ScraperConfigDocument` / `SellerKey` / `SellerScopedRegistry`).
Those workspace packages are `publish_to: none` with `path:` dependencies, so
they are **not installable** by a published SDK. `vendure` therefore ships the
adapter seam and its own mirror of the wire vocabulary:

- `CanonicalScraperConfigBundle.fromWire` reads `documentId`, mandatory
  `/sellerKey` (`channelId` + `sellerId`), `pageType`, `pathPatterns`,
  optional `urlPattern`, `/schemaVersion` (absent = canonical, higher refused at
  `/schemaVersion`), and optional `currencyCode` / `updatedAt`.
- `VendureScraperConfigAdapter` is the one implementation point a consumer
  writes (channel token, currency); `VendureScraperConfigAdapterRegistry`
  resolves it **by version** and refuses an unregistered version at
  `/schemaVersion` and a seller mismatch at `/sellerKey/sellerId`.

No channel→config translation, no parser-map copying, no `ConfigMapper`
reimplementation: the canonical document stays the source of truth and
`extensions` stays opaque.

## 2. Consumer migration

The 7.x code keeps compiling. To adopt the v8 seam:

1. **Keep the port, add the transport.** Wrap the existing adapter:

   ```dart
   final source = VendureV8DataSource(
     transport: VendurePortTransport(
       port: GraphQLVendureDataSource(
         VendureContext(endpoint: 'https://shop.example.com/shop-api'),
       ),
     ),
   );
   ```

2. **Replace a hand-rolled `query(document, variables:)` call with an intent**
   and switch on the outcome — `VendureOk`/`VendureFailed` are exhaustive, so
   no `catch (e)` string matching remains:

   ```dart
   final outcome = await source.execute<Map<String, Object?>>(
     intent: VendureQueryIntent(operation: 'activeOrder', document: doc),
     context: VendureExecutionContext.root(),
     sellerKey: const SellerKey(channelId: 'ch-eu', sellerId: 'sportzone'),
     currency: 'EUR',
     schemaVersion: canonicalSchemaVersion,
     decode: (wire) => wire,
   );
   ```

3. **Carry the seller into every seller-scoped document.** A wire without
   `/sellerKey` is refused, not defaulted; a page that mixes two sellers is
   refused at the offending item.
4. **Stop parsing money by hand.** `NormalizedPrice` is minor units + ISO 4217;
   a fractional amount is a boundary violation, never a rounded price.
5. **Delete `package:vendure/src/…` imports.** Everything a consumer needs is
   on `package:vendure/vendure.dart` (or the focused `package:vendure/v8.dart`).
6. **Adopt the canonical config bundle.** Implement `VendureScraperConfigAdapter`
   once per consumer and register it; the SDK does the version dispatch.

### `ZfaContext` adoption — the named gap

The issue asks the data sources to sit "around `ZfaContext`". `ZfaContext`
lives in `package:zuraffa` 8.0.0-dev.1, which requires
`zorphy`/`zorphy_annotation ^3.0.0-dev.8`; this package's 179 entity
declarations and their generated parts are zorphy 2.5.2 output. Moving the
dependency pair was measured in this clone, not guessed:

```
$ dart pub get            # zuraffa ^8.0.0-dev.1 + zorphy_annotation ^3.3.1
Changed 4 dependencies!   # resolves cleanly
$ dart analyze
372 issues found.
  179  error  creation_with_non_type            @Zorphy(generateJson: true) is a v2 annotation
  179  error  non_abstract_class_inherits_abstract_member   (stale zorphy 2.5 generated parts)
   14  error  undefined_getter                  AppFailure.cause (zuraffa 8 is a sealed union)
$ dart run build_runner build --build-filter="lib/src/domain/entities/zone/*"
Unhandled exception:
Builders zorphy and source_gen:combining_builder outputs collide:
  package:vendure/src/vendure/vendure_utils.g.dart
```

`zorphy` 3.3.1 ships the sanctioned path — `dart run zorphy:migrate_v3`, whose
codemod rewrites `@Zorphy` → `@ZorphyEntity(principalKey: #id)` /
`@ZorphyValue()`, rewrites every `.fromJson`/`.toJson` call site to
`.fromWire`/`.toWire` **with a `// TODO(trust-boundary)` marker per call site**,
and deletes the stale parts. That is a repo-wide foundation migration of 179
declarations plus every codec call site across 692 files — a different PR from
this one, and outside issue #19's stated blast radius.

Until it lands, `VendureExecutionContext` is the SDK's structural twin of
`ZfaContext` (same three coordination fields, same cooperative semantics). The
consumer-side bridge is one function (it compiles against `zuraffa`
8.0.0-dev.1, whose `CancellationToken` exposes `isCancelled` but no completion
callback — so the bridge forwards the cancelled state it sees):

```dart
VendureExecutionContext fromZfa(ZfaContext ctx) => VendureExecutionContext.root(
  cancellation: ctx.cancellation.isCancelled
      ? VendureCancellationToken.cancelled()
      : VendureCancellationToken(),
  deadline: ctx.deadline == null
      ? null
      : VendureDeadline(ctx.deadline!.expiresAt),
  baggage: ctx.baggage,
);
```

The follow-up is filed as its own task: *migrate the entity layer to zorphy 3
and take `zuraffa` ^8.0.0-dev.1, then swap `VendureExecutionContext` for
`ZfaContext`.* Nothing else in the v8 surface changes when it lands.

## 3. Publish status

`pubspec.yaml` is `8.0.0-dev.1` and the CHANGELOG carries the entry. The
`dart pub publish` itself is not this task's action: the fleet publishes
through its publish lane (`./publish.sh vendure`, `PUBLISH.md`), which owns the
release credential and the environment selection. The publish-readiness receipt
is the dry run in §4.

Per `PUBLISH.md`'s mono-version policy, `zuraffa` would normally move to
`^8.0.0-dev.1` in the same bump. It stays `^7.6.1` here **because** that move is
the blocked foundation migration above — the constraint is the honest record of
what this release actually resolves against.

## 4. Evidence

```
$ dart test -j 2
00:04 +95: All tests passed!

$ dart analyze
No issues found!

$ dart format --set-exit-if-changed lib/src/v8 lib/v8.dart test/v8
Formatted 18 files (0 changed)

$ dart pub publish --dry-run
Package has 0 warnings.
```

Red-then-green for the new contract suites (captured before the implementation
existed, then after):

```
$ dart test test/v8 -j 2          # before: the API does not exist
00:00 +0 -5: Some tests failed.
  test/v8/config_adapter_test.dart: loading test/v8/config_adapter_test.dart
  test/v8/listing_projection_test.dart: loading …
  test/v8/mock_scenario_test.dart: loading …
  test/v8/public_surface_test.dart: loading …
  test/v8/wire_boundary_test.dart: loading …

$ dart test test/v8 -j 2          # after
00:01 +38: All tests passed!
```

The clean-consumer check (a package outside this repo that depends on `vendure`
by path, imports only `package:vendure/vendure.dart`, and never touches
`src/`) is recorded in the pull request body with its `dart pub get` /
`dart analyze` / `dart test` output.
