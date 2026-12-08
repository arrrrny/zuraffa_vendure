import 'vendure_context.dart';
import 'vendure_wire.dart';

/// The v8 failure family — every way an intent can fail, as one sealed type.
///
/// A caller switches on the variants instead of matching message strings: a
/// cancellation is not a timeout, a malformed gateway page is not a retryable
/// transport blip, and an unknown `__typename` is not a boundary violation.
sealed class VendureFailure {
  const VendureFailure();

  /// A human-readable diagnosis.
  String get message;

  /// Whether repeating the SAME intent can plausibly succeed.
  bool get isRetryable;
}

/// The scope was cancelled before or during the request.
final class VendureCancelledFailure extends VendureFailure {
  const VendureCancelledFailure([this.reason]);

  /// The reason the caller supplied, when there was one.
  final String? reason;

  @override
  String get message => reason == null ? 'Cancelled' : 'Cancelled: $reason';

  @override
  bool get isRetryable => false;
}

/// The request outlived its scope's deadline.
final class VendureDeadlineFailure extends VendureFailure {
  const VendureDeadlineFailure(this.deadline);

  /// The deadline that passed.
  final VendureDeadline deadline;

  @override
  String get message =>
      'Deadline exceeded at ${deadline.expiresAt.toIso8601String()}';

  @override
  bool get isRetryable => false;
}

/// The response could not be read as a GraphQL envelope at all.
final class VendureMalformedGraphQLFailure extends VendureFailure {
  const VendureMalformedGraphQLFailure({
    required this.detail,
    this.statusCode,
    this.contentType,
    this.bodyExcerpt,
  });

  /// What was wrong with the body.
  final String detail;

  /// The HTTP status of the malformed response, when there was one.
  final int? statusCode;

  /// Its content-type (`text/html` on a challenge page).
  final String? contentType;

  /// A capped excerpt of the body.
  final String? bodyExcerpt;

  @override
  String get message => 'Malformed GraphQL response: $detail';

  @override
  bool get isRetryable => false;
}

/// The transport failed before producing an envelope.
final class VendureTransportFailure extends VendureFailure {
  const VendureTransportFailure({
    required this.message,
    this.cause,
    this.statusCode,
    this.isRetryable = false,
  });

  @override
  final String message;

  /// The underlying transport error.
  final Object? cause;

  /// The HTTP status, when a response existed.
  final int? statusCode;

  @override
  final bool isRetryable;
}

/// The response carried a `__typename` this SDK does not know.
///
/// The union dispatchers throw on an unknown server type; the v8 data source
/// NAMES it with its pointer instead, so a vendor's new type is a diagnosable
/// datum rather than a crash in a decoder.
final class VendureUnknownTypenameFailure extends VendureFailure {
  const VendureUnknownTypenameFailure({
    required this.typename,
    required this.path,
  });

  /// The unrecognized `__typename`.
  final String typename;

  /// Its JSON pointer in the response.
  final String path;

  @override
  String get message => "Unknown __typename '$typename' at $path";

  @override
  bool get isRetryable => false;
}

/// The decoded payload violated the wire boundary.
final class VendureBoundaryFailure extends VendureFailure {
  const VendureBoundaryFailure(this.violations);

  /// Every refusal, each with its exact pointer.
  final List<VendureWireViolation> violations;

  @override
  String get message =>
      'Boundary violations: ${violations.map((v) => v.toString()).join('; ')}';

  @override
  bool get isRetryable => false;
}
