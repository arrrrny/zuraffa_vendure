// Pins what rides the GraphQL `operationName` field of a commerce request:
// a built-in document declares its own operation name (`GetProducts`), so the
// enum's log label (`products`) must never be sent as the operation name —
// Vendure rejects a mismatch with HTTP 500 "Invalid AST Node: undefined.".
import 'package:test/test.dart';
import 'package:vendure/vendure.dart' hide GraphqlOperation;
import 'package:vendure/vendure.dart' as vendure_api;
import 'package:zorphy_annotation/zorphy_annotation.dart'
    show BoundaryErr, BoundaryOk;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart'
    show GraphqlOperation, GraphqlPort, GraphqlResponseEnvelope;

/// A port that records the operation name of every call and answers one
/// scripted payload.
final class _RecordingPort implements GraphqlPort {
  String? operationName;

  Map<String, Object?> response = const <String, Object?>{};

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) async {
    operationName = operation.operationName;
    final decoded = operation.decodeData(response);
    return switch (decoded) {
      BoundaryOk<TData>(:final value) =>
        Ok<GraphqlResponseEnvelope<TData>, AppFailure>(
          GraphqlResponseEnvelope<TData>(data: value),
        ),
      BoundaryErr<TData>(:final violations, :final targetType) =>
        Err<GraphqlResponseEnvelope<TData>, AppFailure>(
          AppFailure.boundaryViolation(
            message: 'payload did not decode to $targetType',
            violations: violations,
          ),
        ),
    };
  }

  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) => Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>.empty();
}

void main() {
  test('a built-in operation sends no GraphQL operationName', () async {
    final port = _RecordingPort()
      ..response = <String, Object?>{
        'products': <String, Object?>{'items': <Object?>[], 'totalItems': 0},
      };
    final commerce = VendureCommerce.create(port: port);

    final result = await commerce.catalog.getProducts(
      const VendureCommerceIntent(VendureCommerceOperation.products),
      ZfaContext.root(),
    );

    expect(result, isA<Ok<VendurePage<Product>, AppFailure>>());
    expect(
      port.operationName,
      isNull,
      reason:
          'the document declares GetProducts; the enum name products is a '
          'log label, not an operation name',
    );
  });

  test('a custom operation forwards its explicit operationName', () async {
    final port = _RecordingPort()
      ..response = <String, Object?>{
        'products': <String, Object?>{'totalItems': 0},
      };
    final commerce = VendureCommerce.create(port: port);

    final result = await commerce.custom
        .query<Map<String, Object?>, Map<String, Object?>>(
          vendure_api.GraphqlOperation<
            Map<String, Object?>,
            Map<String, Object?>
          >(
            document: 'query CustomProducts { products { totalItems } }',
            variables: const <String, Object?>{},
            encodeVariables: (variables) => variables,
            decode: (payload) => payload,
            rootField: 'products',
            operationName: 'CustomProducts',
          ),
          ZfaContext.root(),
        );

    expect(result, isA<Ok<Map<String, Object?>, AppFailure>>());
    expect(port.operationName, 'CustomProducts');
  });
}
