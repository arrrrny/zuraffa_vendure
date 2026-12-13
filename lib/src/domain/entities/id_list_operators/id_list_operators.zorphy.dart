// dart format width=80
part of 'id_list_operators.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class IdListOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const IdListOperators.fromTrusted({required this.inList});

  final String inList;

  static const IdListOperatorsLenses lenses = IdListOperatorsLenses();

  static const String inListPointer = '/inList';

  IdListOperatorsCopyWith get copyWith => _IdListOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IdListOperators && this.inList == other.inList;
  }

  @override
  int get hashCode => Object.hashAll([inList]);

  @override
  String toString() => 'IdListOperators(inList: ${inList})';

  static ZorphyBoundaryResult<IdListOperators> fromWire(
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
      return BoundaryErr<IdListOperators>(
        targetType: 'IdListOperators',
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
        if (!<String>{'inList'}.contains(key)) {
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
    final Object? raw_inList = rawMap['inList'];
    final String? _inList = _boundaryAs<String>(
      raw_inList,
      inListPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<IdListOperators>(
        targetType: 'IdListOperators',
        violations: violations,
      );
    }
    return BoundaryOk<IdListOperators>(
      IdListOperators.fromTrusted(inList: _inList!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IdListOperators',
      );
    }
    final map = <String, Object?>{};
    map['inList'] = this.inList;
    return map;
  }

  static ZorphyBoundaryResult<IdListOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return IdListOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IdListOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IdListOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      inListPointer => ZorphyLens<IdListOperators, Object?>(
        path: inListPointer,
        get: (root) => root.inList,
        set: (root, value) => root.copyWith(inList: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class IdListOperatorsCopyWith {
  IdListOperators call({String? inList});
}

final class _IdListOperatorsCopyWith implements IdListOperatorsCopyWith {
  const _IdListOperatorsCopyWith(this._value);

  final IdListOperators _value;

  @override
  IdListOperators call({Object? inList}) {
    _value;
    return IdListOperators.fromTrusted(
      inList: inList == null ? _value.inList : inList as String,
    );
  }
}

class IdListOperatorsMockData {
  IdListOperatorsMockData._();

  static IdListOperators single({int seed = 0, int depth = 0}) {
    return IdListOperators.fromTrusted(inList: 'inlist-${seed}');
  }

  static IdListOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IdListOperators> list({int count = 10}) {
    return List<IdListOperators>.generate(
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

/// Typed lenses over [IdListOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IdListOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IdListOperatorsLenses {
  const IdListOperatorsLenses();

  ZorphyLens<IdListOperators, String> get inList =>
      const ZorphyLens<IdListOperators, String>(
        path: IdListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static String _getInList(IdListOperators root) => root.inList;

  static IdListOperators _setInList(IdListOperators root, String value) =>
      root.copyWith(inList: value);
}

/// Typed field descriptors over [IdListOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IdListOperatorsFields.all`.
abstract final class IdListOperatorsFields {
  static const ZorphyField<IdListOperators, String> inList =
      ZorphyField<IdListOperators, String>(
        name: 'inList',
        jsonKey: 'inList',
        pointer: IdListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static final List<ZorphyField<IdListOperators, Object?>> all =
      List.unmodifiable([inList.asObject]);

  static String _getInList(IdListOperators root) => root.inList;

  static IdListOperators _setInList(IdListOperators root, String value) =>
      root.copyWith(inList: value);
}
