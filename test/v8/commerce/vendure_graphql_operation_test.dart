import 'package:test/test.dart';
import 'package:vendure/v8.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

/// Issue #115: the vendure custom-document type must not share its name with
/// the transport's `GraphqlOperation` from `package:zuraffa_graphql`. A
/// consumer importing both barrels must be able to name both unqualified.
/// Before the rename the vendure barrel exported `GraphqlOperation`, so any
/// such import was `ambiguous_import` and the vendure type had to be `hide`n
/// wherever the transport type was also named. The vendure type is now
/// `VendureGraphqlOperation`; the transport keeps `GraphqlOperation`.
void main() {
  group('custom-document operation beside the transport type', () {
    test('both names resolve and keep their own shapes', () {
      // The transport's own class (package:zuraffa_graphql) — unchanged, and
      // the one the vendure client executes with.
      final transport =
          GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
            document: 'query Ping { ping }',
            decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
          );
      expect(transport.document, 'query Ping { ping }');
      expect(
        transport.decodeData(const <String, Object?>{'ping': 'pong'}),
        isA<BoundaryOk<Map<String, Object?>>>(),
      );

      // The vendure custom-document type, by its new name — carries typed
      // `variables` and a root-field `decode`, which the transport type does
      // not have, so the two stay distinct.
      final custom = VendureGraphqlOperation<Map<String, Object?>, String>(
        document: 'query Ping { ping }',
        variables: const <String, Object?>{},
        encodeVariables: (variables) => variables,
        decode: (data) => '${data['ping']}',
        rootField: 'ping',
        operationName: 'Ping',
      );
      expect(custom.variables, const <String, Object?>{});
      expect(
        custom.encodeVariables(custom.variables),
        const <String, Object?>{},
      );
      expect(custom.decode(const <String, Object?>{'ping': 'pong'}), 'pong');
      expect(custom.rootField, 'ping');
      expect(custom.operationName, 'Ping');
      expect(custom.toString(), 'VendureGraphqlOperation(Ping)');
    });
  });
}
