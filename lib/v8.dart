/// vendure v8 — the typed intent/result data-source surface, the canonical
/// scraper-config adapter, normalized listing and price projections, and the
/// mock-first transport harness (issue #19).
///
/// This barrel is the ONLY import a v8 consumer needs: nothing here lives
/// behind `package:vendure/src/…`, so an application never reaches into the
/// SDK's internals or hand-rolls a transport.
///
/// ```dart
/// final findings = await VendureV8DataSource(transport: transport)
///     .execute<Map<String, Object?>>(
///       intent: VendureQueryIntent(
///         operation: 'activeOrder',
///         document: 'query ActiveOrder { activeOrder { id } }',
///       ),
///       context: VendureExecutionContext.root(),
///       sellerKey: const SellerKey(channelId: 'ch-eu', sellerId: 'sportzone'),
///       currency: 'EUR',
///       schemaVersion: canonicalSchemaVersion,
///       decode: (wire) => wire,
///     );
/// ```
library;

export 'src/v8/canonical_scraper_config.dart';
export 'src/v8/commerce/vendure_commerce.dart';
export 'src/v8/mock_graphql_operations.dart';
export 'src/v8/normalized_listing.dart';
export 'src/v8/seller_key.dart';
export 'src/v8/seller_scoped_fixture.dart';
export 'src/v8/vendure_context.dart';
export 'src/v8/vendure_failure.dart';
export 'src/v8/vendure_intent.dart';
export 'src/v8/vendure_result.dart';
export 'src/v8/vendure_transport.dart';
export 'src/v8/vendure_v8_datasource.dart';
export 'src/v8/vendure_wire.dart';
