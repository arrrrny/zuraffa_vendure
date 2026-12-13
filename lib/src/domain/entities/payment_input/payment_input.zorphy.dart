// dart format width=80
part of 'payment_input.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class PaymentInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  PaymentInput.fromTrusted({
    required Map<String, dynamic> metadata,
    required this.method,
  }) : metadata = Map<String, dynamic>.unmodifiable(metadata);

  final Map<String, dynamic> metadata;

  final String method;

  static const PaymentInputLenses lenses = PaymentInputLenses();

  static const String metadataPointer = '/metadata';

  static const String methodPointer = '/method';

  PaymentInputCopyWith get copyWith => _PaymentInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentInput &&
        ZorphyCollections.equals(this.metadata, other.metadata) &&
        this.method == other.method;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(metadata), method]);

  @override
  String toString() => 'PaymentInput(metadata: ${metadata}, method: ${method})';

  static ZorphyBoundaryResult<PaymentInput> fromWire(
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
      return BoundaryErr<PaymentInput>(
        targetType: 'PaymentInput',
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
        if (!<String>{'metadata', 'method'}.contains(key)) {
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
    final Object? raw_metadata = rawMap['metadata'];
    Map<String, dynamic>? _metadata;
    final map_metadata = _boundaryObject(
      raw_metadata,
      metadataPointer,
      violations,
    );
    if (map_metadata != null) {
      final decoded_metadata = <String, dynamic>{};
      for (final entry in map_metadata.entries) {
        final path_metadata =
            metadataPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
        if (map_metadata[entry.key] == null) {
          decoded_metadata[entry.key] = null;
        } else {
          final element_metadata = _boundaryAs<dynamic>(
            map_metadata[entry.key],
            path_metadata,
            violations,
          );
          if (element_metadata != null) {
            decoded_metadata[entry.key] = element_metadata;
          }
        }
      }
      _metadata = decoded_metadata;
    }
    final Object? raw_method = rawMap['method'];
    final String? _method = _boundaryAs<String>(
      raw_method,
      methodPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<PaymentInput>(
        targetType: 'PaymentInput',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentInput>(
      PaymentInput.fromTrusted(metadata: _metadata!, method: _method!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PaymentInput',
      );
    }
    final map = <String, Object?>{};
    map['metadata'] = this.metadata;
    map['method'] = this.method;
    return map;
  }

  static ZorphyBoundaryResult<PaymentInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return PaymentInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PaymentInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PaymentInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      metadataPointer => ZorphyLens<PaymentInput, Object?>(
        path: metadataPointer,
        get: (root) => root.metadata,
        set: (root, value) =>
            root.copyWith(metadata: value as Map<String, dynamic>),
      ),
      methodPointer => ZorphyLens<PaymentInput, Object?>(
        path: methodPointer,
        get: (root) => root.method,
        set: (root, value) => root.copyWith(method: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class PaymentInputCopyWith {
  PaymentInput call({Map<String, dynamic>? metadata, String? method});
}

final class _PaymentInputCopyWith implements PaymentInputCopyWith {
  const _PaymentInputCopyWith(this._value);

  final PaymentInput _value;

  @override
  PaymentInput call({Object? metadata, Object? method}) {
    _value;
    return PaymentInput.fromTrusted(
      metadata: metadata == null
          ? _value.metadata
          : metadata as Map<String, dynamic>,
      method: method == null ? _value.method : method as String,
    );
  }
}

class PaymentInputMockData {
  PaymentInputMockData._();

  static PaymentInput single({int seed = 0, int depth = 0}) {
    return PaymentInput.fromTrusted(metadata: {}, method: 'method-${seed}');
  }

  static PaymentInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PaymentInput> list({int count = 10}) {
    return List<PaymentInput>.generate(count, (index) => single(seed: index));
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) return 'null';
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) return value;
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
  if (value is Map<String, Object?>) return value;
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [PaymentInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PaymentInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaymentInputLenses {
  const PaymentInputLenses();

  ZorphyLens<PaymentInput, Map<String, dynamic>> get metadata =>
      const ZorphyLens<PaymentInput, Map<String, dynamic>>(
        path: PaymentInput.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static Map<String, dynamic> _getMetadata(PaymentInput root) => root.metadata;

  static PaymentInput _setMetadata(
    PaymentInput root,
    Map<String, dynamic> value,
  ) => root.copyWith(metadata: value);

  ZorphyLens<PaymentInput, String> get method =>
      const ZorphyLens<PaymentInput, String>(
        path: PaymentInput.methodPointer,
        get: _getMethod,
        set: _setMethod,
      );

  static String _getMethod(PaymentInput root) => root.method;

  static PaymentInput _setMethod(PaymentInput root, String value) =>
      root.copyWith(method: value);
}

/// Typed field descriptors over [PaymentInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaymentInputFields.all`.
abstract final class PaymentInputFields {
  static const ZorphyField<PaymentInput, Map<String, dynamic>> metadata =
      ZorphyField<PaymentInput, Map<String, dynamic>>(
        name: 'metadata',
        jsonKey: 'metadata',
        pointer: PaymentInput.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static const ZorphyField<PaymentInput, String> method =
      ZorphyField<PaymentInput, String>(
        name: 'method',
        jsonKey: 'method',
        pointer: PaymentInput.methodPointer,
        get: _getMethod,
        set: _setMethod,
      );

  static final List<ZorphyField<PaymentInput, Object?>> all = List.unmodifiable(
    [metadata.asObject, method.asObject],
  );

  static Map<String, dynamic> _getMetadata(PaymentInput root) => root.metadata;

  static PaymentInput _setMetadata(
    PaymentInput root,
    Map<String, dynamic> value,
  ) => root.copyWith(metadata: value);

  static String _getMethod(PaymentInput root) => root.method;

  static PaymentInput _setMethod(PaymentInput root, String value) =>
      root.copyWith(method: value);
}
