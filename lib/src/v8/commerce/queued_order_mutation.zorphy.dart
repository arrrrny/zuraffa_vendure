// dart format width=80
part of 'queued_order_mutation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class QueuedOrderMutation
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  QueuedOrderMutation.fromTrusted({
    required this.id,
    required this.operation,
    Map<String, Object?>? variables,
    this.idempotencyKey,
    required this.queuedAtMillis,
  }) : variables = variables == null
           ? null
           : Map<String, Object?>.unmodifiable(variables);

  final String id;

  final String operation;

  final Map<String, Object?>? variables;

  final String? idempotencyKey;

  final int queuedAtMillis;

  static const QueuedOrderMutationLenses lenses = QueuedOrderMutationLenses();

  static const ZorphySingleKeyDescriptor<QueuedOrderMutation> descriptor =
      _QueuedOrderMutationDescriptor._();

  static const String idPointer = '/id';

  static const String operationPointer = '/operation';

  static const String variablesPointer = '/variables';

  static const String idempotencyKeyPointer = '/idempotencyKey';

  static const String queuedAtMillisPointer = '/queuedAtMillis';

  QueuedOrderMutationCopyWith get copyWith =>
      _QueuedOrderMutationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QueuedOrderMutation &&
        this.id == other.id &&
        this.operation == other.operation &&
        ZorphyCollections.equals(this.variables, other.variables) &&
        this.idempotencyKey == other.idempotencyKey &&
        this.queuedAtMillis == other.queuedAtMillis;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    operation,
    ZorphyCollections.hash(variables),
    idempotencyKey,
    queuedAtMillis,
  ]);

  @override
  String toString() =>
      'QueuedOrderMutation(id: ${id}, operation: ${operation}, variables: ${variables}, idempotencyKey: ${idempotencyKey}, queuedAtMillis: ${queuedAtMillis})';

  String get principalKey => id;

  static ZorphyBoundaryResult<QueuedOrderMutation> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<QueuedOrderMutation>(
        targetType: 'QueuedOrderMutation',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'id',
          'operation',
          'variables',
          'idempotencyKey',
          'queuedAtMillis',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_operation = rawMap['operation'];
    final String? _operation = _boundaryAs<String>(
      raw_operation,
      operationPointer,
      violations,
    );
    final Object? raw_variables = rawMap['variables'];
    Map<String, Object?>? _variables;
    if (raw_variables != null) {
      final map_variables = _boundaryObject(
        raw_variables,
        variablesPointer,
        violations,
      );
      if (map_variables != null) {
        final decoded_variables = <String, Object?>{};
        for (final entry in map_variables.entries) {
          final path_variables =
              variablesPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
          if (map_variables[entry.key] == null) {
            decoded_variables[entry.key] = null;
          } else {
            final element_variables = _boundaryAs<Object?>(
              map_variables[entry.key],
              path_variables,
              violations,
            );
            if (element_variables != null) {
              decoded_variables[entry.key] = element_variables;
            }
          }
        }
        _variables = decoded_variables;
      }
    }
    final Object? raw_idempotencyKey = rawMap['idempotencyKey'];
    String? _idempotencyKey;
    if (raw_idempotencyKey != null) {
      _idempotencyKey = _boundaryAs<String>(
        raw_idempotencyKey,
        idempotencyKeyPointer,
        violations,
      );
    }
    final Object? raw_queuedAtMillis = rawMap['queuedAtMillis'];
    final int? _queuedAtMillis = _boundaryAs<int>(
      raw_queuedAtMillis,
      queuedAtMillisPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<QueuedOrderMutation>(
        targetType: 'QueuedOrderMutation',
        violations: violations,
      );
    }
    return BoundaryOk<QueuedOrderMutation>(
      QueuedOrderMutation.fromTrusted(
        id: _id!,
        operation: _operation!,
        variables: _variables,
        idempotencyKey: _idempotencyKey,
        queuedAtMillis: _queuedAtMillis!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding QueuedOrderMutation',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['operation'] = this.operation;
    final _variables = this.variables;
    if (_variables != null) {
      map['variables'] = _variables;
    }
    final _idempotencyKey = this.idempotencyKey;
    if (_idempotencyKey != null) {
      map['idempotencyKey'] = _idempotencyKey;
    }
    map['queuedAtMillis'] = this.queuedAtMillis;
    return map;
  }

  static ZorphyBoundaryResult<QueuedOrderMutation> fromJson(
    Map<String, dynamic> json,
  ) {
    return QueuedOrderMutation.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [QueuedOrderMutation].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<QueuedOrderMutation, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<QueuedOrderMutation, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      operationPointer => ZorphyLens<QueuedOrderMutation, Object?>(
        path: operationPointer,
        get: (root) => root.operation,
        set: (root, value) => root.copyWith(operation: value as String),
      ),
      variablesPointer => ZorphyLens<QueuedOrderMutation, Object?>(
        path: variablesPointer,
        get: (root) => root.variables,
        set: (root, value) =>
            root.copyWith(variables: value as Map<String, Object?>?),
      ),
      idempotencyKeyPointer => ZorphyLens<QueuedOrderMutation, Object?>(
        path: idempotencyKeyPointer,
        get: (root) => root.idempotencyKey,
        set: (root, value) => root.copyWith(idempotencyKey: value as String?),
      ),
      queuedAtMillisPointer => ZorphyLens<QueuedOrderMutation, Object?>(
        path: queuedAtMillisPointer,
        get: (root) => root.queuedAtMillis,
        set: (root, value) => root.copyWith(queuedAtMillis: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class QueuedOrderMutationCopyWith {
  QueuedOrderMutation call({
    String? id,
    String? operation,
    Object? variables = _sentinel,
    Object? idempotencyKey = _sentinel,
    int? queuedAtMillis,
  });
}

final class _QueuedOrderMutationCopyWith
    implements QueuedOrderMutationCopyWith {
  const _QueuedOrderMutationCopyWith(this._value);

  final QueuedOrderMutation _value;

  @override
  QueuedOrderMutation call({
    Object? id,
    Object? operation,
    Object? variables = _sentinel,
    Object? idempotencyKey = _sentinel,
    Object? queuedAtMillis,
  }) {
    _value;
    return QueuedOrderMutation.fromTrusted(
      id: id == null ? _value.id : id as String,
      operation: operation == null ? _value.operation : operation as String,
      variables: _zorphyCopyWithIdentical(variables, _sentinel)
          ? _value.variables
          : variables as Map<String, Object?>?,
      idempotencyKey: _zorphyCopyWithIdentical(idempotencyKey, _sentinel)
          ? _value.idempotencyKey
          : idempotencyKey as String?,
      queuedAtMillis: queuedAtMillis == null
          ? _value.queuedAtMillis
          : queuedAtMillis as int,
    );
  }
}

final class QueuedOrderMutationPatch
    implements ZorphyPatch<QueuedOrderMutation> {
  QueuedOrderMutationPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> operation = const PatchValue.unchanged(),
    PatchValue<Map<String, Object?>?> variables = const PatchValue.unchanged(),
    PatchValue<String?> idempotencyKey = const PatchValue.unchanged(),
    PatchValue<int> queuedAtMillis = const PatchValue.unchanged(),
  }) : id = id,
       operation = operation,
       variables = variables,
       idempotencyKey = idempotencyKey,
       queuedAtMillis = queuedAtMillis;

  final PatchValue<String> id;

  final PatchValue<String> operation;

  final PatchValue<Map<String, Object?>?> variables;

  final PatchValue<String?> idempotencyKey;

  final PatchValue<int> queuedAtMillis;

  QueuedOrderMutationPatch withId(String value) {
    return QueuedOrderMutationPatch(
      id: PatchValue.set(value),
      operation: this.operation,
      variables: this.variables,
      idempotencyKey: this.idempotencyKey,
      queuedAtMillis: this.queuedAtMillis,
    );
  }

  QueuedOrderMutationPatch withOperation(String value) {
    return QueuedOrderMutationPatch(
      id: this.id,
      operation: PatchValue.set(value),
      variables: this.variables,
      idempotencyKey: this.idempotencyKey,
      queuedAtMillis: this.queuedAtMillis,
    );
  }

  QueuedOrderMutationPatch withVariables(Map<String, Object?>? value) {
    return QueuedOrderMutationPatch(
      id: this.id,
      operation: this.operation,
      variables: PatchValue.set(value),
      idempotencyKey: this.idempotencyKey,
      queuedAtMillis: this.queuedAtMillis,
    );
  }

  QueuedOrderMutationPatch withIdempotencyKey(String? value) {
    return QueuedOrderMutationPatch(
      id: this.id,
      operation: this.operation,
      variables: this.variables,
      idempotencyKey: PatchValue.set(value),
      queuedAtMillis: this.queuedAtMillis,
    );
  }

  QueuedOrderMutationPatch withQueuedAtMillis(int value) {
    return QueuedOrderMutationPatch(
      id: this.id,
      operation: this.operation,
      variables: this.variables,
      idempotencyKey: this.idempotencyKey,
      queuedAtMillis: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged &&
        operation.isUnchanged &&
        variables.isUnchanged &&
        idempotencyKey.isUnchanged &&
        queuedAtMillis.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? QueuedOrderMutation.idPointer
            : '${QueuedOrderMutation.idPointer}$pointer',
      );
    }
    for (final pointer in this.operation.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? QueuedOrderMutation.operationPointer
            : '${QueuedOrderMutation.operationPointer}$pointer',
      );
    }
    for (final pointer in this.variables.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? QueuedOrderMutation.variablesPointer
            : '${QueuedOrderMutation.variablesPointer}$pointer',
      );
    }
    for (final pointer in this.idempotencyKey.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? QueuedOrderMutation.idempotencyKeyPointer
            : '${QueuedOrderMutation.idempotencyKeyPointer}$pointer',
      );
    }
    for (final pointer in this.queuedAtMillis.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? QueuedOrderMutation.queuedAtMillisPointer
            : '${QueuedOrderMutation.queuedAtMillisPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  QueuedOrderMutation apply(covariant QueuedOrderMutation target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      operation: this.operation.isUnchanged
          ? target.operation
          : this.operation.valueOrNull,
      variables: this.variables.isUnchanged
          ? target.variables
          : this.variables.valueOrNull,
      idempotencyKey: this.idempotencyKey.isUnchanged
          ? target.idempotencyKey
          : this.idempotencyKey.valueOrNull,
      queuedAtMillis: this.queuedAtMillis.isUnchanged
          ? target.queuedAtMillis
          : this.queuedAtMillis.valueOrNull,
    );
  }

  @override
  QueuedOrderMutationPatch compose(ZorphyPatch<QueuedOrderMutation> next) {
    if (next.isEmpty) return this;
    if (next is! QueuedOrderMutationPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'QueuedOrderMutationPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return QueuedOrderMutationPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      operation: next.operation.isUnchanged ? this.operation : next.operation,
      variables: next.variables.isUnchanged ? this.variables : next.variables,
      idempotencyKey: next.idempotencyKey.isUnchanged
          ? this.idempotencyKey
          : next.idempotencyKey,
      queuedAtMillis: next.queuedAtMillis.isUnchanged
          ? this.queuedAtMillis
          : next.queuedAtMillis,
    );
  }

  @override
  QueuedOrderMutationPatch invert(QueuedOrderMutation before) {
    return QueuedOrderMutationPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      operation: this.operation.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.operation),
      variables: this.variables.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.variables),
      idempotencyKey: this.idempotencyKey.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.idempotencyKey),
      queuedAtMillis: this.queuedAtMillis.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.queuedAtMillis),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.operation.isSet) wire['operation'] = this.operation.valueOrNull;
    if (this.variables.isSet)
      wire['variables'] = this.variables.valueOrNull?.map(
        (key, value) => MapEntry(key, value),
      );
    if (this.idempotencyKey.isSet)
      wire['idempotencyKey'] = this.idempotencyKey.valueOrNull;
    if (this.queuedAtMillis.isSet)
      wire['queuedAtMillis'] = this.queuedAtMillis.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'QueuedOrderMutation',
      'patchKind': 'QueuedOrderMutation',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static QueuedOrderMutationPatch diff(
    QueuedOrderMutation previous,
    QueuedOrderMutation next,
  ) {
    if (identical(previous, next)) return QueuedOrderMutationPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_operation = previous.operation != next.operation
        ? PatchValue<String>.set(next.operation)
        : const PatchValue<String>.unchanged();
    final patch_variables =
        !zorphyCollectionEquals(previous.variables, next.variables)
        ? PatchValue<Map<String, Object?>?>.set(next.variables)
        : const PatchValue<Map<String, Object?>?>.unchanged();
    final patch_idempotencyKey = previous.idempotencyKey != next.idempotencyKey
        ? PatchValue<String?>.set(next.idempotencyKey)
        : const PatchValue<String?>.unchanged();
    final patch_queuedAtMillis = previous.queuedAtMillis != next.queuedAtMillis
        ? PatchValue<int>.set(next.queuedAtMillis)
        : const PatchValue<int>.unchanged();
    return QueuedOrderMutationPatch(
      id: patch_id,
      operation: patch_operation,
      variables: patch_variables,
      idempotencyKey: patch_idempotencyKey,
      queuedAtMillis: patch_queuedAtMillis,
    );
  }

  static ZorphyBoundaryResult<QueuedOrderMutationPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<String>? operationValue;
    if (ops != null && ops.containsKey('operation')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['operation'],
        '$prefix/operation',
        violations,
      );
      operationValue = (() {
        final operationDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/operation',
          violations,
        );
        return operationDecoded == null
            ? null
            : PatchValue<String>.set(operationDecoded);
      })();
    }
    PatchValue<Map<String, Object?>?>? variablesValue;
    if (ops != null && ops.containsKey('variables')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['variables'],
        '$prefix/variables',
        violations,
      );
      variablesValue = (() {
        if (rawValue == null)
          return PatchValue<Map<String, Object?>?>.set(null);
        final variablesDecoded = ZorphyPatchWire.mapValue<String, Object?>(
          rawValue,
          '$prefix/variables',
          violations,
          decodeKey: (key, keyPath, violations) =>
              ZorphyPatchWire.as<String>(key, keyPath, violations),
          decodeValue: (entry, entryPath, violations) => (entry == null
              ? null
              : ZorphyPatchWire.as<Object>(entry, entryPath, violations)),
        );
        return variablesDecoded == null
            ? null
            : PatchValue<Map<String, Object?>?>.set(variablesDecoded);
      })();
    }
    PatchValue<String?>? idempotencyKeyValue;
    if (ops != null && ops.containsKey('idempotencyKey')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['idempotencyKey'],
        '$prefix/idempotencyKey',
        violations,
      );
      idempotencyKeyValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final idempotencyKeyDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/idempotencyKey',
          violations,
        );
        return idempotencyKeyDecoded == null
            ? null
            : PatchValue<String?>.set(idempotencyKeyDecoded);
      })();
    }
    PatchValue<int>? queuedAtMillisValue;
    if (ops != null && ops.containsKey('queuedAtMillis')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['queuedAtMillis'],
        '$prefix/queuedAtMillis',
        violations,
      );
      queuedAtMillisValue = (() {
        final queuedAtMillisDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/queuedAtMillis',
          violations,
        );
        return queuedAtMillisDecoded == null
            ? null
            : PatchValue<int>.set(queuedAtMillisDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<QueuedOrderMutationPatch>(
        targetType: 'QueuedOrderMutationPatch',
        violations: violations,
      );
    }
    return BoundaryOk<QueuedOrderMutationPatch>(
      QueuedOrderMutationPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        operation: operationValue ?? const PatchValue<String>.unchanged(),
        variables:
            variablesValue ??
            const PatchValue<Map<String, Object?>?>.unchanged(),
        idempotencyKey:
            idempotencyKeyValue ?? const PatchValue<String?>.unchanged(),
        queuedAtMillis:
            queuedAtMillisValue ?? const PatchValue<int>.unchanged(),
      ),
    );
  }
}

class QueuedOrderMutationMockData {
  QueuedOrderMutationMockData._();

  static QueuedOrderMutation single({int seed = 0, int depth = 0}) {
    return QueuedOrderMutation.fromTrusted(
      id: 'id-${seed}',
      operation: 'operation-${seed}',
      variables: {},
      idempotencyKey: 'idempotencykey-${seed}',
      queuedAtMillis: seed % 97 + 468,
    );
  }

  static QueuedOrderMutation? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<QueuedOrderMutation> list({int count = 10}) {
    return List<QueuedOrderMutation>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static QueuedOrderMutationPatch samplePatch() {
    var patch = QueuedOrderMutationPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withOperation('operation-${0}');
    patch = patch.withVariables({});
    patch = patch.withIdempotencyKey('idempotencykey-${0}');
    patch = patch.withQueuedAtMillis(0 % 97 + 468);
    return patch;
  }
}

class QueuedOrderMutationWireFixtures {
  QueuedOrderMutationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return QueuedOrderMutationMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('operation'));
    maps.add(Map<String, Object?>.of(base)..['operation'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['variables'] = 'not-a-map');
    maps.add(Map<String, Object?>.of(base)..['idempotencyKey'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('queuedAtMillis'));
    maps.add(Map<String, Object?>.of(base)..['queuedAtMillis'] = 'not-an-int');
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [QueuedOrderMutation] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `QueuedOrderMutation.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class QueuedOrderMutationLenses {
  const QueuedOrderMutationLenses();

  ZorphyLens<QueuedOrderMutation, String> get id =>
      const ZorphyLens<QueuedOrderMutation, String>(
        path: QueuedOrderMutation.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(QueuedOrderMutation root) => root.id;

  static QueuedOrderMutation _setId(QueuedOrderMutation root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<QueuedOrderMutation, String> get operation =>
      const ZorphyLens<QueuedOrderMutation, String>(
        path: QueuedOrderMutation.operationPointer,
        get: _getOperation,
        set: _setOperation,
      );

  static String _getOperation(QueuedOrderMutation root) => root.operation;

  static QueuedOrderMutation _setOperation(
    QueuedOrderMutation root,
    String value,
  ) => root.copyWith(operation: value);

  ZorphyLens<QueuedOrderMutation, Map<String, Object?>?> get variables =>
      const ZorphyLens<QueuedOrderMutation, Map<String, Object?>?>(
        path: QueuedOrderMutation.variablesPointer,
        get: _getVariables,
        set: _setVariables,
      );

  static Map<String, Object?>? _getVariables(QueuedOrderMutation root) =>
      root.variables;

  static QueuedOrderMutation _setVariables(
    QueuedOrderMutation root,
    Map<String, Object?>? value,
  ) => root.copyWith(variables: value);

  ZorphyLens<QueuedOrderMutation, String?> get idempotencyKey =>
      const ZorphyLens<QueuedOrderMutation, String?>(
        path: QueuedOrderMutation.idempotencyKeyPointer,
        get: _getIdempotencyKey,
        set: _setIdempotencyKey,
      );

  static String? _getIdempotencyKey(QueuedOrderMutation root) =>
      root.idempotencyKey;

  static QueuedOrderMutation _setIdempotencyKey(
    QueuedOrderMutation root,
    String? value,
  ) => root.copyWith(idempotencyKey: value);

  ZorphyLens<QueuedOrderMutation, int> get queuedAtMillis =>
      const ZorphyLens<QueuedOrderMutation, int>(
        path: QueuedOrderMutation.queuedAtMillisPointer,
        get: _getQueuedAtMillis,
        set: _setQueuedAtMillis,
      );

  static int _getQueuedAtMillis(QueuedOrderMutation root) =>
      root.queuedAtMillis;

  static QueuedOrderMutation _setQueuedAtMillis(
    QueuedOrderMutation root,
    int value,
  ) => root.copyWith(queuedAtMillis: value);
}

/// Typed field descriptors over [QueuedOrderMutation] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `QueuedOrderMutationFields.all`.
abstract final class QueuedOrderMutationFields {
  static const ZorphyField<QueuedOrderMutation, String> id =
      ZorphyField<QueuedOrderMutation, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: QueuedOrderMutation.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<QueuedOrderMutation, String> operation =
      ZorphyField<QueuedOrderMutation, String>(
        name: 'operation',
        jsonKey: 'operation',
        pointer: QueuedOrderMutation.operationPointer,
        get: _getOperation,
        set: _setOperation,
      );

  static const ZorphyField<QueuedOrderMutation, Map<String, Object?>?>
  variables = ZorphyField<QueuedOrderMutation, Map<String, Object?>?>(
    name: 'variables',
    jsonKey: 'variables',
    pointer: QueuedOrderMutation.variablesPointer,
    get: _getVariables,
    set: _setVariables,
  );

  static const ZorphyField<QueuedOrderMutation, String?> idempotencyKey =
      ZorphyField<QueuedOrderMutation, String?>(
        name: 'idempotencyKey',
        jsonKey: 'idempotencyKey',
        pointer: QueuedOrderMutation.idempotencyKeyPointer,
        get: _getIdempotencyKey,
        set: _setIdempotencyKey,
      );

  static const ZorphyField<QueuedOrderMutation, int> queuedAtMillis =
      ZorphyField<QueuedOrderMutation, int>(
        name: 'queuedAtMillis',
        jsonKey: 'queuedAtMillis',
        pointer: QueuedOrderMutation.queuedAtMillisPointer,
        get: _getQueuedAtMillis,
        set: _setQueuedAtMillis,
      );

  static final List<ZorphyField<QueuedOrderMutation, Object?>> all =
      List.unmodifiable([
        id.asObject,
        operation.asObject,
        variables.asObject,
        idempotencyKey.asObject,
        queuedAtMillis.asObject,
      ]);

  static String _getId(QueuedOrderMutation root) => root.id;

  static QueuedOrderMutation _setId(QueuedOrderMutation root, String value) =>
      root.copyWith(id: value);

  static String _getOperation(QueuedOrderMutation root) => root.operation;

  static QueuedOrderMutation _setOperation(
    QueuedOrderMutation root,
    String value,
  ) => root.copyWith(operation: value);

  static Map<String, Object?>? _getVariables(QueuedOrderMutation root) =>
      root.variables;

  static QueuedOrderMutation _setVariables(
    QueuedOrderMutation root,
    Map<String, Object?>? value,
  ) => root.copyWith(variables: value);

  static String? _getIdempotencyKey(QueuedOrderMutation root) =>
      root.idempotencyKey;

  static QueuedOrderMutation _setIdempotencyKey(
    QueuedOrderMutation root,
    String? value,
  ) => root.copyWith(idempotencyKey: value);

  static int _getQueuedAtMillis(QueuedOrderMutation root) =>
      root.queuedAtMillis;

  static QueuedOrderMutation _setQueuedAtMillis(
    QueuedOrderMutation root,
    int value,
  ) => root.copyWith(queuedAtMillis: value);
}

/// The reflection-free descriptor for [QueuedOrderMutation] (issue #251).
final class _QueuedOrderMutationDescriptor
    implements
        ZorphySingleKeyDescriptor<QueuedOrderMutation>,
        ZorphyPatchWireDecodable<QueuedOrderMutation>,
        ZorphyKeyMapDigestible<QueuedOrderMutation>,
        ZorphySingleKeyDigestible<QueuedOrderMutation> {
  const _QueuedOrderMutationDescriptor._();

  String get typeName {
    return 'QueuedOrderMutation';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<QueuedOrderMutation, Object?>> get principalKeyFields {
    return [
      Field<QueuedOrderMutation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<QueuedOrderMutation, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(QueuedOrderMutation entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(QueuedOrderMutation entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'QueuedOrderMutation',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(QueuedOrderMutation entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(QueuedOrderMutation entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: QueuedOrderMutation.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'QueuedOrderMutation',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<QueuedOrderMutation, Object?>> get fields {
    return [
      Field<QueuedOrderMutation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<QueuedOrderMutation, Object?>(
        'operation',
        (entity) => entity.operation,
        (entity, value) => entity.copyWith(operation: value as String),
      ),
      Field<QueuedOrderMutation, Object?>(
        'variables',
        (entity) => entity.variables,
        (entity, value) =>
            entity.copyWith(variables: value as Map<String, Object?>?),
      ),
      Field<QueuedOrderMutation, Object?>(
        'idempotencyKey',
        (entity) => entity.idempotencyKey,
        (entity, value) => entity.copyWith(idempotencyKey: value as String?),
      ),
      Field<QueuedOrderMutation, Object?>(
        'queuedAtMillis',
        (entity) => entity.queuedAtMillis,
        (entity, value) => entity.copyWith(queuedAtMillis: value as int),
      ),
    ];
  }

  List<ZorphyIndex<QueuedOrderMutation>> get indexes {
    return const <ZorphyIndex<QueuedOrderMutation>>[];
  }

  ZorphyPatch<QueuedOrderMutation> diff(
    QueuedOrderMutation previous,
    QueuedOrderMutation next,
  ) {
    return QueuedOrderMutationPatch.diff(previous, next);
  }

  QueuedOrderMutation applyPatch(
    QueuedOrderMutation entity,
    ZorphyPatch<QueuedOrderMutation> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(QueuedOrderMutation entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<QueuedOrderMutation> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return QueuedOrderMutation.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<QueuedOrderMutation>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return QueuedOrderMutationPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<QueuedOrderMutation>>>(
          (value) => BoundaryOk<ZorphyPatch<QueuedOrderMutation>>(value),
          (error) => BoundaryErr<ZorphyPatch<QueuedOrderMutation>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(QueuedOrderMutation entity) {
    return entity.id;
  }

  Field<QueuedOrderMutation, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<QueuedOrderMutation> a,
    ZorphyPatch<QueuedOrderMutation> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<QueuedOrderMutation> composePatches(
    ZorphyPatch<QueuedOrderMutation> base,
    ZorphyPatch<QueuedOrderMutation> next,
  ) {
    return base.compose(next);
  }
}
