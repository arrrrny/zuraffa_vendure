import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart' show zfaCanonicalDigest;

import 'vendure_commerce_operation.dart';

/// One typed commerce request: the operation it names, its GraphQL variables
/// and the idempotency key a mutating operation is deduplicated by.
///
/// The intent is the `ZfaUseCase` input (it implements [ZorphyIntentBase]), so
/// every commerce use case is `ZfaUseCase<VendureCommerceIntent, T>` and the
/// kernel's cancellation/`Result` contract applies unchanged.
final class VendureCommerceIntent
    implements ZorphyIntentBase, ZorphyWireEncodable, ZorphyIntentDigestible {
  const VendureCommerceIntent(
    this.operation, {
    this.variables = const {},
    this.idempotencyKey,
    this.rootField,
    this.customDocument,
    this.kind,
    this.operationName,
    this.refresh = false,
  });

  /// An intent for a caller-supplied document (the custom-operations escape
  /// hatch): [VendureCommerceOperation.custom] plus the real root field.
  const VendureCommerceIntent.custom({
    required String document,
    required String rootField,
    Map<String, Object?> variables = const {},
    String? idempotencyKey,
    VendureCommerceKind kind = VendureCommerceKind.query,
    String? operationName,
  }) : this(
         VendureCommerceOperation.custom,
         variables: variables,
         idempotencyKey: idempotencyKey,
         rootField: rootField,
         customDocument: document,
         kind: kind,
         operationName: operationName,
       );

  /// The operation this intent asks for.
  final VendureCommerceOperation operation;

  /// The document's variables.
  final Map<String, Object?> variables;

  /// A stable key for a mutating operation.
  ///
  /// Two intents with the same key are the same request: the idempotency
  /// middleware replays the first answer instead of sending the mutation
  /// twice (a retried checkout must not create two payments).
  final String? idempotencyKey;

  /// The envelope key to read, when it differs from the operation's own.
  final String? rootField;

  /// The document for a [VendureCommerceOperation.custom] intent.
  final String? customDocument;

  /// A kind override for a custom document (a mutation document rides
  /// [VendureCommerceOperation.custom] with this set).
  final VendureCommerceKind? kind;

  /// The GraphQL operation name for a custom document.
  ///
  /// Two custom documents share [VendureCommerceOperation.custom], so without
  /// this name logs and flight records cannot tell them apart.
  final String? operationName;

  /// Whether a cache-first use case must bypass its cache for this request.
  final bool refresh;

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
  bool get replaySafe => !isMutation || idempotencyKey != null;

  @override
  String toString() =>
      'VendureCommerceIntent($effectiveOperationName'
      '${idempotencyKey == null ? '' : ', key: $idempotencyKey'})';

  /// The wire form the flight recorder redacts and stores.
  @override
  Map<String, Object?> toWire() => <String, Object?>{
    'operation': operation.name,
    'operationName': effectiveOperationName,
    'kind': effectiveKind.name,
    'rootField': effectiveRootField,
    'variables': variables,
    if (customDocument != null) 'customDocument': customDocument,
    if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
  };

  /// The canonical digest of this intent's meaning.
  ///
  /// Two intents for the same operation, root field, variables and
  /// idempotency key digest identically, so a replay is recognized by what the
  /// request means, never by the object's identity.
  @override
  String intentDigest() => zfaCanonicalDigest(<String, Object?>{
    'operation': operation.name,
    'rootField': effectiveRootField,
    'variables': variables,
    'idempotencyKey': idempotencyKey,
  });
}

/// A consumer-generated GraphQL operation: the typed escape hatch.
///
/// [V] is the variables type, [D] the decoded payload type. [encodeVariables]
/// turns [variables] into the JSON map the transport sends, and [decode] turns
/// the envelope's payload into [D] at the boundary.
final class GraphqlOperation<V, D> {
  const GraphqlOperation({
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
      'GraphqlOperation(${operationName ?? rootField ?? 'anonymous'})';
}
