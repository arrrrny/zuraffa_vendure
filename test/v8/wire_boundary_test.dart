import 'package:test/test.dart';
import 'package:vendure/vendure.dart';

/// The v8 `fromWire` boundary (spec 001 v8, issue #19).
///
/// Every untrusted document enters the SDK through one decoder that names the
/// exact JSON pointer of what it refused — a missing seller is `/sellerKey`,
/// a bad currency is `/price/currency`, never a bare cast error.
void main() {
  group('v8 wire boundary — fromWire names the exact path', () {
    test('W1: a listing without a seller is refused at /sellerKey', () {
      final decoded = NormalizedListing.fromWire(const {
        'id': 'l1',
        'title': 'Air Max 90',
        'price': {'amountMinor': 12999, 'currency': 'EUR'},
        'updatedAt': '2026-12-08T08:00:00Z',
      });

      expect(decoded, isA<VendureWireErr<NormalizedListing>>());
      final err = decoded as VendureWireErr<NormalizedListing>;
      expect(err.violations.map((v) => v.path), contains('/sellerKey'));
    });

    test(
      'W2: a seller missing its sellerId is refused at /sellerKey/sellerId',
      () {
        final decoded = NormalizedListing.fromWire(const {
          'id': 'l1',
          'title': 'Air Max 90',
          'sellerKey': {'channelId': 'ch-eu'},
          'price': {'amountMinor': 12999, 'currency': 'EUR'},
          'updatedAt': '2026-12-08T08:00:00Z',
        });

        final err = decoded as VendureWireErr<NormalizedListing>;
        expect(
          err.violations.map((v) => v.path),
          contains('/sellerKey/sellerId'),
        );
      },
    );

    test('W3: a non-ISO currency is refused at /price/currency', () {
      final decoded = NormalizedListing.fromWire(const {
        'id': 'l1',
        'title': 'Air Max 90',
        'sellerKey': {'channelId': 'ch-eu', 'sellerId': 'sportzone'},
        'price': {'amountMinor': 12999, 'currency': 'EURO'},
        'updatedAt': '2026-12-08T08:00:00Z',
      });

      final err = decoded as VendureWireErr<NormalizedListing>;
      final currency = err.violations.firstWhere(
        (v) => v.path == '/price/currency',
      );
      expect(currency.expected, contains('ISO 4217'));
      expect(currency.actual, 'EURO');
    });

    test('W4: a fractional amount is refused at /price/amountMinor — money is minor units, an int', () {
      final decoded = NormalizedListing.fromWire(const {
        'id': 'l1',
        'title': 'Air Max 90',
        'sellerKey': {'channelId': 'ch-eu', 'sellerId': 'sportzone'},
        'price': {'amountMinor': 129.99, 'currency': 'EUR'},
        'updatedAt': '2026-12-08T08:00:00Z',
      });

      final err = decoded as VendureWireErr<NormalizedListing>;
      expect(err.violations.map((v) => v.path), contains('/price/amountMinor'));
    });

    test('W5: an unparseable timestamp is refused at /updatedAt', () {
      final decoded = NormalizedListing.fromWire(const {
        'id': 'l1',
        'title': 'Air Max 90',
        'sellerKey': {'channelId': 'ch-eu', 'sellerId': 'sportzone'},
        'price': {'amountMinor': 12999, 'currency': 'EUR'},
        'updatedAt': 'yesterday',
      });

      final err = decoded as VendureWireErr<NormalizedListing>;
      expect(err.violations.map((v) => v.path), contains('/updatedAt'));
    });

    test('W6: a valid listing decodes, and every violation is reported at once — not one per attempt', () {
      final decoded = NormalizedListing.fromWire(const {
        'id': 'l1',
        'title': 'Air Max 90',
        'sellerKey': {'channelId': 'ch-eu', 'sellerId': 'sportzone'},
        'price': {'amountMinor': 12999, 'currency': 'EUR'},
        'updatedAt': '2026-12-08T08:00:00Z',
      });

      final ok = decoded as VendureWireOk<NormalizedListing>;
      expect(ok.value.id, 'l1');

      final both = NormalizedListing.fromWire(const {
        'id': 'l1',
        'sellerKey': {'channelId': 'ch-eu'},
        'price': {'amountMinor': 129.99, 'currency': 'EURO'},
        'updatedAt': 'yesterday',
      }) as VendureWireErr<NormalizedListing>;
      expect(both.violations.map((v) => v.path), [
        '/sellerKey/sellerId',
        '/price/amountMinor',
        '/price/currency',
        '/updatedAt',
        '/title',
      ]);
    });

    test('W7: getOrThrow throws the boundary failure carrying every path', () {
      const wire = {
        'id': 'l1',
        'title': 'Air Max 90',
        'price': {'amountMinor': 12999, 'currency': 'EUR'},
        'updatedAt': '2026-12-08T08:00:00Z',
      };
      final err =
          NormalizedListing.fromWire(wire) as VendureWireErr<NormalizedListing>;
      expect(
        () => err.getOrThrow(),
        throwsA(
          isA<VendureBoundaryException>().having(
            (e) => e.violations.map((v) => v.path),
            'paths',
            contains('/sellerKey'),
          ),
        ),
      );
    });
  });

  group('v8 wire boundary — schema versions', () {
    test(
      'W8: an absent /schemaVersion means the canonical version, not an error',
      () {
        final decoded = ListingPage.fromWire(const {
          'items': [],
          'totalItems': 0,
        });

        final ok = decoded as VendureWireOk<ListingPage>;
        expect(ok.value.schemaVersion, canonicalSchemaVersion);
      },
    );

    test('W9: a document from a newer producer is refused at /schemaVersion, never half-read', () {
      final decoded = ListingPage.fromWire(const {
        'items': [],
        'totalItems': 0,
        'schemaVersion': canonicalSchemaVersion + 1,
      });

      final err = decoded as VendureWireErr<ListingPage>;
      final version = err.violations.singleWhere(
        (v) => v.path == '/schemaVersion',
      );
      expect(version.expected, contains('<= $canonicalSchemaVersion'));
      expect(version.actual, '${canonicalSchemaVersion + 1}');
    });
  });
}
