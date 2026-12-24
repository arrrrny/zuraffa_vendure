// dart format width=80
part of 'vendure_commerce_intent.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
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

/// Typed lenses over [VendureCommerceIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VendureCommerceIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VendureCommerceIntentLenses {
  const VendureCommerceIntentLenses();

  ZorphyLens<VendureCommerceIntent, VendureCommerceOperation> get operation =>
      const ZorphyLens<VendureCommerceIntent, VendureCommerceOperation>(
        path: VendureCommerceIntent.operationPointer,
        get: _getOperation,
        set: _setOperation,
      );

  static VendureCommerceOperation _getOperation(VendureCommerceIntent root) =>
      root.operation;

  static VendureCommerceIntent _setOperation(
    VendureCommerceIntent root,
    VendureCommerceOperation value,
  ) => root.copyWith(operation: value);

  ZorphyLens<VendureCommerceIntent, Map<String, Object?>> get variables =>
      const ZorphyLens<VendureCommerceIntent, Map<String, Object?>>(
        path: VendureCommerceIntent.variablesPointer,
        get: _getVariables,
        set: _setVariables,
      );

  static Map<String, Object?> _getVariables(VendureCommerceIntent root) =>
      root.variables;

  static VendureCommerceIntent _setVariables(
    VendureCommerceIntent root,
    Map<String, Object?> value,
  ) => root.copyWith(variables: value);

  ZorphyLens<VendureCommerceIntent, String?> get idempotencyKey =>
      const ZorphyLens<VendureCommerceIntent, String?>(
        path: VendureCommerceIntent.idempotencyKeyPointer,
        get: _getIdempotencyKey,
        set: _setIdempotencyKey,
      );

  static String? _getIdempotencyKey(VendureCommerceIntent root) =>
      root.idempotencyKey;

  static VendureCommerceIntent _setIdempotencyKey(
    VendureCommerceIntent root,
    String? value,
  ) => root.copyWith(idempotencyKey: value);

  ZorphyLens<VendureCommerceIntent, String?> get rootField =>
      const ZorphyLens<VendureCommerceIntent, String?>(
        path: VendureCommerceIntent.rootFieldPointer,
        get: _getRootField,
        set: _setRootField,
      );

  static String? _getRootField(VendureCommerceIntent root) => root.rootField;

  static VendureCommerceIntent _setRootField(
    VendureCommerceIntent root,
    String? value,
  ) => root.copyWith(rootField: value);

  ZorphyLens<VendureCommerceIntent, String?> get customDocument =>
      const ZorphyLens<VendureCommerceIntent, String?>(
        path: VendureCommerceIntent.customDocumentPointer,
        get: _getCustomDocument,
        set: _setCustomDocument,
      );

  static String? _getCustomDocument(VendureCommerceIntent root) =>
      root.customDocument;

  static VendureCommerceIntent _setCustomDocument(
    VendureCommerceIntent root,
    String? value,
  ) => root.copyWith(customDocument: value);

  ZorphyLens<VendureCommerceIntent, VendureCommerceKind?> get kind =>
      const ZorphyLens<VendureCommerceIntent, VendureCommerceKind?>(
        path: VendureCommerceIntent.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static VendureCommerceKind? _getKind(VendureCommerceIntent root) => root.kind;

  static VendureCommerceIntent _setKind(
    VendureCommerceIntent root,
    VendureCommerceKind? value,
  ) => root.copyWith(kind: value);

  ZorphyLens<VendureCommerceIntent, String?> get operationName =>
      const ZorphyLens<VendureCommerceIntent, String?>(
        path: VendureCommerceIntent.operationNamePointer,
        get: _getOperationName,
        set: _setOperationName,
      );

  static String? _getOperationName(VendureCommerceIntent root) =>
      root.operationName;

  static VendureCommerceIntent _setOperationName(
    VendureCommerceIntent root,
    String? value,
  ) => root.copyWith(operationName: value);

  ZorphyLens<VendureCommerceIntent, bool> get refresh =>
      const ZorphyLens<VendureCommerceIntent, bool>(
        path: VendureCommerceIntent.refreshPointer,
        get: _getRefresh,
        set: _setRefresh,
      );

  static bool _getRefresh(VendureCommerceIntent root) => root.refresh;

  static VendureCommerceIntent _setRefresh(
    VendureCommerceIntent root,
    bool value,
  ) => root.copyWith(refresh: value);
}

final class VendureCommerceIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  VendureCommerceIntent({
    required this.operation,
    required Map<String, Object?> variables,
    this.idempotencyKey,
    this.rootField,
    this.customDocument,
    this.kind,
    this.operationName,
    required this.refresh,
  }) : variables = Map<String, Object?>.unmodifiable(variables);

  final VendureCommerceOperation operation;

  final Map<String, Object?> variables;

  final String? idempotencyKey;

  final String? rootField;

  final String? customDocument;

  final VendureCommerceKind? kind;

  final String? operationName;

  final bool refresh;

  static const ZorphyIntentDescriptor<VendureCommerceIntent> descriptor =
      _VendureCommerceIntentDescriptor._();

  static const VendureCommerceIntentLenses lenses =
      VendureCommerceIntentLenses();

  static const String operationPointer = '/operation';

  static const String variablesPointer = '/variables';

  static const String idempotencyKeyPointer = '/idempotencyKey';

  static const String rootFieldPointer = '/rootField';

  static const String customDocumentPointer = '/customDocument';

  static const String kindPointer = '/kind';

  static const String operationNamePointer = '/operationName';

  static const String refreshPointer = '/refresh';

  static ZorphyBoundaryResult<VendureCommerceIntent> fromWire(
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
      return BoundaryErr<VendureCommerceIntent>(
        targetType: 'VendureCommerceIntent',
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
    final Object? tag = rawMap['intentKind'];
    if (tag != 'vendure_commerce_intent') {
      violations.add(
        FieldViolation(
          path: '/intentKind',
          expected: 'vendure_commerce_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'operation',
          'variables',
          'idempotencyKey',
          'rootField',
          'customDocument',
          'kind',
          'operationName',
          'refresh',
          'intentKind',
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
    final Object? raw_operation = rawMap['operation'];
    final VendureCommerceOperation? _operation =
        ZorphyPatchWire.enumByName<VendureCommerceOperation>(
          VendureCommerceOperation.values,
          raw_operation,
          '/operation',
          violations,
        );
    final Object? raw_variables = rawMap['variables'];
    Map<String, Object?>? _variables;
    final map_variables = _boundaryObject(
      raw_variables,
      '/variables',
      violations,
    );
    if (map_variables != null) {
      final decoded_variables = <String, Object?>{};
      for (final entry in map_variables.entries) {
        final path_variables =
            '/variables' + '/' + ZorphyPatchWire.pointerToken(entry.key);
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
    final Object? raw_idempotencyKey = rawMap['idempotencyKey'];
    String? _idempotencyKey;
    if (raw_idempotencyKey != null) {
      _idempotencyKey = _boundaryAs<String>(
        raw_idempotencyKey,
        '/idempotencyKey',
        violations,
      );
    }
    final Object? raw_rootField = rawMap['rootField'];
    String? _rootField;
    if (raw_rootField != null) {
      _rootField = _boundaryAs<String>(raw_rootField, '/rootField', violations);
    }
    final Object? raw_customDocument = rawMap['customDocument'];
    String? _customDocument;
    if (raw_customDocument != null) {
      _customDocument = _boundaryAs<String>(
        raw_customDocument,
        '/customDocument',
        violations,
      );
    }
    final Object? raw_kind = rawMap['kind'];
    VendureCommerceKind? _kind;
    if (raw_kind != null) {
      _kind = ZorphyPatchWire.enumByName<VendureCommerceKind>(
        VendureCommerceKind.values,
        raw_kind,
        '/kind',
        violations,
      );
    }
    final Object? raw_operationName = rawMap['operationName'];
    String? _operationName;
    if (raw_operationName != null) {
      _operationName = _boundaryAs<String>(
        raw_operationName,
        '/operationName',
        violations,
      );
    }
    final Object? raw_refresh = rawMap['refresh'];
    final bool? _refresh = _boundaryAs<bool>(
      raw_refresh,
      '/refresh',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<VendureCommerceIntent>(
        targetType: 'VendureCommerceIntent',
        violations: violations,
      );
    }
    return BoundaryOk<VendureCommerceIntent>(
      VendureCommerceIntent(
        operation: _operation!,
        variables: _variables!,
        idempotencyKey: _idempotencyKey,
        rootField: _rootField,
        customDocument: _customDocument,
        kind: _kind,
        operationName: _operationName,
        refresh: _refresh!,
      ),
    );
  }

  String get intentName => r'VendureCommerceIntent';

  bool get replaySafe => false;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'intentKind': 'vendure_commerce_intent',
      'operation': this.operation.name,
      'variables': this.variables,
      'idempotencyKey': (() {
        final _idempotencyKey = this.idempotencyKey;
        return _idempotencyKey == null ? null : _idempotencyKey;
      })(),
      'rootField': (() {
        final _rootField = this.rootField;
        return _rootField == null ? null : _rootField;
      })(),
      'customDocument': (() {
        final _customDocument = this.customDocument;
        return _customDocument == null ? null : _customDocument;
      })(),
      'kind': (() {
        final _kind = this.kind;
        return _kind == null ? null : _kind.name;
      })(),
      'operationName': (() {
        final _operationName = this.operationName;
        return _operationName == null ? null : _operationName;
      })(),
      'refresh': this.refresh,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'operation': this.operation.name,
    'variables': this.variables,
    'idempotencyKey': (() {
      final _idempotencyKey = this.idempotencyKey;
      return _idempotencyKey == null ? null : _idempotencyKey;
    })(),
    'rootField': (() {
      final _rootField = this.rootField;
      return _rootField == null ? null : _rootField;
    })(),
    'customDocument': (() {
      final _customDocument = this.customDocument;
      return _customDocument == null ? null : _customDocument;
    })(),
    'kind': (() {
      final _kind = this.kind;
      return _kind == null ? null : _kind.name;
    })(),
    'operationName': (() {
      final _operationName = this.operationName;
      return _operationName == null ? null : _operationName;
    })(),
    'refresh': this.refresh,
  });

  VendureCommerceIntentCopyWith get copyWith =>
      _VendureCommerceIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is VendureCommerceIntent &&
        this.operation == other.operation &&
        ZorphyCollections.equals(this.variables, other.variables) &&
        this.idempotencyKey == other.idempotencyKey &&
        this.rootField == other.rootField &&
        this.customDocument == other.customDocument &&
        this.kind == other.kind &&
        this.operationName == other.operationName &&
        this.refresh == other.refresh;
  }

  @override
  int get hashCode => Object.hashAll([
    operation,
    ZorphyCollections.hash(variables),
    idempotencyKey,
    rootField,
    customDocument,
    kind,
    operationName,
    refresh,
  ]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VendureCommerceIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<VendureCommerceIntent, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      operationPointer => ZorphyLens<VendureCommerceIntent, Object?>(
        path: operationPointer,
        get: (root) => root.operation,
        set: (root, value) =>
            root.copyWith(operation: value as VendureCommerceOperation),
      ),
      variablesPointer => ZorphyLens<VendureCommerceIntent, Object?>(
        path: variablesPointer,
        get: (root) => root.variables,
        set: (root, value) =>
            root.copyWith(variables: value as Map<String, Object?>),
      ),
      idempotencyKeyPointer => ZorphyLens<VendureCommerceIntent, Object?>(
        path: idempotencyKeyPointer,
        get: (root) => root.idempotencyKey,
        set: (root, value) => root.copyWith(idempotencyKey: value as String?),
      ),
      rootFieldPointer => ZorphyLens<VendureCommerceIntent, Object?>(
        path: rootFieldPointer,
        get: (root) => root.rootField,
        set: (root, value) => root.copyWith(rootField: value as String?),
      ),
      customDocumentPointer => ZorphyLens<VendureCommerceIntent, Object?>(
        path: customDocumentPointer,
        get: (root) => root.customDocument,
        set: (root, value) => root.copyWith(customDocument: value as String?),
      ),
      kindPointer => ZorphyLens<VendureCommerceIntent, Object?>(
        path: kindPointer,
        get: (root) => root.kind,
        set: (root, value) =>
            root.copyWith(kind: value as VendureCommerceKind?),
      ),
      operationNamePointer => ZorphyLens<VendureCommerceIntent, Object?>(
        path: operationNamePointer,
        get: (root) => root.operationName,
        set: (root, value) => root.copyWith(operationName: value as String?),
      ),
      refreshPointer => ZorphyLens<VendureCommerceIntent, Object?>(
        path: refreshPointer,
        get: (root) => root.refresh,
        set: (root, value) => root.copyWith(refresh: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class VendureCommerceIntentCopyWith {
  VendureCommerceIntent call({
    VendureCommerceOperation? operation,
    Map<String, Object?>? variables,
    String? idempotencyKey,
    String? rootField,
    String? customDocument,
    VendureCommerceKind? kind,
    String? operationName,
    bool? refresh,
  });
}

final class _VendureCommerceIntentCopyWith
    implements VendureCommerceIntentCopyWith {
  const _VendureCommerceIntentCopyWith(this._value);

  final VendureCommerceIntent _value;

  @override
  VendureCommerceIntent call({
    Object? operation,
    Object? variables,
    Object? idempotencyKey = _sentinel,
    Object? rootField = _sentinel,
    Object? customDocument = _sentinel,
    Object? kind = _sentinel,
    Object? operationName = _sentinel,
    Object? refresh,
  }) {
    _value;
    return VendureCommerceIntent(
      operation: operation == null
          ? _value.operation
          : operation as VendureCommerceOperation,
      variables: variables == null
          ? _value.variables
          : variables as Map<String, Object?>,
      idempotencyKey: _zorphyCopyWithIdentical(idempotencyKey, _sentinel)
          ? _value.idempotencyKey
          : idempotencyKey as String?,
      rootField: _zorphyCopyWithIdentical(rootField, _sentinel)
          ? _value.rootField
          : rootField as String?,
      customDocument: _zorphyCopyWithIdentical(customDocument, _sentinel)
          ? _value.customDocument
          : customDocument as String?,
      kind: _zorphyCopyWithIdentical(kind, _sentinel)
          ? _value.kind
          : kind as VendureCommerceKind?,
      operationName: _zorphyCopyWithIdentical(operationName, _sentinel)
          ? _value.operationName
          : operationName as String?,
      refresh: refresh == null ? _value.refresh : refresh as bool,
    );
  }
}

class _VendureCommerceIntentDescriptor
    implements ZorphyIntentDescriptor<VendureCommerceIntent> {
  const _VendureCommerceIntentDescriptor._();

  String get intentName => r'VendureCommerceIntent';

  bool get replaySafe => false;

  String get discriminator => r'intentKind';

  ZorphyBoundaryResult<VendureCommerceIntent> fromWire(
    Map<String, Object?> raw,
  ) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<VendureCommerceIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return VendureCommerceIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class VendureCommerceIntentMockData {
  VendureCommerceIntentMockData._();

  static VendureCommerceIntent single({int seed = 0, int depth = 0}) {
    return VendureCommerceIntent(
      operation: VendureCommerceOperation
          .values[seed % VendureCommerceOperation.values.length],
      variables: {},
      idempotencyKey: 'idempotencykey-${seed}',
      rootField: 'rootfield-${seed}',
      customDocument: 'customdocument-${seed}',
      kind:
          VendureCommerceKind.values[seed % VendureCommerceKind.values.length],
      operationName: 'operationname-${seed}',
      refresh: (seed + 931) % 2 == 0,
    );
  }

  static VendureCommerceIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VendureCommerceIntent> list({int count = 10}) {
    return List<VendureCommerceIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VendureCommerceIntentWireFixtures {
  VendureCommerceIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VendureCommerceIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('operation'));
    maps.add(Map<String, Object?>.of(base)..remove('variables'));
    maps.add(Map<String, Object?>.of(base)..['variables'] = 'not-a-map');
    maps.add(Map<String, Object?>.of(base)..['idempotencyKey'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['rootField'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['customDocument'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['operationName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('refresh'));
    maps.add(Map<String, Object?>.of(base)..['refresh'] = 'not-a-bool');
    return maps;
  }
}

final class VendureCommerceIntentWireCodecs {
  VendureCommerceIntentWireCodecs._();

  static final ZorphyWireCodecTable<VendureCommerceIntent> table =
      ZorphyWireCodecTable<VendureCommerceIntent>(
        <ZorphyWireCodecEntry<VendureCommerceIntent>>[
          ZorphyWireCodecEntry<VendureCommerceIntent>(
            typeName: 'vendure_commerce_intent',
            matches: (Object? value) => value is VendureCommerceIntent,
            encode: (VendureCommerceIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                VendureCommerceIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
