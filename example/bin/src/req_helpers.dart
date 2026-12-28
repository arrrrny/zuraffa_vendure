import 'package:vendure/vendure.dart' hide GraphqlOperation;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

final RegExp sha256Hex = RegExp(r'^[0-9a-f]{64}$');

const ZfaMarketContext usMarket = ZfaMarketContext(
  languageTag: 'en-US',
  countryCode: 'US',
  currencyCode: 'USD',
  timeZoneId: 'America/New_York',
  isRtl: false,
);

const ZfaMarketContext trMarket = ZfaMarketContext(
  languageTag: 'tr-TR',
  countryCode: 'TR',
  currencyCode: 'TRY',
  timeZoneId: 'Europe/Istanbul',
  isRtl: false,
);

const ZfaMarketContext deMarket = ZfaMarketContext(
  languageTag: 'de-AT',
  countryCode: 'AT',
  currencyCode: 'EUR',
  timeZoneId: 'Europe/Vienna',
  isRtl: false,
);

final class ReqCounts {
  int passed = 0;
  int workaround = 0;
  int blocked = 0;
}

Future<void> runReq(
  String id,
  String title,
  ReqCounts counts,
  Future<String?> Function() body,
) async {
  final statusNote = await body();
  if (statusNote == null) {
    counts.passed++;
    print('[PASS] $id: $title');
  } else if (statusNote.startsWith('WORKAROUND ')) {
    counts.workaround++;
    print('[$statusNote] $id: $title');
  } else if (statusNote.startsWith('BLOCKED ')) {
    counts.blocked++;
    print('[$statusNote] $id: $title');
  } else {
    counts.passed++;
    print('[PASS] $id: $title ($statusNote)');
  }
}

void expectTrue(bool condition, [String message = '']) {
  if (!condition) {
    throw StateError('Assertion failed: $message');
  }
}

/// Structural equality for the JSON shapes the example asserts on: Dart's
/// `List`, `Map` and `Set` compare by identity, so two equal literals differ.
bool deepEq(Object? a, Object? b) {
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!deepEq(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !deepEq(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is Set && b is Set) {
    return a.length == b.length && a.containsAll(b);
  }
  return a == b;
}

void expectEq<T>(T actual, T expected, [String message = '']) {
  if (!deepEq(actual, expected)) {
    throw StateError(
      'Assertion failed: $message (expected: $expected, actual: $actual)',
    );
  }
}

void expectThrows<T extends Object>(
  void Function() action, [
  String message = '',
]) {
  try {
    action();
  } on T {
    return;
  }
  throw StateError('Assertion failed: expected $T — $message');
}

Future<void> expectThrowsAsync<T extends Object>(
  Future<void> Function() action, [
  String message = '',
]) async {
  try {
    await action();
  } on T {
    return;
  }
  throw StateError('Assertion failed: expected $T — $message');
}

T unwrapOk<T>(Result<T, AppFailure> result, String label) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw StateError(
    '$label expected Ok, got Err(${failure.runtimeType}: ${failure.code} ${failure.message})',
  ),
};

/// Captures the typed failure [action] raises, failing the run when it does not.
AppFailure raisedFailure(void Function() action, String label) {
  try {
    action();
  } on AppFailure catch (failure) {
    return failure;
  }
  throw StateError('Assertion failed: $label expected an AppFailure');
}

AppFailure unwrapErr<T>(Result<T, AppFailure> result, String label) =>
    switch (result) {
      Ok<T, AppFailure>(:final value) => throw StateError(
        '$label expected Err, got Ok($value)',
      ),
      Err<T, AppFailure>(:final failure) => failure,
    };

T unwrapBoundaryOk<T>(
  ZorphyBoundaryResult<T> result,
  String label,
) => switch (result) {
  BoundaryOk<T>(:final value) => value,
  BoundaryErr<T>(:final targetType, :final violations) => throw StateError(
    '$label expected BoundaryOk<$targetType>, got violations: '
    '${violations.map((v) => '${v.path}: expected ${v.expected}, got ${v.actual}').join('; ')}',
  ),
};

BoundaryErr<T> unwrapBoundaryErr<T>(
  ZorphyBoundaryResult<T> result,
  String label,
) => switch (result) {
  BoundaryOk<T>(:final value) => throw StateError(
    '$label expected BoundaryErr, got BoundaryOk($value)',
  ),
  final BoundaryErr<T> err => err,
};

void checkOperationDescriptor<V, D>(
  GraphqlOperation<V, D> op, {
  required String name,
  required String document,
  required String apqHash,
  required V sampleVariables,
  required Map<String, Object?> Function(Map<String, Object?> encoded)
  sampleResponseBuilder,
}) {
  expectTrue(document.trim().isNotEmpty, '$name document must be non-empty');
  expectTrue(op.document == document, '$name op.document matches constant');
  expectTrue(
    sha256Hex.hasMatch(apqHash),
    '$name apqHash must be 64-char lowercase hex (got $apqHash)',
  );
  final encoded = op.encode(sampleVariables);
  expectTrue(
    encoded.isNotEmpty || sampleVariables is Map,
    '$name variables encode',
  );
  final decoded = op.decodeData(sampleResponseBuilder(encoded));
  unwrapBoundaryOk(decoded, '$name valid decode');
  // Invalid payload must return BoundaryErr, never throw.
  unwrapBoundaryErr(
    op.decodeData(const <String, Object?>{'__invalid__': true}),
    '$name invalid decode',
  );
}

void checkEmptyResponseOperation<D>(
  GraphqlOperation<Map<String, Object?>, D> op, {
  required String name,
  required String document,
  required String apqHash,
  required Map<String, Object?> validData,
}) {
  expectTrue(document.trim().isNotEmpty, '$name document must be non-empty');
  expectTrue(op.document == document, '$name op.document matches constant');
  expectTrue(
    sha256Hex.hasMatch(apqHash),
    '$name apqHash must be 64-char lowercase hex (got $apqHash)',
  );
  final encoded = op.encode(const <String, Object?>{});
  expectEq(encoded.length, 0, '$name empty variables encode');
  unwrapBoundaryOk(op.decodeData(validData), '$name valid decode');
  unwrapBoundaryErr(
    op.decodeData(const <String, Object?>{'__invalid__': true}),
    '$name invalid decode',
  );
}

VendureRequest makeRequest(String document) =>
    VendureRequest(kind: VendureOperationKind.query, document: document);
