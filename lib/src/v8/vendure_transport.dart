import '../domain/datasources/vendure_datasource.dart';
import 'vendure_intent.dart';

/// One GraphQL error entry from the response envelope.
final class VendureGraphQLError {
  const VendureGraphQLError({
    required this.message,
    this.path = const [],
    this.extensions = const {},
  });

  /// The server's message.
  final String message;

  /// The response path the error belongs to (`['activeOrder', 'state']`).
  final List<String> path;

  /// Vendor extensions (`code`, `exception`, …).
  final Map<String, Object?> extensions;

  @override
  String toString() =>
      'VendureGraphQLError($message${path.isEmpty ? '' : ' at ${path.join('.')}'})';
}

/// The untyped answer of a transport: the envelope's `data`, its `errors`, and
/// whatever HTTP context the response exposed.
///
/// This is the v8 wire truth — a response can carry BOTH `data` and `errors`
/// (the partial-data case that a throwing port cannot express), or neither
/// (the malformed case that used to surface as a cast error).
final class VendureRawResponse {
  const VendureRawResponse({
    this.data,
    this.errors = const [],
    this.statusCode = 200,
    this.contentType = 'application/json',
    this.bodyExcerpt,
    this.isWellFormed = true,
  });

  /// A response whose body could not be read as a GraphQL envelope at all —
  /// an HTML challenge page, a truncated body, a `data` that is not an object.
  const VendureRawResponse.malformed({
    int statusCode = 502,
    String? contentType,
    String? bodyExcerpt,
  }) : this(
         statusCode: statusCode,
         contentType: contentType,
         bodyExcerpt: bodyExcerpt,
         isWellFormed: false,
       );

  /// The envelope's `data` object, when there was one.
  final Map<String, Object?>? data;

  /// The envelope's `errors` entries (empty on a clean response).
  final List<VendureGraphQLError> errors;

  /// The HTTP status code.
  final int statusCode;

  /// The response content-type.
  final String? contentType;

  /// A length-capped excerpt of the body, for the malformed case.
  final String? bodyExcerpt;

  /// Whether the body could be read as a GraphQL envelope.
  final bool isWellFormed;

  /// Whether the server answered with data.
  bool get hasData => data != null;

  /// Whether the server reported errors.
  bool get hasErrors => errors.isNotEmpty;

  /// Whether the answer carries data AND errors — the partial-data case.
  bool get isPartial => hasData && hasErrors;
}

/// A transport-level failure: the request never produced a GraphQL envelope
/// (connection reset, TLS failure, gateway error, non-2xx).
///
/// [isRetryable] is the transport's own verdict: connection-level failures and
/// 5xx are retryable, a 4xx is not (repeating it cannot help).
class VendureTransportException implements Exception {
  const VendureTransportException(
    this.message, {
    this.cause,
    this.isRetryable = true,
    this.statusCode,
  });

  final String message;
  final Object? cause;
  final bool isRetryable;
  final int? statusCode;

  @override
  String toString() =>
      'VendureTransportException: $message'
      '${statusCode == null ? '' : ' [HTTP $statusCode]'}';
}

/// The v8 transport seam: execute one intent, answer the raw envelope.
///
/// Deliberately narrower than the 7.x [VendureDataSource]: the transport does
/// not decode, does not enforce cancellation and does not retry — the v8
/// data source owns those, once, for every transport (issue #19).
abstract interface class VendureTransport {
  /// Executes [intent] and answers the raw response.
  Future<VendureRawResponse> send(VendureIntent intent);
}

/// Adapts the 7.x [VendureDataSource] port onto the v8 [VendureTransport]
/// seam, so an existing `GraphQLVendureDataSource` keeps working behind the v8
/// intents/results surface without a rewrite.
///
/// Decoding stays with the caller: the port's typed decode is bypassed here
/// (the intent's payload is taken as the extracted value) and the v8 data
/// source applies its own boundary.
final class VendurePortTransport implements VendureTransport {
  const VendurePortTransport({required this.port});

  /// The 7.x port this transport rides.
  final VendureDataSource port;

  @override
  Future<VendureRawResponse> send(VendureIntent intent) async {
    final variables = Map<String, dynamic>.from(intent.variables);
    try {
      final Object? payload;
      switch (intent.kind) {
        case VendureIntentKind.query:
          payload = await port.query<Object?>(
            intent.document,
            variables: variables,
            headers: intent.headers,
            expectedDataType: intent.expectedDataType,
          );
        case VendureIntentKind.mutation:
          payload = await port.mutate<Object?>(
            intent.document,
            variables: variables,
            headers: intent.headers,
            expectedDataType: intent.expectedDataType,
          );
        case VendureIntentKind.list:
          payload = await port.queryList<Object?>(
            intent.document,
            variables: variables,
            headers: intent.headers,
            expectedDataType: intent.expectedDataType,
          );
        case VendureIntentKind.subscription:
          // The 7.x port's subscription is a Stream; a Future-shaped transport
          // cannot represent it. The v8 data source answers this intent with a
          // named failure rather than pretending the stream was a value.
          throw const VendureTransportException(
            'The 7.x port has no single-value subscription seam',
            isRetryable: false,
          );
      }
      return VendureRawResponse(
        data: {intent.expectedDataType ?? intent.operation: payload},
      );
    } on VendureDataSourceException catch (error) {
      throw VendureTransportException(
        error.message,
        cause: error,
        statusCode: error.statusCode,
        isRetryable: error.statusCode == null || error.statusCode! >= 500,
      );
    }
  }
}
