import 'package:zuraffa_core/runtime.dart';

import 'fake_graphql_port.dart';

/// An in-memory Vendure shop answering calls from seeded root-field values.
///
/// Every root field is set with [set] and answered verbatim, so a test can
/// serve a real entity wire map (`ProductMockData.single().toWire()`), an
/// error-union branch (`{'__typename': 'InsufficientStockError', …}`) or
/// `null` (an anonymous session's `activeCustomer`) without a schema.
///
/// When [requiredToken] is set, a call whose caller token does not carry it
/// answers a typed unauthenticated failure — the deterministic auth-rotation
/// scenario.
final class InMemoryVendureServer {
  final Map<String, Object?> _data = <String, Object?>{};

  /// The bearer token the server accepts, or `null` for an open server.
  String? requiredToken;

  /// How many calls the server answered.
  int calls = 0;

  /// Seeds the answer for [rootField].
  void set(String rootField, Object? value) => _data[rootField] = value;

  /// Seeds an explicit `null` for [rootField] — the legitimate "the server
  /// answered null" case (an anonymous session's `activeCustomer`, an empty
  /// cart's `activeOrder`). An UNSEEDED root is not null: it is a missing
  /// script and fails as `vendure.fake_unscripted`, like FakeGraphqlPort.
  void seedNull(String rootField) => _data[rootField] = null;

  /// The seeded answer for [rootField].
  Object? get(String rootField) => _data[rootField];

  /// Forgets every seeded answer.
  void clear() => _data.clear();

  /// Answers [call] from the seeded data.
  ///
  /// Throws a typed [AppFailure] for a rejected credential or an unseeded
  /// root field; the port turns it into an `Err`.
  Map<String, Object?> handle(FakeGraphqlCall call) {
    calls++;
    final expected = requiredToken;
    if (expected != null && call.token != expected) {
      throw AppFailure.unauthenticated(
        message: 'Unauthorized',
        code: 'UNAUTHORIZED',
        provider: 'vendure',
      );
    }
    final rootField = call.rootField;
    if (rootField == null) {
      return Map<String, Object?>.of(_data);
    }
    if (!_data.containsKey(rootField)) {
      throw AppFailure.notFound(
        message:
            'InMemoryVendureServer has no seed for "$rootField" '
            '(use set(rootField, wire) or seedNull(rootField) for a legitimate null)',
        code: 'vendure.fake_unscripted',
      );
    }
    return <String, Object?>{rootField: _data[rootField]};
  }
}
