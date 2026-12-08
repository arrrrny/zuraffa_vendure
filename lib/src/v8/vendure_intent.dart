/// What kind of operation an intent asks the transport to execute.
enum VendureIntentKind {
  /// A single-object query.
  query,

  /// A mutation.
  mutation,

  /// A query whose payload is a list.
  list,

  /// A subscription (a stream of events).
  subscription,
}

/// A typed outbound intent: the document, its variables and headers, and the
/// envelope key the payload rides — the v8 replacement for the stringly
/// `query(document, variables:)` call.
///
/// The intent is a value: it is built once, dispatched through one
/// `VendureV8DataSource.execute` and named in every log line by [operation],
/// so a retry, a cancellation and a partial response all refer to the same
/// identifiable unit of work (issue #19).
sealed class VendureIntent {
  const VendureIntent({
    required this.operation,
    required this.document,
    this.variables = const {},
    this.headers = const {},
    this.expectedDataType,
  });

  /// The operation name — the key a transport scripts, logs and retries by.
  final String operation;

  /// The GraphQL document to execute.
  final String document;

  /// The document's variables.
  final Map<String, Object?> variables;

  /// Request-scoped headers (auth, channel token, language).
  final Map<String, String> headers;

  /// The envelope key the payload rides, when the document's root field name
  /// differs from [operation] or the envelope has several root fields.
  final String? expectedDataType;

  /// Which kind of operation this is.
  VendureIntentKind get kind;

  @override
  String toString() => '${kind.name}($operation)';
}

/// A query intent — one object out of one root field.
final class VendureQueryIntent extends VendureIntent {
  const VendureQueryIntent({
    required super.operation,
    required super.document,
    super.variables,
    super.headers,
    super.expectedDataType,
  });

  @override
  VendureIntentKind get kind => VendureIntentKind.query;
}

/// A mutation intent.
final class VendureMutationIntent extends VendureIntent {
  const VendureMutationIntent({
    required super.operation,
    required super.document,
    super.variables,
    super.headers,
    super.expectedDataType,
  });

  @override
  VendureIntentKind get kind => VendureIntentKind.mutation;
}

/// A list-query intent — the payload is a list under one root field.
final class VendureListIntent extends VendureIntent {
  const VendureListIntent({
    required super.operation,
    required super.document,
    super.variables,
    super.headers,
    super.expectedDataType,
  });

  @override
  VendureIntentKind get kind => VendureIntentKind.list;
}

/// A subscription intent — the transport answers with a stream.
final class VendureSubscriptionIntent extends VendureIntent {
  const VendureSubscriptionIntent({
    required super.operation,
    required super.document,
    super.variables,
    super.headers,
    super.expectedDataType,
  });

  @override
  VendureIntentKind get kind => VendureIntentKind.subscription;
}

/// One recorded dispatch — what a transport actually received.
final class VendureIntentRecord {
  const VendureIntentRecord({
    required this.operation,
    required this.document,
    required this.kind,
    required this.variables,
  });

  final String operation;
  final String document;
  final VendureIntentKind kind;
  final Map<String, Object?> variables;

  @override
  String toString() => 'VendureIntentRecord(${kind.name} $operation)';
}
