import 'package:test/test.dart';
import 'package:vendure/vendure.dart';

/// The canonical scraper-config adapter (issue #19, architectural contract 2).
///
/// The canonical bundle is owned by `dart_web_scraper` (DWS-V8-000/003). The
/// SDK consumes it through ONE public, versioned adapter; it never recreates
/// ZikZak's `ConfigMapper` — no channel→config translation lives here.
void main() {
  const seller = SellerKey(channelId: 'ch-eu', sellerId: 'sportzone');
  final updatedAt = DateTime.parse('2026-12-08T08:00:00Z');

  Map<String, Object?> bundle({
    int? schemaVersion,
    String sellerId = 'sportzone',
    String pageType = 'product',
  }) => {
    'documentId': 'ch-eu/sportzone/product',
    'sellerKey': {'channelId': 'ch-eu', 'sellerId': sellerId},
    'pageType': pageType,
    'pathPatterns': ['/p/{slug}', '/product/{slug}'],
    'urlPattern': 'https://sportzone.example/p/{slug}',
    'schemaVersion': ?schemaVersion,
  };

  group('v8 canonical scraper config bundle', () {
    test('C1: a canonical bundle decodes with its seller identity intact', () {
      final decoded = CanonicalScraperConfigBundle.fromWire(bundle())
          .getOrThrow();

      expect(decoded.documentId, 'ch-eu/sportzone/product');
      expect(decoded.seller, seller);
      expect(decoded.pageType, 'product');
      expect(decoded.pathPatterns, ['/p/{slug}', '/product/{slug}']);
      expect(decoded.schemaVersion, canonicalSchemaVersion);
    });

    test('C2: a bundle without seller identity is not representable', () {
      final wire = bundle()..remove('sellerKey');
      final decoded = CanonicalScraperConfigBundle.fromWire(wire);

      final err = decoded as VendureWireErr<CanonicalScraperConfigBundle>;
      expect(err.violations.map((v) => v.path), contains('/sellerKey'));
    });

    test('C3: an unknown future version is refused at /schemaVersion with the supported range', () {
      final decoded = CanonicalScraperConfigBundle.fromWire(
        bundle(schemaVersion: 9),
      );

      final err = decoded as VendureWireErr<CanonicalScraperConfigBundle>;
      final version = err.violations.singleWhere(
        (v) => v.path == '/schemaVersion',
      );
      expect(
        version.expected,
        contains('<= $maxSupportedScraperConfigSchemaVersion'),
      );
      expect(version.actual, '9');
    });

    test('C4: the adapter turns a bundle into the SDK channel scope — nothing else', () {
      const adapter = TestVendureScraperConfigAdapter(
        channelToken: 'token-eu',
        currencyCode: 'EUR',
      );
      final registry = VendureScraperConfigAdapterRegistry()..register(adapter);

      final scope = registry
          .adapt(CanonicalScraperConfigBundle.fromWire(bundle()).getOrThrow())
          .getOrThrow();

      expect(scope.seller, seller);
      expect(scope.channelToken, 'token-eu');
      expect(scope.currencyCode, 'EUR');
      expect(scope.schemaVersion, canonicalSchemaVersion);
    });

    test('C5: an unregistered version is a named boundary failure — never a silent fallback', () {
      final registry = VendureScraperConfigAdapterRegistry();
      final outcome = registry.adapt(
        CanonicalScraperConfigBundle.fromWire(bundle()).getOrThrow(),
      );

      final err = outcome as VendureWireErr<VendureChannelScope>;
      expect(err.violations.single.path, '/schemaVersion');
      expect(err.violations.single.expected, contains('registered adapter'));
    });

    test('C6: the adapter cannot answer for a seller other than its own', () {
      const adapter = TestVendureScraperConfigAdapter(
        channelToken: 'token-eu',
        currencyCode: 'EUR',
        sellerId: 'sportzone',
      );
      final registry = VendureScraperConfigAdapterRegistry()..register(adapter);

      final outcome = registry.adapt(
        CanonicalScraperConfigBundle.fromWire(bundle(sellerId: 'otherzone'))
            .getOrThrow(),
      );

      final err = outcome as VendureWireErr<VendureChannelScope>;
      expect(err.violations.single.path, '/sellerKey/sellerId');
    });

    test('C8: a non-object extensions field is refused at /extensions, never silently dropped', () {
      final wire = bundle()..['extensions'] = 'not-a-map';

      final err = CanonicalScraperConfigBundle.fromWire(
        wire,
      ) as VendureWireErr<CanonicalScraperConfigBundle>;
      final extensions = err.violations.singleWhere(
        (v) => v.path == '/extensions',
      );
      expect(extensions.expected, 'an object');
      expect(extensions.actual, 'not-a-map');
    });

    test('C9: an object extensions field is still carried verbatim', () {
      final wire = bundle()..['extensions'] = {'legacySelector': '.product'};

      final decoded = CanonicalScraperConfigBundle.fromWire(wire).getOrThrow();

      expect(decoded.extensions, {'legacySelector': '.product'});
    });
  });

  group('v8 canonical bundle fixtures', () {
    test('C7: a seller-scoped config fixture preserves seller, currency, timestamp and version', () {
      final fixture = SellerScopedFixture(
        seller: seller,
        currencyCode: 'EUR',
        schemaVersion: 3,
        updatedAt: updatedAt,
      );

      final wire = fixture.configWire(
        documentId: 'ch-eu/sportzone/product',
        pageType: 'product',
        pathPatterns: ['/p/{slug}'],
      );
      final decoded = CanonicalScraperConfigBundle.fromWire(wire).getOrThrow();

      expect(decoded.seller, seller);
      expect(decoded.schemaVersion, 3);
      expect(decoded.currencyCode, 'EUR');
      expect(decoded.updatedAt, updatedAt);
    });
  });
}

/// The adapter a consumer (ZikZak) writes: it wires the canonical bundle to the
/// channel the SDK should talk to. It carries NO `ConfigMapper` logic — the
/// bundle is already the source of truth.
final class TestVendureScraperConfigAdapter
    implements VendureScraperConfigAdapter {
  const TestVendureScraperConfigAdapter({
    required this.channelToken,
    required this.currencyCode,
    this.sellerId,
  });

  final String channelToken;
  final String currencyCode;
  final String? sellerId;

  @override
  int get supportedSchemaVersion => canonicalSchemaVersion;

  @override
  SellerKey? get sellerKey => sellerId == null
      ? null
      : SellerKey(channelId: 'ch-eu', sellerId: sellerId!);

  @override
  VendureChannelScope adapt(CanonicalScraperConfigBundle bundle) =>
      VendureChannelScope(
        seller: bundle.seller,
        channelToken: channelToken,
        currencyCode: currencyCode,
        schemaVersion: bundle.schemaVersion,
      );
}
