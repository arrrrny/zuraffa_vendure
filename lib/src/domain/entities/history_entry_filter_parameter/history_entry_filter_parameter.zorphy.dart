// dart format width=80
part of 'history_entry_filter_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class HistoryEntryFilterParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  HistoryEntryFilterParameter.fromTrusted({
    List<HistoryEntryFilterParameter>? and,
    List<HistoryEntryFilterParameter>? or,
    this.createdAt,
    this.id,
    this.type,
    this.updatedAt,
  }) : and = and == null
           ? null
           : List<HistoryEntryFilterParameter>.unmodifiable(and),
       or = or == null
           ? null
           : List<HistoryEntryFilterParameter>.unmodifiable(or);

  final List<HistoryEntryFilterParameter>? and;

  final List<HistoryEntryFilterParameter>? or;

  final DateOperators? createdAt;

  final IdOperators? id;

  final StringOperators? type;

  final DateOperators? updatedAt;

  static const HistoryEntryFilterParameterLenses lenses =
      HistoryEntryFilterParameterLenses();

  static const String andPointer = '/and';

  static const String orPointer = '/or';

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String updatedAtPointer = '/updatedAt';

  HistoryEntryFilterParameterCopyWith get copyWith =>
      _HistoryEntryFilterParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HistoryEntryFilterParameter &&
        ZorphyCollections.equals(this.and, other.and) &&
        ZorphyCollections.equals(this.or, other.or) &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.type == other.type &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(and),
    ZorphyCollections.hash(or),
    createdAt,
    id,
    type,
    updatedAt,
  ]);

  @override
  String toString() =>
      'HistoryEntryFilterParameter(and: ${and}, or: ${or}, createdAt: ${createdAt}, id: ${id}, type: ${type}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<HistoryEntryFilterParameter> fromWire(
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
      return BoundaryErr<HistoryEntryFilterParameter>(
        targetType: 'HistoryEntryFilterParameter',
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
          'and',
          'or',
          'createdAt',
          'id',
          'type',
          'updatedAt',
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
    final Object? raw_and = rawMap['and'];
    List<HistoryEntryFilterParameter>? _and;
    if (raw_and != null) {
      final list_and = _boundaryList(raw_and, andPointer, violations);
      if (list_and != null) {
        final decoded_and = <HistoryEntryFilterParameter>[];
        for (var i = 0; i < list_and.length; i++) {
          final path_and = andPointer + '[$i]';
          final element_and = _boundaryObject(
            list_and[i],
            path_and,
            violations,
          );
          if (element_and != null) {
            HistoryEntryFilterParameter.fromWire(
              element_and,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_and.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_and),
              ),
            );
          }
        }
        _and = decoded_and;
      }
    }
    final Object? raw_or = rawMap['or'];
    List<HistoryEntryFilterParameter>? _or;
    if (raw_or != null) {
      final list_or = _boundaryList(raw_or, orPointer, violations);
      if (list_or != null) {
        final decoded_or = <HistoryEntryFilterParameter>[];
        for (var i = 0; i < list_or.length; i++) {
          final path_or = orPointer + '[$i]';
          final element_or = _boundaryObject(list_or[i], path_or, violations);
          if (element_or != null) {
            HistoryEntryFilterParameter.fromWire(
              element_or,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_or.add(value),
              (error) =>
                  violations.addAll(_boundaryPrefix(error.violations, path_or)),
            );
          }
        }
        _or = decoded_or;
      }
    }
    final Object? raw_createdAt = rawMap['createdAt'];
    DateOperators? _createdAt;
    if (raw_createdAt != null) {
      final map_createdAt = _boundaryObject(
        raw_createdAt,
        createdAtPointer,
        violations,
      );
      if (map_createdAt != null) {
        DateOperators.fromWire(
          map_createdAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _createdAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, createdAtPointer),
          ),
        );
      }
    }
    final Object? raw_id = rawMap['id'];
    IdOperators? _id;
    if (raw_id != null) {
      final map_id = _boundaryObject(raw_id, idPointer, violations);
      if (map_id != null) {
        IdOperators.fromWire(
          map_id,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _id = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, idPointer)),
        );
      }
    }
    final Object? raw_type = rawMap['type'];
    StringOperators? _type;
    if (raw_type != null) {
      final map_type = _boundaryObject(raw_type, typePointer, violations);
      if (map_type != null) {
        StringOperators.fromWire(
          map_type,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _type = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, typePointer)),
        );
      }
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    DateOperators? _updatedAt;
    if (raw_updatedAt != null) {
      final map_updatedAt = _boundaryObject(
        raw_updatedAt,
        updatedAtPointer,
        violations,
      );
      if (map_updatedAt != null) {
        DateOperators.fromWire(
          map_updatedAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _updatedAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, updatedAtPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<HistoryEntryFilterParameter>(
        targetType: 'HistoryEntryFilterParameter',
        violations: violations,
      );
    }
    return BoundaryOk<HistoryEntryFilterParameter>(
      HistoryEntryFilterParameter.fromTrusted(
        and: _and,
        or: _or,
        createdAt: _createdAt,
        id: _id,
        type: _type,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding HistoryEntryFilterParameter',
      );
    }
    final map = <String, Object?>{};
    final _and = this.and;
    if (_and != null) {
      map['and'] = _and
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    final _or = this.or;
    if (_or != null) {
      map['or'] = _or
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _type = this.type;
    if (_type != null) {
      map['type'] = _type.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<HistoryEntryFilterParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return HistoryEntryFilterParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [HistoryEntryFilterParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<HistoryEntryFilterParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      andPointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: andPointer,
        get: (root) => root.and,
        set: (root, value) =>
            root.copyWith(and: value as List<HistoryEntryFilterParameter>?),
      ),
      orPointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: orPointer,
        get: (root) => root.or,
        set: (root, value) =>
            root.copyWith(or: value as List<HistoryEntryFilterParameter>?),
      ),
      createdAtPointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateOperators?),
      ),
      idPointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as IdOperators?),
      ),
      typePointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as StringOperators?),
      ),
      updatedAtPointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateOperators?),
      ),
      _ => null,
    };
  }
}

abstract interface class HistoryEntryFilterParameterCopyWith {
  HistoryEntryFilterParameter call({
    List<HistoryEntryFilterParameter>? and,
    List<HistoryEntryFilterParameter>? or,
    DateOperators? createdAt,
    IdOperators? id,
    StringOperators? type,
    DateOperators? updatedAt,
  });
}

final class _HistoryEntryFilterParameterCopyWith
    implements HistoryEntryFilterParameterCopyWith {
  const _HistoryEntryFilterParameterCopyWith(this._value);

  final HistoryEntryFilterParameter _value;

  @override
  HistoryEntryFilterParameter call({
    Object? and = _sentinel,
    Object? or = _sentinel,
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? type = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return HistoryEntryFilterParameter.fromTrusted(
      and: _zorphyCopyWithIdentical(and, _sentinel)
          ? _value.and
          : and as List<HistoryEntryFilterParameter>?,
      or: _zorphyCopyWithIdentical(or, _sentinel)
          ? _value.or
          : or as List<HistoryEntryFilterParameter>?,
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as DateOperators?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as IdOperators?,
      type: _zorphyCopyWithIdentical(type, _sentinel)
          ? _value.type
          : type as StringOperators?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as DateOperators?,
    );
  }
}

class HistoryEntryFilterParameterMockData {
  HistoryEntryFilterParameterMockData._();

  static HistoryEntryFilterParameter single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'HistoryEntryFilterParameterMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return HistoryEntryFilterParameter.fromTrusted(
      and: [
        ?HistoryEntryFilterParameterMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      or: [
        ?HistoryEntryFilterParameterMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      createdAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      id: IdOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      type: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      updatedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static HistoryEntryFilterParameter? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<HistoryEntryFilterParameter> list({int count = 10}) {
    return List<HistoryEntryFilterParameter>.generate(
      count,
      (index) => single(seed: index),
    );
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

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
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

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [HistoryEntryFilterParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `HistoryEntryFilterParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class HistoryEntryFilterParameterLenses {
  const HistoryEntryFilterParameterLenses();

  ZorphyLens<HistoryEntryFilterParameter, List<HistoryEntryFilterParameter>?>
  get and =>
      const ZorphyLens<
        HistoryEntryFilterParameter,
        List<HistoryEntryFilterParameter>?
      >(
        path: HistoryEntryFilterParameter.andPointer,
        get: _getAnd,
        set: _setAnd,
      );

  static List<HistoryEntryFilterParameter>? _getAnd(
    HistoryEntryFilterParameter root,
  ) => root.and;

  static HistoryEntryFilterParameter _setAnd(
    HistoryEntryFilterParameter root,
    List<HistoryEntryFilterParameter>? value,
  ) => root.copyWith(and: value);

  ZorphyLens<HistoryEntryFilterParameter, List<HistoryEntryFilterParameter>?>
  get or =>
      const ZorphyLens<
        HistoryEntryFilterParameter,
        List<HistoryEntryFilterParameter>?
      >(path: HistoryEntryFilterParameter.orPointer, get: _getOr, set: _setOr);

  static List<HistoryEntryFilterParameter>? _getOr(
    HistoryEntryFilterParameter root,
  ) => root.or;

  static HistoryEntryFilterParameter _setOr(
    HistoryEntryFilterParameter root,
    List<HistoryEntryFilterParameter>? value,
  ) => root.copyWith(or: value);

  ZorphyLens<HistoryEntryFilterParameter, DateOperators?> get createdAt =>
      const ZorphyLens<HistoryEntryFilterParameter, DateOperators?>(
        path: HistoryEntryFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateOperators? _getCreatedAt(HistoryEntryFilterParameter root) =>
      root.createdAt;

  static HistoryEntryFilterParameter _setCreatedAt(
    HistoryEntryFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<HistoryEntryFilterParameter, IdOperators?> get id =>
      const ZorphyLens<HistoryEntryFilterParameter, IdOperators?>(
        path: HistoryEntryFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static IdOperators? _getId(HistoryEntryFilterParameter root) => root.id;

  static HistoryEntryFilterParameter _setId(
    HistoryEntryFilterParameter root,
    IdOperators? value,
  ) => root.copyWith(id: value);

  ZorphyLens<HistoryEntryFilterParameter, StringOperators?> get type =>
      const ZorphyLens<HistoryEntryFilterParameter, StringOperators?>(
        path: HistoryEntryFilterParameter.typePointer,
        get: _getType,
        set: _setType,
      );

  static StringOperators? _getType(HistoryEntryFilterParameter root) =>
      root.type;

  static HistoryEntryFilterParameter _setType(
    HistoryEntryFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(type: value);

  ZorphyLens<HistoryEntryFilterParameter, DateOperators?> get updatedAt =>
      const ZorphyLens<HistoryEntryFilterParameter, DateOperators?>(
        path: HistoryEntryFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateOperators? _getUpdatedAt(HistoryEntryFilterParameter root) =>
      root.updatedAt;

  static HistoryEntryFilterParameter _setUpdatedAt(
    HistoryEntryFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [HistoryEntryFilterParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `HistoryEntryFilterParameterFields.all`.
abstract final class HistoryEntryFilterParameterFields {
  static const ZorphyField<
    HistoryEntryFilterParameter,
    List<HistoryEntryFilterParameter>?
  >
  and =
      ZorphyField<
        HistoryEntryFilterParameter,
        List<HistoryEntryFilterParameter>?
      >(
        name: 'and',
        jsonKey: 'and',
        pointer: HistoryEntryFilterParameter.andPointer,
        get: _getAnd,
        set: _setAnd,
      );

  static const ZorphyField<
    HistoryEntryFilterParameter,
    List<HistoryEntryFilterParameter>?
  >
  or =
      ZorphyField<
        HistoryEntryFilterParameter,
        List<HistoryEntryFilterParameter>?
      >(
        name: 'or',
        jsonKey: 'or',
        pointer: HistoryEntryFilterParameter.orPointer,
        get: _getOr,
        set: _setOr,
      );

  static const ZorphyField<HistoryEntryFilterParameter, DateOperators?>
  createdAt = ZorphyField<HistoryEntryFilterParameter, DateOperators?>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: HistoryEntryFilterParameter.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<HistoryEntryFilterParameter, IdOperators?> id =
      ZorphyField<HistoryEntryFilterParameter, IdOperators?>(
        name: 'id',
        jsonKey: 'id',
        pointer: HistoryEntryFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<HistoryEntryFilterParameter, StringOperators?> type =
      ZorphyField<HistoryEntryFilterParameter, StringOperators?>(
        name: 'type',
        jsonKey: 'type',
        pointer: HistoryEntryFilterParameter.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<HistoryEntryFilterParameter, DateOperators?>
  updatedAt = ZorphyField<HistoryEntryFilterParameter, DateOperators?>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: HistoryEntryFilterParameter.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<ZorphyField<HistoryEntryFilterParameter, Object?>> all =
      List.unmodifiable([
        and.asObject,
        or.asObject,
        createdAt.asObject,
        id.asObject,
        type.asObject,
        updatedAt.asObject,
      ]);

  static List<HistoryEntryFilterParameter>? _getAnd(
    HistoryEntryFilterParameter root,
  ) => root.and;

  static HistoryEntryFilterParameter _setAnd(
    HistoryEntryFilterParameter root,
    List<HistoryEntryFilterParameter>? value,
  ) => root.copyWith(and: value);

  static List<HistoryEntryFilterParameter>? _getOr(
    HistoryEntryFilterParameter root,
  ) => root.or;

  static HistoryEntryFilterParameter _setOr(
    HistoryEntryFilterParameter root,
    List<HistoryEntryFilterParameter>? value,
  ) => root.copyWith(or: value);

  static DateOperators? _getCreatedAt(HistoryEntryFilterParameter root) =>
      root.createdAt;

  static HistoryEntryFilterParameter _setCreatedAt(
    HistoryEntryFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  static IdOperators? _getId(HistoryEntryFilterParameter root) => root.id;

  static HistoryEntryFilterParameter _setId(
    HistoryEntryFilterParameter root,
    IdOperators? value,
  ) => root.copyWith(id: value);

  static StringOperators? _getType(HistoryEntryFilterParameter root) =>
      root.type;

  static HistoryEntryFilterParameter _setType(
    HistoryEntryFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(type: value);

  static DateOperators? _getUpdatedAt(HistoryEntryFilterParameter root) =>
      root.updatedAt;

  static HistoryEntryFilterParameter _setUpdatedAt(
    HistoryEntryFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}
