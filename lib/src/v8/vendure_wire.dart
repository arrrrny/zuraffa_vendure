import 'seller_key.dart';

/// The canonical schema version of the v8 commerce wire — the version an
/// absent `/schemaVersion` means.
///
/// A document that declares a HIGHER version is refused at `/schemaVersion`
/// rather than half-read: a producer that moved on must not have its fields
/// silently dropped by an older SDK.
const int canonicalSchemaVersion = 2;

/// The highest canonical scraper-config document version this SDK adapts.
///
/// The config wire is versioned by `dart_web_scraper` (DWS-V8-000/003), one
/// version ahead of the SDK's own commerce projection: version 3 is the
/// canonical `ScraperConfigDocument`. An adapter registers the version it
/// speaks (see `VendureScraperConfigAdapter`), so raising this constant is a
/// deliberate act, never a side effect.
const int maxSupportedScraperConfigSchemaVersion = 3;

/// One refusal at the wire boundary — the exact JSON pointer, what was
/// expected there, and what actually arrived.
///
/// The pointer is the whole point: a caller reading `/items/1/price/currency`
/// knows which element of which list failed without a debugger, and the
/// `expected`/`actual` pair is quotable in an incident report.
final class VendureWireViolation {
  const VendureWireViolation({
    required this.path,
    required this.expected,
    required this.actual,
  });

  /// The JSON pointer of the refused value (`/sellerKey/sellerId`).
  final String path;

  /// What the boundary required at [path].
  final String expected;

  /// What the document actually carried, rendered for a human.
  final String actual;

  @override
  String toString() => '$path: expected $expected, got $actual';
}

/// The result of decoding untrusted wire data: either the typed value, or
/// every violation the decoder found.
///
/// Boundary validation does not throw: one pass reports ALL the refusals, so a
/// broken document costs one round trip to diagnose rather than one per field.
sealed class VendureWireResult<T> {
  const VendureWireResult();

  /// Whether this is a success.
  bool get isOk;

  /// The decoded value, or `null` on a refusal.
  T? get valueOrNull;

  /// Every refusal (empty on success).
  List<VendureWireViolation> get violations;

  /// The decoded value, or a [VendureBoundaryException] carrying [violations].
  T getOrThrow();
}

/// A successful wire decode.
final class VendureWireOk<T> extends VendureWireResult<T> {
  const VendureWireOk(this.value);

  final T value;

  @override
  bool get isOk => true;

  @override
  T? get valueOrNull => value;

  @override
  List<VendureWireViolation> get violations => const [];

  @override
  T getOrThrow() => value;
}

/// A refused wire decode carrying every violation found.
final class VendureWireErr<T> extends VendureWireResult<T> {
  const VendureWireErr(this.violations);

  @override
  final List<VendureWireViolation> violations;

  @override
  bool get isOk => false;

  @override
  T? get valueOrNull => null;

  @override
  T getOrThrow() => throw VendureBoundaryException(violations);
}

/// Thrown by [VendureWireResult.getOrThrow] when a decode was refused.
class VendureBoundaryException implements Exception {
  const VendureBoundaryException(this.violations);

  final List<VendureWireViolation> violations;

  @override
  String toString() =>
      'VendureBoundaryException: ${violations.map((v) => v.toString()).join('; ')}';
}

/// A single-object wire reader that accumulates refusals instead of throwing.
///
/// Each accessor answers `null` (or a sentinel) after recording a violation at
/// `<_basePath>/<key>`, so a `fromWire` runs its whole field list and reports
/// everything at once. The path is a JSON pointer: the root is `''` and every
/// nested reader is opened with the parent's pointer plus the field name.
final class VendureWireReader {
  VendureWireReader(this._wire, {this.path = ''});

  final Map<String, Object?> _wire;

  /// The JSON pointer of this reader's own object (the root is `''`).
  final String path;

  final List<VendureWireViolation> _violations = [];

  /// Every violation recorded so far.
  List<VendureWireViolation> get violations =>
      List<VendureWireViolation>.unmodifiable(_violations);

  /// Whether anything was refused.
  bool get hasErrors => _violations.isNotEmpty;

  /// Refuses [key] at `<_basePath>/<key>`.
  void refuse(String key, {required String expected, required Object? actual}) {
    _violations.add(
      VendureWireViolation(
        path: key.startsWith('/') ? '$path$key' : '$path/$key',
        expected: expected,
        actual: _describe(actual),
      ),
    );
  }

  /// Records a violation at an absolute pointer (the path the caller supplies
  /// is appended to this reader's base).
  void refuseAt(
    String pointer, {
    required String expected,
    required Object? actual,
  }) => _violations.add(
    VendureWireViolation(
      path: '$path$pointer',
      expected: expected,
      actual: _describe(actual),
    ),
  );

  /// A required, non-empty string at [key].
  String? requireString(String key) {
    final raw = _wire[key];
    if (raw is String && raw.isNotEmpty) {
      return raw;
    }
    refuse(key, expected: 'a non-empty String', actual: raw);
    return null;
  }

  /// An optional string; absent and `null` both answer `null` without a
  /// violation, a present non-string is refused.
  String? optionalString(String key) {
    final raw = _wire[key];
    if (raw == null) {
      return null;
    }
    if (raw is String) {
      return raw;
    }
    refuse(key, expected: 'a String', actual: raw);
    return null;
  }

  /// A required integer at [key] — a `double` is refused: money is minor
  /// units, and `129.99` is a major-unit amount that would silently truncate.
  int? requireInt(String key) {
    final raw = _wire[key];
    if (raw is int) {
      return raw;
    }
    refuse(key, expected: 'an int', actual: raw);
    return null;
  }

  /// A required ISO-8601 timestamp at [key], answered as a UTC instant so the
  /// instant survives the boundary without being silently re-zoned.
  DateTime? requireTimestamp(String key) {
    final raw = _wire[key];
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        return parsed.toUtc();
      }
    }
    refuse(key, expected: 'an ISO-8601 timestamp', actual: raw);
    return null;
  }

  /// A required ISO 4217 currency code at [key].
  String? requireCurrency(String key) {
    final raw = _wire[key];
    if (raw is String && _currencyPattern.hasMatch(raw)) {
      return raw;
    }
    refuse(key, expected: 'an ISO 4217 3-letter code', actual: raw);
    return null;
  }

  /// An optional ISO 4217 currency code at [key]; absent answers `null` without
  /// a violation, a present non-currency is refused.
  String? optionalCurrency(String key) {
    final raw = _wire[key];
    if (raw == null) {
      return null;
    }
    if (raw is String && _currencyPattern.hasMatch(raw)) {
      return raw;
    }
    refuse(key, expected: 'an ISO 4217 3-letter code', actual: raw);
    return null;
  }

  /// An optional ISO-8601 timestamp at [key]; absent answers `null` without a
  /// violation, a present unparseable value is refused.
  DateTime? optionalTimestamp(String key) {
    final raw = _wire[key];
    if (raw == null) {
      return null;
    }
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        return parsed.toUtc();
      }
    }
    refuse(key, expected: 'an ISO-8601 timestamp', actual: raw);
    return null;
  }

  /// A required nested object at [key], answered as its own reader rooted at
  /// `<_basePath>/<key>`.
  VendureWireReader? requireObject(String key) {
    final raw = _wire[key];
    if (raw is Map) {
      return VendureWireReader(
        Map<String, Object?>.from(raw),
        path: '$path/$key',
      );
    }
    refuse(key, expected: 'an object', actual: raw);
    return null;
  }

  /// A required list at [key].
  List<Object?>? requireList(String key) {
    final raw = _wire[key];
    if (raw is List) {
      return raw;
    }
    refuse(key, expected: 'a list', actual: raw);
    return null;
  }

  /// A required seller identity at [key] — both halves, each with its own
  /// pointer.
  SellerKey? requireSellerKey(String key) {
    final nested = requireObject(key);
    if (nested == null) {
      return null;
    }
    final channelId = nested.requireString('channelId');
    final sellerId = nested.requireString('sellerId');
    _violations.addAll(nested.violations);
    if (channelId == null || sellerId == null) {
      return null;
    }
    return SellerKey(channelId: channelId, sellerId: sellerId);
  }

  /// The wire's `/schemaVersion`, defaulting to [fallback] and refusing
  /// anything above [maxSupported].
  int? requireSchemaVersion({
    int fallback = canonicalSchemaVersion,
    int maxSupported = canonicalSchemaVersion,
  }) {
    final raw = _wire['schemaVersion'];
    if (raw == null) {
      return fallback;
    }
    if (raw is! int) {
      refuse('schemaVersion', expected: 'an int', actual: raw);
      return null;
    }
    if (raw > maxSupported) {
      refuse(
        'schemaVersion',
        expected: '<= $maxSupported (the versions this SDK reads)',
        actual: raw,
      );
      return null;
    }
    if (raw < 1) {
      refuse('schemaVersion', expected: '>= 1', actual: raw);
      return null;
    }
    return raw;
  }

  /// Merges [other]'s violations verbatim.
  ///
  /// [other] must have been opened with this reader's pointer as its base (as
  /// [requireObject] does), so its paths are already absolute — nothing is
  /// re-rooted here.
  void absorb(VendureWireReader other) => _violations.addAll(other.violations);

  /// Merges violations a nested decoder already rooted itself.
  void absorbViolations(Iterable<VendureWireViolation> violations) =>
      _violations.addAll(violations);

  /// Finishes the decode: [build] runs only when nothing was refused.
  VendureWireResult<T> finish<T>(T Function() build) =>
      hasErrors ? VendureWireErr<T>(violations) : VendureWireOk<T>(build());

  static final RegExp _currencyPattern = RegExp(r'^[A-Z]{3}$');

  static String _describe(Object? raw) {
    if (raw == null) {
      return 'nothing (absent or null)';
    }
    if (raw is String) {
      return raw;
    }
    if (raw is num) {
      return '$raw';
    }
    return '$raw (${raw.runtimeType})';
  }
}
