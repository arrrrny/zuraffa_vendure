import 'package:zuraffa_core/runtime.dart';

import 'vendure_commerce_decode.dart';
import 'vendure_commerce_gateway.dart';
import 'vendure_commerce_intent.dart';
import 'vendure_commerce_operation.dart';
import 'vendure_commerce_usecase.dart';

/// The typed escape hatch: a consumer's own generated
/// [VendureGraphqlOperation] runs through the same gateway, middleware and
/// failure mapping as every built-in operation.
///
/// This is the one surface where the document is the caller's: the SDK
/// validates the envelope, decodes at the caller's boundary and never
/// inspects the document.
final class VendureCustomOperations {
  /// Wires the escape hatch over [gateway].
  const VendureCustomOperations({required this.gateway});

  /// The network path every custom operation runs through.
  final VendureCommerceGateway gateway;

  /// Runs a consumer-authored query.
  Future<Result<D, AppFailure>> query<V, D>(
    VendureGraphqlOperation<V, D> operation,
    ZfaContext context, {
    String? idempotencyKey,
  }) => _run(
    operation,
    context,
    kind: VendureCommerceKind.query,
    idempotencyKey: idempotencyKey,
  );

  /// Runs a consumer-authored mutation.
  Future<Result<D, AppFailure>> mutate<V, D>(
    VendureGraphqlOperation<V, D> operation,
    ZfaContext context, {
    String? idempotencyKey,
  }) => _run(
    operation,
    context,
    kind: VendureCommerceKind.mutation,
    idempotencyKey: idempotencyKey,
  );

  Future<Result<D, AppFailure>> _run<V, D>(
    VendureGraphqlOperation<V, D> operation,
    ZfaContext context, {
    required VendureCommerceKind kind,
    String? idempotencyKey,
  }) {
    final rootField = operation.rootField;
    final useCase = VendureCommerceUseCase<D>(
      gateway: gateway,
      operation: VendureCommerceOperation.custom,
      decode: (payload) => operation.decode(
        rootField == null
            ? payload
            : commerceObject(payload[rootField], path: '/$rootField'),
      ),
    );
    return useCase(
      vendureCustomIntent(
        document: operation.document,
        rootField: rootField ?? '',
        variables: operation.encodeVariables(operation.variables),
        idempotencyKey: idempotencyKey,
        kind: kind,
        operationName: operation.operationName,
      ),
      context,
    );
  }
}
