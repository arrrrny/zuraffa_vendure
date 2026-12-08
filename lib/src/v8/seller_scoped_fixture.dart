import 'seller_key.dart';
import 'vendure_wire.dart';

/// Thrown when a fixture is asked to build an inconsistent document — a page
/// mixing two sellers, for instance.
///
/// A fixture is evidence, so it must be unable to produce a document the wire
/// contract forbids: a test that accidentally crossed two sellers would prove
/// nothing about the boundary.
class VendureFixtureException implements Exception {
  const VendureFixtureException(this.message);

  final String message;

  @override
  String toString() => 'VendureFixtureException: $message';
}

/// Builds seller-scoped wire documents for the v8 suites.
///
/// Every document carries the fixture's seller identity, currency, timestamp
/// and schema version — the four facts acceptance criterion 2 of issue #19 says
/// must survive the SDK boundary — so a test cannot accidentally assert
/// against a document that lost one of them.
final class SellerScopedFixture {
  const SellerScopedFixture({
    required this.seller,
    required this.updatedAt,
    this.currencyCode = 'EUR',
    this.schemaVersion = canonicalSchemaVersion,
  });

  /// The seller every document this fixture builds belongs to.
  final SellerKey seller;

  /// The timestamp every document carries.
  final DateTime updatedAt;

  /// The ISO 4217 currency every price is denominated in.
  final String currencyCode;

  /// The schema version every document declares.
  final int schemaVersion;

  /// One canonical listing document.
  Map<String, Object?> listingWire({
    required String id,
    required String title,
    required int amountMinor,
    String? formatted,
  }) => {
    'id': id,
    'title': title,
    'sellerKey': seller.toWire(),
    'price': {
      'amountMinor': amountMinor,
      'currency': currencyCode,
      'formatted': ?formatted,
    },
    'updatedAt': updatedAt.toIso8601String(),
    'schemaVersion': schemaVersion,
  };

  /// A listing page wire.
  ///
  /// [items] must all belong to [seller] and price in [currencyCode]; a mixed
  /// page throws [VendureFixtureException] instead of producing a document the
  /// SDK would refuse deep inside a decode.
  Map<String, Object?> listingPageWire(
    List<Map<String, Object?>> items, {
    int? totalItems,
  }) {
    for (final item in items) {
      final itemSeller = item['sellerKey'];
      if (itemSeller is Map &&
          (itemSeller['channelId'] != seller.channelId ||
              itemSeller['sellerId'] != seller.sellerId)) {
        throw VendureFixtureException(
          'A page belongs to one seller: item seller '
          '${itemSeller['channelId']}/${itemSeller['sellerId']} is not '
          '$seller',
        );
      }
      final price = item['price'];
      if (price is Map && price['currency'] != currencyCode) {
        throw VendureFixtureException(
          'A page prices in one currency: item currency ${price['currency']} '
          'is not $currencyCode',
        );
      }
    }
    return {
      'items': items,
      'totalItems': totalItems ?? items.length,
      'schemaVersion': schemaVersion,
    };
  }

  /// A canonical scraper-config document for this seller.
  Map<String, Object?> configWire({
    required String documentId,
    required String pageType,
    required List<String> pathPatterns,
    String? urlPattern,
    Map<String, Object?>? extensions,
  }) => {
    'documentId': documentId,
    'sellerKey': seller.toWire(),
    'pageType': pageType,
    'pathPatterns': pathPatterns,
    'urlPattern': ?urlPattern,
    'schemaVersion': schemaVersion,
    'currencyCode': currencyCode,
    'updatedAt': updatedAt.toIso8601String(),
    'extensions': ?extensions,
  };
}
