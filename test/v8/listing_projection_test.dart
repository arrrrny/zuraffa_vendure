import 'package:test/test.dart';
import 'package:vendure/vendure.dart';

/// Acceptance criterion 2 of issue #19: config and listing fixtures preserve
/// seller identity, currency, timestamps and schema versions across the SDK
/// boundary — the projection is a normalization, never a lossy copy.
void main() {
  const seller = SellerKey(channelId: 'ch-eu', sellerId: 'sportzone');
  final updatedAt = DateTime.parse('2026-12-08T08:00:00Z');

  group('v8 normalized listing projection', () {
    test('L1: seller identity survives every hop of the projection', () {
      final fixture = SellerScopedFixture(
        seller: seller,
        currencyCode: 'EUR',
        updatedAt: updatedAt,
      );
      final wire = fixture.listingWire(
        id: 'l1',
        title: 'Air Max 90',
        amountMinor: 12999,
      );

      final listing = NormalizedListing.fromWire(wire).getOrThrow();
      expect(listing.seller.channelId, 'ch-eu');
      expect(listing.seller.sellerId, 'sportzone');
      expect(listing.seller, seller);
      expect(listing.toWire()['sellerKey'], {
        'channelId': 'ch-eu',
        'sellerId': 'sportzone',
      });
    });

    test('L2: currency is a currency, never a bare number — and the minor amount is exact', () {
      final fixture = SellerScopedFixture(
        seller: seller,
        currencyCode: 'TRY',
        updatedAt: updatedAt,
      );
      final listing = NormalizedListing.fromWire(
        fixture.listingWire(id: 'l2', title: 'Çay', amountMinor: 4250),
      ).getOrThrow();

      expect(listing.price.currency, 'TRY');
      expect(listing.price.amountMinor, 4250);
      expect(listing.price.major, 42.5);
    });

    test('L3: the timestamp is the same instant after the round trip (UTC, not re-zoned)', () {
      final fixture = SellerScopedFixture(seller: seller, updatedAt: updatedAt);
      final listing = NormalizedListing.fromWire(
        fixture.listingWire(id: 'l3', title: 'Zoom', amountMinor: 100),
      ).getOrThrow();

      expect(listing.updatedAt, updatedAt);
      expect(listing.updatedAt.isUtc, isTrue);
      expect(listing.updatedAt.toIso8601String(), '2026-12-08T08:00:00.000Z');
    });

    test('L4: the schema version rides the projection unchanged', () {
      final fixture = SellerScopedFixture(
        seller: seller,
        schemaVersion: 2,
        updatedAt: updatedAt,
      );
      final page = ListingPage.fromWire(
        fixture.listingPageWire([
          fixture.listingWire(id: 'l4', title: 'Pegasus', amountMinor: 15999),
        ]),
      ).getOrThrow();

      expect(page.schemaVersion, 2);
      expect(page.items.single.schemaVersion, 2);
    });

    test(
      'L5: a page is normalized as a whole — totalItems and every item decode',
      () {
        final fixture = SellerScopedFixture(
          seller: seller,
          updatedAt: updatedAt,
        );
        final page = ListingPage.fromWire(
          fixture.listingPageWire([
            fixture.listingWire(id: 'l5', title: 'One', amountMinor: 100),
            fixture.listingWire(id: 'l6', title: 'Two', amountMinor: 200),
          ], totalItems: 2),
        ).getOrThrow();

        expect(page.items.map((l) => l.id), ['l5', 'l6']);
        expect(page.totalItems, 2);
        expect(page.isEmpty, isFalse);
      },
    );

    test('L6: an item violation names the ITEM path, not just the page', () {
      final fixture = SellerScopedFixture(seller: seller, updatedAt: updatedAt);
      final page = ListingPage.fromWire(
        fixture.listingPageWire([
          fixture.listingWire(id: 'l7', title: 'Fine', amountMinor: 100),
          fixture.listingWire(id: 'l8', title: 'Broken', amountMinor: 200)
            ..remove('updatedAt'),
        ]),
      );

      final err = page as VendureWireErr<ListingPage>;
      expect(err.violations.map((v) => v.path), contains('/items/1/updatedAt'));
    });

    test('L7: a seller-scoped fixture cannot build a cross-seller page', () {
      final left = SellerScopedFixture(
        seller: const SellerKey(channelId: 'ch-eu', sellerId: 'a'),
        updatedAt: updatedAt,
      );
      final right = SellerScopedFixture(
        seller: const SellerKey(channelId: 'ch-eu', sellerId: 'b'),
        updatedAt: updatedAt,
      );

      expect(
        () => left.listingPageWire([
          right.listingWire(id: 'x', title: 'Other seller', amountMinor: 1),
        ]),
        throwsA(isA<VendureFixtureException>()),
      );
    });
  });
}
