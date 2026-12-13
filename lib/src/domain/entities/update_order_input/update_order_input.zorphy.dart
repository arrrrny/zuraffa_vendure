// dart format width=80
part of 'update_order_input.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UpdateOrderInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  UpdateOrderInput.fromTrusted({Map<String, dynamic>? customFields})
    : customFields = customFields == null
          ? null
          : Map<String, dynamic>.unmodifiable(customFields);

  final Map<String, dynamic>? customFields;

  static const UpdateOrderInputLenses lenses = UpdateOrderInputLenses();

  static const String customFieldsPointer = '/customFields';

  UpdateOrderInputCopyWith get copyWith => _UpdateOrderInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateOrderInput &&
        ZorphyCollections.equals(this.customFields, other.customFields);
  }

  @override
  int get hashCode => Object.hashAll([ZorphyCollections.hash(customFields)]);

  @override
  String toString() => 'UpdateOrderInput(customFields: ${customFields})';

  static ZorphyBoundaryResult<UpdateOrderInput> fromWire(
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
      return BoundaryErr<UpdateOrderInput>(
        targetType: 'UpdateOrderInput',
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
        if (!<String>{'customFields'}.contains(key)) {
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
    final Object? raw_customFields = rawMap['customFields'];
    Map<String, dynamic>? _customFields;
    if (raw_customFields != null) {
      final map_customFields = _boundaryObject(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
      if (map_customFields != null) {
        final decoded_customFields = <String, dynamic>{};
        for (final entry in map_customFields.entries) {
          final path_customFields =
              customFieldsPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          if (map_customFields[entry.key] == null) {
            decoded_customFields[entry.key] = null;
          } else {
            final element_customFields = _boundaryAs<dynamic>(
              map_customFields[entry.key],
              path_customFields,
              violations,
            );
            if (element_customFields != null) {
              decoded_customFields[entry.key] = element_customFields;
            }
          }
        }
        _customFields = decoded_customFields;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateOrderInput>(
        targetType: 'UpdateOrderInput',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateOrderInput>(
      UpdateOrderInput.fromTrusted(customFields: _customFields),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateOrderInput',
      );
    }
    final map = <String, Object?>{};
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    return map;
  }

  static ZorphyBoundaryResult<UpdateOrderInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateOrderInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateOrderInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateOrderInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      customFieldsPointer => ZorphyLens<UpdateOrderInput, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) =>
            root.copyWith(customFields: value as Map<String, dynamic>?),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateOrderInputCopyWith {
  UpdateOrderInput call({Map<String, dynamic>? customFields});
}

final class _UpdateOrderInputCopyWith implements UpdateOrderInputCopyWith {
  const _UpdateOrderInputCopyWith(this._value);

  final UpdateOrderInput _value;

  @override
  UpdateOrderInput call({Object? customFields = _sentinel}) {
    _value;
    return UpdateOrderInput.fromTrusted(
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields as Map<String, dynamic>?,
    );
  }
}

class UpdateOrderInputMockData {
  UpdateOrderInputMockData._();

  static UpdateOrderInput single({int seed = 0, int depth = 0}) {
    return UpdateOrderInput.fromTrusted(customFields: {});
  }

  static UpdateOrderInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateOrderInput> list({int count = 10}) {
    return List<UpdateOrderInput>.generate(
      count,
      (index) => single(seed: index),
    );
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

/// Typed lenses over [UpdateOrderInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateOrderInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateOrderInputLenses {
  const UpdateOrderInputLenses();

  ZorphyLens<UpdateOrderInput, Map<String, dynamic>?> get customFields =>
      const ZorphyLens<UpdateOrderInput, Map<String, dynamic>?>(
        path: UpdateOrderInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Map<String, dynamic>? _getCustomFields(UpdateOrderInput root) =>
      root.customFields;

  static UpdateOrderInput _setCustomFields(
    UpdateOrderInput root,
    Map<String, dynamic>? value,
  ) => root.copyWith(customFields: value);
}

/// Typed field descriptors over [UpdateOrderInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateOrderInputFields.all`.
abstract final class UpdateOrderInputFields {
  static const ZorphyField<UpdateOrderInput, Map<String, dynamic>?>
  customFields = ZorphyField<UpdateOrderInput, Map<String, dynamic>?>(
    name: 'customFields',
    jsonKey: 'customFields',
    pointer: UpdateOrderInput.customFieldsPointer,
    get: _getCustomFields,
    set: _setCustomFields,
  );

  static final List<ZorphyField<UpdateOrderInput, Object?>> all =
      List.unmodifiable([customFields.asObject]);

  static Map<String, dynamic>? _getCustomFields(UpdateOrderInput root) =>
      root.customFields;

  static UpdateOrderInput _setCustomFields(
    UpdateOrderInput root,
    Map<String, dynamic>? value,
  ) => root.copyWith(customFields: value);
}
