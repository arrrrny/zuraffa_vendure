import 'seller_key.dart';
import 'vendure_failure.dart';
import 'vendure_transport.dart';

/// A `__typename` the response carried that the caller's vocabulary does not
/// name — reported with its JSON pointer.
final class VendureUnknownTypename {
  const VendureUnknownTypename({required this.typename, required this.path});

  /// The unrecognized `__typename` value.
  final String typename;

  /// Where it appeared (`/activeOrder/__typename`).
  final String path;

  @override
  String toString() => "$typename at $path";
}

/// A successful dispatch: the decoded value plus the metadata the SDK must
/// not lose — which seller and currency the answer belongs to, the schema
/// version it was read under, when it was read, and whether it was partial.
final class VendureResult<T> {
  const VendureResult({
    required this.value,
    required this.sellerKey,
    required this.currency,
    required this.schemaVersion,
    required this.fetchedAt,
    this.partialErrors = const [],
    this.unknownTypenames = const [],
    this.attempts = 1,
  });

  /// The typed payload.
  final T value;

  /// The seller this answer is scoped to — preserved, never inferred.
  final SellerKey sellerKey;

  /// The currency the prices in [value] are denominated in.
  final String currency;

  /// The schema version the response was read under.
  final int schemaVersion;

  /// When the answer was read (the data source's clock).
  final DateTime fetchedAt;

  /// The envelope's errors, when the server answered with data AND errors.
  final List<VendureGraphQLError> partialErrors;

  /// Every `__typename` the response carried outside the caller's vocabulary.
  final List<VendureUnknownTypename> unknownTypenames;

  /// How many transport attempts the answer cost.
  final int attempts;

  /// Whether the answer is partial (data plus errors).
  bool get isPartial => partialErrors.isNotEmpty;

  @override
  String toString() =>
      'VendureResult(seller: $sellerKey, currency: $currency, '
      'version: $schemaVersion, partial: $isPartial, attempts: $attempts)';
}

/// The outcome of one dispatch: either a [VendureResult] or a
/// [VendureFailure] — never both, never a raw exception.
sealed class VendureOutcome<T> {
  const VendureOutcome();

  /// The result when this is a success.
  VendureResult<T>? get resultOrNull;

  /// The failure when this is a failure.
  VendureFailure? get failureOrNull;

  /// Collapses both branches into one value.
  R fold<R>({
    required R Function(VendureResult<T> result) onResult,
    required R Function(VendureFailure failure) onFailure,
  });
}

/// A successful dispatch.
final class VendureOk<T> extends VendureOutcome<T> {
  const VendureOk(this.result);

  /// The result.
  final VendureResult<T> result;

  @override
  VendureResult<T>? get resultOrNull => result;

  @override
  VendureFailure? get failureOrNull => null;

  @override
  R fold<R>({
    required R Function(VendureResult<T> result) onResult,
    required R Function(VendureFailure failure) onFailure,
  }) => onResult(result);
}

/// A failed dispatch.
final class VendureFailed<T> extends VendureOutcome<T> {
  const VendureFailed(this.failure);

  /// The failure.
  final VendureFailure failure;

  @override
  VendureResult<T>? get resultOrNull => null;

  @override
  VendureFailure? get failureOrNull => failure;

  @override
  R fold<R>({
    required R Function(VendureResult<T> result) onResult,
    required R Function(VendureFailure failure) onFailure,
  }) => onFailure(failure);
}
