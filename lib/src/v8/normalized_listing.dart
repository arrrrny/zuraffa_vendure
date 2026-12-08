import 'seller_key.dart';
import 'vendure_wire.dart';

/// A money amount in minor units, denominated in an ISO 4217 currency.
///
/// Minor units are the wire's only money shape: an integer amount plus its
/// currency. `129.99` is refused at the boundary rather than rounded, because
/// a silently truncated cent is a pricing bug nobody sees until reconciliation
/// (issue #19's normalized price projection).
final class NormalizedPrice {
  const NormalizedPrice({
    required this.amountMinor,
    required this.currency,
    this.formatted,
  });

  /// The amount in minor units (cents).
  final int amountMinor;

  /// The ISO 4217 currency code.
  final String currency;

  /// The server's pre-formatted display string, when it sent one.
  final String? formatted;

  /// The amount in major units, for display math only.
  double get major => amountMinor / 100;

  /// The wire shape, unchanged in amount and currency.
  Map<String, Object?> toWire() => {
    'amountMinor': amountMinor,
    'currency': currency,
    if (formatted != null) 'formatted': formatted,
  };

  @override
  String toString() => 'NormalizedPrice($amountMinor $currency)';
}

/// A listing normalized across the SDK boundary.
///
/// Seller identity, currency, the timestamp and the schema version all ride
/// the value: a listing that lost its seller is not representable, and a
/// consumer never re-derives a currency from a number.
final class NormalizedListing {
  const NormalizedListing({
    required this.id,
    required this.title,
    required this.seller,
    required this.price,
    required this.updatedAt,
    required this.schemaVersion,
  });

  /// The listing id.
  final String id;

  /// The listing title.
  final String title;

  /// The seller this listing belongs to.
  final SellerKey seller;

  /// The listing price.
  final NormalizedPrice price;

  /// When the listing was last updated (a UTC instant).
  final DateTime updatedAt;

  /// The schema version the listing was read under.
  final int schemaVersion;

  /// Decodes one listing, reporting every refusal with its exact pointer.
  ///
  /// [schemaVersion] is the page's version, applied to an item that does not
  /// declare its own (the canonical wire declares the version once, on the
  /// envelope).
  static VendureWireResult<NormalizedListing> fromWire(
    Map<String, Object?> wire, {
    int? schemaVersion,
    String path = '',
  }) {
    final reader = VendureWireReader(wire, path: path);

    final seller = reader.requireSellerKey('sellerKey');

    final priceWire = reader.requireObject('price');
    NormalizedPrice? price;
    if (priceWire != null) {
      final amountMinor = priceWire.requireInt('amountMinor');
      final currency = priceWire.requireCurrency('currency');
      final formatted = priceWire.optionalString('formatted');
      reader.absorb(priceWire);
      if (amountMinor != null && currency != null) {
        price = NormalizedPrice(
          amountMinor: amountMinor,
          currency: currency,
          formatted: formatted,
        );
      }
    }

    final updatedAt = reader.requireTimestamp('updatedAt');
    final title = reader.requireString('title');
    final id = reader.requireString('id');

    final itemVersion = reader.requireSchemaVersion(
      fallback: schemaVersion ?? canonicalSchemaVersion,
      maxSupported: canonicalSchemaVersion,
    );

    return reader.finish(
      () => NormalizedListing(
        id: id!,
        title: title!,
        seller: seller!,
        price: price!,
        updatedAt: updatedAt!,
        schemaVersion: itemVersion!,
      ),
    );
  }

  /// The wire shape, with the seller identity and currency preserved verbatim.
  Map<String, Object?> toWire() => {
    'id': id,
    'title': title,
    'sellerKey': seller.toWire(),
    'price': price.toWire(),
    'updatedAt': updatedAt.toIso8601String(),
    'schemaVersion': schemaVersion,
  };

  @override
  String toString() => 'NormalizedListing($id, $title, $price)';
}

/// A page of normalized listings.
///
/// The page carries the seller and currency the whole page is scoped to, so a
/// consumer never mixes two sellers' listings in one list (the canonical
/// contract's "no cross-seller merge" rule) and never guesses a currency.
final class ListingPage {
  const ListingPage({
    required this.items,
    required this.totalItems,
    required this.schemaVersion,
    this.seller,
    this.currency,
  });

  /// The page's listings, in wire order.
  final List<NormalizedListing> items;

  /// The server's total item count for the query.
  final int totalItems;

  /// The seller every item belongs to, or `null` on an empty page (there is
  /// no item to derive it from).
  final SellerKey? seller;

  /// The currency every item's price is denominated in, or `null` on an empty
  /// page.
  final String? currency;

  /// The schema version the page was read under.
  final int schemaVersion;

  /// Whether the page has no items.
  bool get isEmpty => items.isEmpty;

  /// Decodes a page, reporting every refusal with its item-scoped pointer
  /// (`/items/1/price/currency`).
  static VendureWireResult<ListingPage> fromWire(
    Map<String, Object?> wire, {
    String path = '',
  }) {
    final reader = VendureWireReader(wire, path: path);

    final version = reader.requireSchemaVersion(
      maxSupported: canonicalSchemaVersion,
    );
    final itemsWire = reader.requireList('items');
    final totalItems = reader.requireInt('totalItems');

    final items = <NormalizedListing>[];
    SellerKey? seller;
    String? currency;
    var sellerMismatch = false;
    String? mismatchPath;

    if (itemsWire != null) {
      for (var index = 0; index < itemsWire.length; index++) {
        final raw = itemsWire[index];
        final itemPath = '$path/items/$index';
        if (raw is! Map) {
          reader.refuseAt(itemPath, expected: 'an object', actual: raw);
          continue;
        }
        final decoded = NormalizedListing.fromWire(
          Map<String, Object?>.from(raw),
          schemaVersion: version,
          path: itemPath,
        );
        if (decoded is VendureWireErr<NormalizedListing>) {
          // The item decoder already rooted its refusals at the item path, so
          // they are merged verbatim — `/items/1/updatedAt`, not a summary.
          reader.absorbViolations(decoded.violations);
          continue;
        }
        final listing = (decoded as VendureWireOk<NormalizedListing>).value;
        final pageSeller = seller;
        if (pageSeller == null) {
          seller = listing.seller;
          currency = listing.price.currency;
        } else if (pageSeller != listing.seller ||
            currency != listing.price.currency) {
          // One page, one seller, one currency: a mixed page is refused at the
          // item that broke the invariant instead of being returned as a
          // normalized-looking lie.
          sellerMismatch = true;
          mismatchPath ??= itemPath;
        }
        items.add(listing);
      }
    }

    if (sellerMismatch) {
      reader.refuseAt(
        mismatchPath!,
        expected: 'the page seller $seller in currency $currency',
        actual: 'a different seller or currency',
      );
    }

    return reader.finish(
      () => ListingPage(
        items: List<NormalizedListing>.unmodifiable(items),
        totalItems: totalItems!,
        seller: seller,
        currency: currency,
        schemaVersion: version!,
      ),
    );
  }

  @override
  String toString() =>
      'ListingPage(${items.length}/$totalItems, $seller, $currency)';
}
