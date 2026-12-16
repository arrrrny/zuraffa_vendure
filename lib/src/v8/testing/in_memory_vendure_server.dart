import '../vendure_intent.dart';
import '../vendure_transport.dart';

/// An in-memory Vendure shop answering intents from seeded root-field values.
///
/// Every root field is set with [set] and answered verbatim, so a test can
/// serve a real entity wire map (`ProductMockData.single().toWire()`), an
/// error-union branch (`{'__typename': 'InsufficientStockError', …}`) or
/// `null` (an anonymous session's `activeCustomer`) without a schema.
///
/// When [requiredToken] is set, a request whose `authorization` header does
/// not carry it answers `401` with a GraphQL error envelope — the deterministic
/// auth-rotation scenario.
final class InMemoryVendureServer {
  final Map<String, Object?> _data = <String, Object?>{};

  /// The bearer token the server accepts, or `null` for an open server.
  String? requiredToken;

  /// How many intents the server answered.
  int calls = 0;

  /// Seeds the answer for [rootField].
  void set(String rootField, Object? value) => _data[rootField] = value;

  /// The seeded answer for [rootField].
  Object? get(String rootField) => _data[rootField];

  /// Forgets every seeded answer.
  void clear() => _data.clear();

  /// Answers [intent] from the seeded data.
  VendureRawResponse handle(VendureIntent intent) {
    calls++;
    final expected = requiredToken;
    if (expected != null) {
      final header = intent.headers['authorization'];
      if (header != 'Bearer $expected') {
        return VendureRawResponse(
          statusCode: 401,
          errors: const <VendureGraphQLError>[
            VendureGraphQLError(message: 'Unauthorized'),
          ],
          isWellFormed: true,
        );
      }
    }
    final rootField = intent.expectedDataType;
    if (rootField == null) {
      return VendureRawResponse(data: Map<String, Object?>.of(_data));
    }
    if (!_data.containsKey(rootField)) {
      return VendureRawResponse(data: <String, Object?>{rootField: null});
    }
    return VendureRawResponse(
      data: <String, Object?>{rootField: _data[rootField]},
    );
  }
}
