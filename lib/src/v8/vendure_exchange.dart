import 'package:meta/meta.dart';

/// What kind of GraphQL operation a request is.
enum VendureOperationKind { query, mutation, subscription }

/// One outbound GraphQL request, as it travels through the interceptor chain.
///
/// It is immutable: an interceptor returns an enriched copy, so the request a
/// caller built is never mutated under it and the chain is replayed exactly.
@immutable
final class VendureRequest {
  const VendureRequest({
    required this.kind,
    required this.document,
    this.operationName,
    this.variables = const <String, Object?>{},
    this.headers = const <String, String>{},
  });

  /// Query, mutation or subscription.
  final VendureOperationKind kind;

  /// The GraphQL document.
  final String document;

  /// The operation to run when [document] carries several.
  final String? operationName;

  /// The document's variables.
  final Map<String, Object?> variables;

  /// Request headers accumulated by the interceptor chain.
  final Map<String, String> headers;

  /// A copy with [variables] / [headers] merged over this request's.
  VendureRequest copyWith({
    Map<String, Object?>? variables,
    Map<String, String>? headers,
  }) => VendureRequest(
    kind: kind,
    document: document,
    operationName: operationName,
    variables: <String, Object?>{...this.variables, ...?variables},
    headers: <String, String>{...this.headers, ...?headers},
  );

  @override
  String toString() => 'VendureRequest(${kind.name})';
}

/// One GraphQL error entry from the response envelope.
@immutable
final class VendureGraphqlError {
  const VendureGraphqlError(
    this.message, {
    this.path = const <Object?>[],
    this.extensions = const <String, Object?>{},
  });

  /// The server's message.
  final String message;

  /// The response path the error belongs to (`['activeOrder', 'state']`).
  final List<Object?> path;

  /// Vendor extensions (`code`, `exception`, …).
  final Map<String, Object?> extensions;

  /// The Vendure/GraphQL error code, when the server sent one.
  ///
  /// Total: a non-string [code] (e.g. an int from a malformed envelope) yields
  /// `null` instead of throwing a `TypeError`, so a malformed envelope can
  /// never escape as a raw error (issue #112).
  String? get code {
    final code = extensions['code'];
    return code is String ? code : null;
  }

  @override
  String toString() =>
      'VendureGraphqlError(${code ?? 'unknown'}: $message'
      '${path.isEmpty ? '' : ' at ${path.join('.')}'})';
}

/// One inbound GraphQL response, as the interceptor chain sees it.
///
/// A response can carry data AND errors (the partial-data case), or neither
/// (the malformed case) — the type says exactly what arrived instead of
/// collapsing both into a throw.
@immutable
final class VendureResponse {
  const VendureResponse({
    this.data = const <String, Object?>{},
    this.errors = const <VendureGraphqlError>[],
    this.headers = const <String, String>{},
    this.statusCode = 200,
  });

  /// The envelope's `data` object (empty when the server sent none).
  final Map<String, Object?> data;

  /// The envelope's `errors` entries (empty on a clean response).
  final List<VendureGraphqlError> errors;

  /// Lower-cased response headers, so `vendure-auth-token` is found whatever
  /// case the server sent.
  final Map<String, String> headers;

  /// The HTTP status code.
  final int statusCode;

  /// Whether the answer carries data and errors at once.
  bool get isPartial => data.isNotEmpty && errors.isNotEmpty;

  @override
  String toString() =>
      'VendureResponse(HTTP $statusCode, ${data.length} field(s), '
      '${errors.length} error(s))';
}
