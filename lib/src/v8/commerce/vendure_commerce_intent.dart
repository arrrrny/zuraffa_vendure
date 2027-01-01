import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'vendure_commerce_operation.dart';

part 'vendure_commerce_intent.zorphy.dart';

/// One typed commerce request: the operation it names, its GraphQL variables
/// and the idempotency key a mutating operation is deduplicated by.
///
/// The intent is the `ZfaUseCase` input (a Zorphy intent archetype), so every
/// commerce use case is `ZfaUseCase<VendureCommerceIntent, T>` and the
/// kernel's cancellation/`Result` contract applies unchanged.
/// The archetype declares itself replay-unsafe on purpose.
///
/// This getter is the type-level answer the WAL reads at dispatch
/// (`ZfaReplayDeclaringIntent.replaySafeOf`), and it cannot vary per request:
/// an unkeyed mutation journaled replayable would be re-sent after a crash.
/// The per-request answer [VendureCommerceIntentSemantics.isReplaySafe] stays
/// for the gateway's idempotency middleware, which sees the actual key.
@ZorphyIntent(replaySafe: false, discriminator: 'intentKind')
abstract class $VendureCommerceIntent {
  /// The operation this intent asks for.
  VendureCommerceOperation get operation;

  /// The document's variables.
  Map<String, Object?> get variables;

  /// A stable key for a mutating operation.
  ///
  /// Two intents with the same key are the same request: the idempotency
  /// middleware replays the first answer instead of sending the mutation
  /// twice (a retried checkout must not create two payments).
  String? get idempotencyKey;

  /// The envelope key to read, when it differs from the operation's own.
  String? get rootField;

  /// The document for a [VendureCommerceOperation.custom] intent.
  String? get customDocument;

  /// A kind override for a custom document (a mutation document rides
  /// [VendureCommerceOperation.custom] with this set).
  VendureCommerceKind? get kind;

  /// The GraphQL operation name for a custom document.
  ///
  /// Two custom documents share [VendureCommerceOperation.custom], so without
  /// this name logs and flight records cannot tell them apart.
  String? get operationName;

  /// Whether a cache-first use case must bypass its cache for this request.
  bool get refresh;
}

/// The positional convenience constructor every call site reads.
///
/// `replaySafe` is derived here, at construction, because it is a property of
/// the request's meaning: a query is always safe to replay, a mutation only
/// when its idempotency key makes a re-send a no-op.
VendureCommerceIntent vendureIntent(
  VendureCommerceOperation operation, {
  Map<String, Object?> variables = const {},
  String? idempotencyKey,
  String? rootField,
  String? customDocument,
  VendureCommerceKind? kind,
  String? operationName,
  bool refresh = false,
}) => VendureCommerceIntent(
  operation: operation,
  variables: variables,
  idempotencyKey: idempotencyKey,
  rootField: rootField,
  customDocument: customDocument,
  kind: kind,
  operationName: operationName,
  refresh: refresh,
);

/// An intent for a caller-supplied document (the custom-operations escape
/// hatch): [VendureCommerceOperation.custom] plus the real root field.
VendureCommerceIntent vendureCustomIntent({
  required String document,
  required String rootField,
  Map<String, Object?> variables = const {},
  String? idempotencyKey,
  VendureCommerceKind kind = VendureCommerceKind.query,
  String? operationName,
}) => vendureIntent(
  VendureCommerceOperation.custom,
  variables: variables,
  idempotencyKey: idempotencyKey,
  rootField: rootField,
  customDocument: document,
  kind: kind,
  operationName: operationName,
);

/// Decodes a persisted [VendureCommerceIntent] payload of either wire shape.
///
/// The pre-archetype shape wrote `operation`, `operationName`, `kind`,
/// `rootField`, `variables`, … but neither the `intentKind` discriminator nor
/// `refresh`, and the generated boundary codec requires both. Filling exactly
/// those two keys leaves every other field untouched and still runs the full
/// generated validation, so this is the decoder to register in the WAL
/// recovery registry for records written by either version.
VendureCommerceIntent vendureIntentFromWire(Map<String, Object?> wire) {
  final normalized = <String, Object?>{
    'intentKind': 'vendure_commerce_intent',
    'refresh': false,
    ...wire,
  };
  return VendureCommerceIntent.fromWire(normalized).fold(
    (intent) => intent,
    (error) => throw StateError('VendureCommerceIntent: $error'),
  );
}

/// The intent's derived semantics: everything that is a pure function of its
/// fields, kept off the archetype so no derived value is ever stored or
/// decoded from the wire.
extension VendureCommerceIntentSemantics on VendureCommerceIntent {
  /// The GraphQL document to execute.
  String get document => customDocument ?? operation.document;

  /// What kind of operation this intent is.
  VendureCommerceKind get effectiveKind => kind ?? operation.kind;

  /// The envelope key the payload rides, or `null` when the whole `data`
  /// object is the payload (a custom document that names no root field).
  String? get effectiveRootField {
    final override = rootField;
    if (override != null) {
      return override.isEmpty ? null : override;
    }
    return operation.rootField.isEmpty ? null : operation.rootField;
  }

  /// Whether this request is a mutation.
  bool get isMutation => effectiveKind == VendureCommerceKind.mutation;

  /// The operation name as logs and flight records should read it.
  String get effectiveOperationName => operationName ?? operation.name;

  /// Whether the intent can be queued while offline.
  bool get isOfflineQueueable => operation.offlineQueueable;

  /// Whether the same intent may be replayed after a crash without a second
  /// side effect (queries yes; mutations only when they carry an idempotency
  /// key).
  ///
  /// The archetype's own `replaySafe` is the type-level declaration; this is
  /// the per-request answer the gateway and the outbox act on.
  bool get isReplaySafe => !isMutation || idempotencyKey != null;

  /// A one-line description for logs: the operation and, when present, the
  /// idempotency key.
  String describe() =>
      'VendureCommerceIntent($effectiveOperationName'
      '${idempotencyKey == null ? '' : ', key: $idempotencyKey'})';
}

/// A consumer-authored GraphQL operation for [VendureCustomOperations]: the
/// typed escape hatch.
///
/// [V] is the variables type, [D] the decoded payload type. [encodeVariables]
/// turns [variables] into the JSON map the transport sends, and [decode] turns
/// the envelope's payload into [D] at the boundary. The transport's own
/// `GraphqlOperation` from `package:zuraffa_graphql` is a different type — this
/// one carries typed `variables`, an encoder and a root-field `decode`.
final class VendureGraphqlOperation<V, D> {
  const VendureGraphqlOperation({
    required this.document,
    required this.variables,
    required this.encodeVariables,
    required this.decode,
    this.rootField,
    this.operationName,
  });

  /// The document to execute.
  final String document;

  /// The typed variables.
  final V variables;

  /// Encodes [variables] as the transport's JSON map.
  final Map<String, Object?> Function(V variables) encodeVariables;

  /// Decodes the payload at the wire boundary.
  final D Function(Map<String, Object?> data) decode;

  /// The envelope key the payload rides; `null` when [decode] takes the whole
  /// `data` object.
  final String? rootField;

  /// A name for logs and flight records.
  final String? operationName;

  @override
  String toString() =>
      'VendureGraphqlOperation(${operationName ?? rootField ?? 'anonymous'})';
}
