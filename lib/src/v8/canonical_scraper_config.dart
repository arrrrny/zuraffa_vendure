import 'seller_key.dart';
import 'vendure_wire.dart';

/// The canonical scraper-config document, as the SDK sees it.
///
/// `dart_web_scraper` owns this contract (DWS-V8-000's `ScraperConfigDocument`,
/// one document per seller and page type). The SDK decodes it into this value
/// and nothing more: it does NOT translate channels, URLs or parsers the way
/// the applications' `ConfigMapper` used to — recreating that logic here would
/// make the SDK a second source of truth, which is exactly what issue #19
/// forbids.
final class CanonicalScraperConfigBundle {
  const CanonicalScraperConfigBundle({
    required this.documentId,
    required this.seller,
    required this.pageType,
    required this.pathPatterns,
    required this.schemaVersion,
    required this.currencyCode,
    required this.updatedAt,
    this.urlPattern,
    this.extensions,
  });

  /// Stable identity of the document inside its registry
  /// (`<channelId>/<sellerId>/<pageType>`).
  final String documentId;

  /// The seller this document belongs to — mandatory.
  final SellerKey seller;

  /// The page type the document configures (`product`, `listing`, …).
  final String pageType;

  /// The URL path patterns the document claims.
  final List<String> pathPatterns;

  /// The schema version the document was written under.
  final int schemaVersion;

  /// The ISO 4217 currency the seller prices in, when the document carries
  /// one. Optional: a canonical document is owned by `dart_web_scraper` and
  /// need not know the vendure channel's currency — the adapter supplies it
  /// in that case.
  final String? currencyCode;

  /// When the document was last updated, when it declares one.
  final DateTime? updatedAt;

  /// The URL template, when the document addresses one.
  final String? urlPattern;

  /// Legacy configuration the canonical document does not yet own, carried
  /// verbatim. Opaque: no consumer may read a field out of it as if it were
  /// part of the contract.
  final Map<String, Object?>? extensions;

  /// Decodes a canonical document, reporting every refusal with its pointer.
  static VendureWireResult<CanonicalScraperConfigBundle> fromWire(
    Map<String, Object?> wire, {
    String path = '',
  }) {
    final reader = VendureWireReader(wire, path: path);

    final documentId = reader.requireString('documentId');
    final seller = reader.requireSellerKey('sellerKey');
    final pageType = reader.requireString('pageType');
    final pathPatterns = reader.requireList('pathPatterns');
    final version = reader.requireSchemaVersion(
      maxSupported: maxSupportedScraperConfigSchemaVersion,
    );
    final currencyCode = reader.optionalCurrency('currencyCode');
    final updatedAt = reader.optionalTimestamp('updatedAt');
    final urlPattern = reader.optionalString('urlPattern');

    final extensionsWire = wire['extensions'];
    Map<String, Object?>? extensions;
    if (extensionsWire != null) {
      if (extensionsWire is Map) {
        extensions = Map<String, Object?>.from(extensionsWire);
      } else {
        reader.refuse(
          'extensions',
          expected: 'an object',
          actual: extensionsWire,
        );
      }
    }

    final patterns = <String>[];
    if (pathPatterns != null) {
      for (var index = 0; index < pathPatterns.length; index++) {
        final raw = pathPatterns[index];
        if (raw is String && raw.isNotEmpty) {
          patterns.add(raw);
        } else {
          reader.refuseAt(
            '/pathPatterns/$index',
            expected: 'a non-empty String',
            actual: raw,
          );
        }
      }
    }

    return reader.finish(
      () => CanonicalScraperConfigBundle(
        documentId: documentId!,
        seller: seller!,
        pageType: pageType!,
        pathPatterns: List<String>.unmodifiable(patterns),
        schemaVersion: version!,
        currencyCode: currencyCode,
        updatedAt: updatedAt,
        urlPattern: urlPattern,
        extensions: extensions,
      ),
    );
  }
}

/// The channel scope an adapter derives from a canonical bundle.
final class VendureChannelScope {
  const VendureChannelScope({
    required this.seller,
    required this.channelToken,
    required this.currencyCode,
    required this.schemaVersion,
  });

  /// The seller the scope belongs to.
  final SellerKey seller;

  /// The Vendure channel token the SDK should send.
  final String channelToken;

  /// The currency the channel prices in.
  final String currencyCode;

  /// The canonical document version the scope was derived from.
  final int schemaVersion;

  @override
  String toString() =>
      'VendureChannelScope($seller, token: $channelToken, $currencyCode)';
}

/// The public, versioned adapter between the canonical config bundle and the
/// SDK's channel scope.
///
/// A consumer implements this ONCE per consumer (ZikZak wires its channel
/// token and currency) and the SDK does the rest. The adapter is versioned by
/// [supportedSchemaVersion], so the SDK can hold several while the canonical
/// contract moves (issue #19's "public versioned adapter").
abstract interface class VendureScraperConfigAdapter {
  /// The canonical document version this adapter reads.
  int get supportedSchemaVersion;

  /// The seller this adapter answers for, or `null` when it is
  /// seller-agnostic.
  SellerKey? get sellerKey;

  /// Derives the channel scope for [bundle].
  VendureChannelScope adapt(CanonicalScraperConfigBundle bundle);
}

/// The registry of versioned adapters.
///
/// Resolution is explicit: an unregistered version answers a boundary failure
/// at `/schemaVersion` and a seller mismatch at `/sellerKey/sellerId` — never a
/// silent fallback to "the closest" adapter, which would read a document
/// against rules written for a different version.
final class VendureScraperConfigAdapterRegistry {
  final Map<int, VendureScraperConfigAdapter> _adapters = {};

  /// Registers [adapter] for its declared version, replacing any adapter that
  /// already claimed it.
  VendureScraperConfigAdapterRegistry register(
    VendureScraperConfigAdapter adapter,
  ) {
    _adapters[adapter.supportedSchemaVersion] = adapter;
    return this;
  }

  /// The versions this registry can serve.
  Set<int> get supportedVersions => Set<int>.unmodifiable(_adapters.keys);

  /// Adapts [bundle] to its channel scope.
  VendureWireResult<VendureChannelScope> adapt(
    CanonicalScraperConfigBundle bundle,
  ) {
    final adapter = _adapters[bundle.schemaVersion];
    if (adapter == null) {
      final versions = _adapters.keys.toList()..sort();
      final registered = versions.isEmpty ? 'none' : versions.join(', ');
      return VendureWireErr<VendureChannelScope>([
        VendureWireViolation(
          path: '/schemaVersion',
          expected:
              'a registered adapter for version ${bundle.schemaVersion} '
              '(registered: $registered)',
          actual: '${bundle.schemaVersion}',
        ),
      ]);
    }

    final declaredSeller = adapter.sellerKey;
    if (declaredSeller != null && declaredSeller != bundle.seller) {
      return VendureWireErr<VendureChannelScope>([
        VendureWireViolation(
          path: '/sellerKey/sellerId',
          expected: 'sellerId ${declaredSeller.sellerId}',
          actual: 'sellerId ${bundle.seller.sellerId}',
        ),
      ]);
    }

    return VendureWireOk<VendureChannelScope>(adapter.adapt(bundle));
  }
}
