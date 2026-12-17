// dart format width=80
part of 'facet_filter_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class FacetFilterParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  FacetFilterParameter.fromTrusted({
    List<FacetFilterParameter>? and,
    List<FacetFilterParameter>? or,
    this.code,
    this.createdAt,
    this.id,
    this.languageCode,
    this.name,
    this.updatedAt,
  }) : and = and == null ? null : List<FacetFilterParameter>.unmodifiable(and),
       or = or == null ? null : List<FacetFilterParameter>.unmodifiable(or);

  final List<FacetFilterParameter>? and;

  final List<FacetFilterParameter>? or;

  final StringOperators? code;

  final DateOperators? createdAt;

  final IdOperators? id;

  final StringOperators? languageCode;

  final StringOperators? name;

  final DateOperators? updatedAt;

  static const FacetFilterParameterLenses lenses = FacetFilterParameterLenses();

  static const String andPointer = '/and';

  static const String orPointer = '/or';

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  FacetFilterParameterCopyWith get copyWith =>
      _FacetFilterParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetFilterParameter &&
        ZorphyCollections.equals(this.and, other.and) &&
        ZorphyCollections.equals(this.or, other.or) &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(and),
    ZorphyCollections.hash(or),
    code,
    createdAt,
    id,
    languageCode,
    name,
    updatedAt,
  ]);

  @override
  String toString() =>
      'FacetFilterParameter(and: ${and}, or: ${or}, code: ${code}, createdAt: ${createdAt}, id: ${id}, languageCode: ${languageCode}, name: ${name}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<FacetFilterParameter> fromWire(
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
      return BoundaryErr<FacetFilterParameter>(
        targetType: 'FacetFilterParameter',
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
          'code',
          'createdAt',
          'id',
          'languageCode',
          'name',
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
    List<FacetFilterParameter>? _and;
    if (raw_and != null) {
      final list_and = _boundaryList(raw_and, andPointer, violations);
      if (list_and != null) {
        final decoded_and = <FacetFilterParameter>[];
        for (var i = 0; i < list_and.length; i++) {
          final path_and = andPointer + '[$i]';
          final element_and = _boundaryObject(
            list_and[i],
            path_and,
            violations,
          );
          if (element_and != null) {
            FacetFilterParameter.fromWire(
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
    List<FacetFilterParameter>? _or;
    if (raw_or != null) {
      final list_or = _boundaryList(raw_or, orPointer, violations);
      if (list_or != null) {
        final decoded_or = <FacetFilterParameter>[];
        for (var i = 0; i < list_or.length; i++) {
          final path_or = orPointer + '[$i]';
          final element_or = _boundaryObject(list_or[i], path_or, violations);
          if (element_or != null) {
            FacetFilterParameter.fromWire(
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
    final Object? raw_code = rawMap['code'];
    StringOperators? _code;
    if (raw_code != null) {
      final map_code = _boundaryObject(raw_code, codePointer, violations);
      if (map_code != null) {
        StringOperators.fromWire(
          map_code,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _code = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, codePointer)),
        );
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
    final Object? raw_languageCode = rawMap['languageCode'];
    StringOperators? _languageCode;
    if (raw_languageCode != null) {
      final map_languageCode = _boundaryObject(
        raw_languageCode,
        languageCodePointer,
        violations,
      );
      if (map_languageCode != null) {
        StringOperators.fromWire(
          map_languageCode,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _languageCode = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, languageCodePointer),
          ),
        );
      }
    }
    final Object? raw_name = rawMap['name'];
    StringOperators? _name;
    if (raw_name != null) {
      final map_name = _boundaryObject(raw_name, namePointer, violations);
      if (map_name != null) {
        StringOperators.fromWire(
          map_name,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _name = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, namePointer)),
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
      return BoundaryErr<FacetFilterParameter>(
        targetType: 'FacetFilterParameter',
        violations: violations,
      );
    }
    return BoundaryOk<FacetFilterParameter>(
      FacetFilterParameter.fromTrusted(
        and: _and,
        or: _or,
        code: _code,
        createdAt: _createdAt,
        id: _id,
        languageCode: _languageCode,
        name: _name,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetFilterParameter',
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
    final _code = this.code;
    if (_code != null) {
      map['code'] = _code.toWire(depth: depth + 1, maxDepth: maxDepth);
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
    final _languageCode = this.languageCode;
    if (_languageCode != null) {
      map['languageCode'] = _languageCode.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name.toWire(depth: depth + 1, maxDepth: maxDepth);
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

  static ZorphyBoundaryResult<FacetFilterParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetFilterParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetFilterParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetFilterParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      andPointer => ZorphyLens<FacetFilterParameter, Object?>(
        path: andPointer,
        get: (root) => root.and,
        set: (root, value) =>
            root.copyWith(and: value as List<FacetFilterParameter>?),
      ),
      orPointer => ZorphyLens<FacetFilterParameter, Object?>(
        path: orPointer,
        get: (root) => root.or,
        set: (root, value) =>
            root.copyWith(or: value as List<FacetFilterParameter>?),
      ),
      codePointer => ZorphyLens<FacetFilterParameter, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as StringOperators?),
      ),
      createdAtPointer => ZorphyLens<FacetFilterParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateOperators?),
      ),
      idPointer => ZorphyLens<FacetFilterParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as IdOperators?),
      ),
      languageCodePointer => ZorphyLens<FacetFilterParameter, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as StringOperators?),
      ),
      namePointer => ZorphyLens<FacetFilterParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as StringOperators?),
      ),
      updatedAtPointer => ZorphyLens<FacetFilterParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateOperators?),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetFilterParameterCopyWith {
  FacetFilterParameter call({
    List<FacetFilterParameter>? and,
    List<FacetFilterParameter>? or,
    StringOperators? code,
    DateOperators? createdAt,
    IdOperators? id,
    StringOperators? languageCode,
    StringOperators? name,
    DateOperators? updatedAt,
  });
}

final class _FacetFilterParameterCopyWith
    implements FacetFilterParameterCopyWith {
  const _FacetFilterParameterCopyWith(this._value);

  final FacetFilterParameter _value;

  @override
  FacetFilterParameter call({
    Object? and = _sentinel,
    Object? or = _sentinel,
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? languageCode = _sentinel,
    Object? name = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return FacetFilterParameter.fromTrusted(
      and: _zorphyCopyWithIdentical(and, _sentinel)
          ? _value.and
          : and as List<FacetFilterParameter>?,
      or: _zorphyCopyWithIdentical(or, _sentinel)
          ? _value.or
          : or as List<FacetFilterParameter>?,
      code: _zorphyCopyWithIdentical(code, _sentinel)
          ? _value.code
          : code as StringOperators?,
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as DateOperators?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as IdOperators?,
      languageCode: _zorphyCopyWithIdentical(languageCode, _sentinel)
          ? _value.languageCode
          : languageCode as StringOperators?,
      name: _zorphyCopyWithIdentical(name, _sentinel)
          ? _value.name
          : name as StringOperators?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as DateOperators?,
    );
  }
}

class FacetFilterParameterMockData {
  FacetFilterParameterMockData._();

  static FacetFilterParameter single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FacetFilterParameterMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return FacetFilterParameter.fromTrusted(
      and: [
        ?FacetFilterParameterMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      or: [
        ?FacetFilterParameterMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      code: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      createdAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      id: IdOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      languageCode: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      name: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      updatedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static FacetFilterParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetFilterParameter> list({int count = 10}) {
    return List<FacetFilterParameter>.generate(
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

/// Typed lenses over [FacetFilterParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetFilterParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetFilterParameterLenses {
  const FacetFilterParameterLenses();

  ZorphyLens<FacetFilterParameter, List<FacetFilterParameter>?> get and =>
      const ZorphyLens<FacetFilterParameter, List<FacetFilterParameter>?>(
        path: FacetFilterParameter.andPointer,
        get: _getAnd,
        set: _setAnd,
      );

  static List<FacetFilterParameter>? _getAnd(FacetFilterParameter root) =>
      root.and;

  static FacetFilterParameter _setAnd(
    FacetFilterParameter root,
    List<FacetFilterParameter>? value,
  ) => root.copyWith(and: value);

  ZorphyLens<FacetFilterParameter, List<FacetFilterParameter>?> get or =>
      const ZorphyLens<FacetFilterParameter, List<FacetFilterParameter>?>(
        path: FacetFilterParameter.orPointer,
        get: _getOr,
        set: _setOr,
      );

  static List<FacetFilterParameter>? _getOr(FacetFilterParameter root) =>
      root.or;

  static FacetFilterParameter _setOr(
    FacetFilterParameter root,
    List<FacetFilterParameter>? value,
  ) => root.copyWith(or: value);

  ZorphyLens<FacetFilterParameter, StringOperators?> get code =>
      const ZorphyLens<FacetFilterParameter, StringOperators?>(
        path: FacetFilterParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static StringOperators? _getCode(FacetFilterParameter root) => root.code;

  static FacetFilterParameter _setCode(
    FacetFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(code: value);

  ZorphyLens<FacetFilterParameter, DateOperators?> get createdAt =>
      const ZorphyLens<FacetFilterParameter, DateOperators?>(
        path: FacetFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateOperators? _getCreatedAt(FacetFilterParameter root) =>
      root.createdAt;

  static FacetFilterParameter _setCreatedAt(
    FacetFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<FacetFilterParameter, IdOperators?> get id =>
      const ZorphyLens<FacetFilterParameter, IdOperators?>(
        path: FacetFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static IdOperators? _getId(FacetFilterParameter root) => root.id;

  static FacetFilterParameter _setId(
    FacetFilterParameter root,
    IdOperators? value,
  ) => root.copyWith(id: value);

  ZorphyLens<FacetFilterParameter, StringOperators?> get languageCode =>
      const ZorphyLens<FacetFilterParameter, StringOperators?>(
        path: FacetFilterParameter.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static StringOperators? _getLanguageCode(FacetFilterParameter root) =>
      root.languageCode;

  static FacetFilterParameter _setLanguageCode(
    FacetFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<FacetFilterParameter, StringOperators?> get name =>
      const ZorphyLens<FacetFilterParameter, StringOperators?>(
        path: FacetFilterParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static StringOperators? _getName(FacetFilterParameter root) => root.name;

  static FacetFilterParameter _setName(
    FacetFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  ZorphyLens<FacetFilterParameter, DateOperators?> get updatedAt =>
      const ZorphyLens<FacetFilterParameter, DateOperators?>(
        path: FacetFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateOperators? _getUpdatedAt(FacetFilterParameter root) =>
      root.updatedAt;

  static FacetFilterParameter _setUpdatedAt(
    FacetFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [FacetFilterParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetFilterParameterFields.all`.
abstract final class FacetFilterParameterFields {
  static const ZorphyField<FacetFilterParameter, List<FacetFilterParameter>?>
  and = ZorphyField<FacetFilterParameter, List<FacetFilterParameter>?>(
    name: 'and',
    jsonKey: 'and',
    pointer: FacetFilterParameter.andPointer,
    get: _getAnd,
    set: _setAnd,
  );

  static const ZorphyField<FacetFilterParameter, List<FacetFilterParameter>?>
  or = ZorphyField<FacetFilterParameter, List<FacetFilterParameter>?>(
    name: 'or',
    jsonKey: 'or',
    pointer: FacetFilterParameter.orPointer,
    get: _getOr,
    set: _setOr,
  );

  static const ZorphyField<FacetFilterParameter, StringOperators?> code =
      ZorphyField<FacetFilterParameter, StringOperators?>(
        name: 'code',
        jsonKey: 'code',
        pointer: FacetFilterParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<FacetFilterParameter, DateOperators?> createdAt =
      ZorphyField<FacetFilterParameter, DateOperators?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: FacetFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<FacetFilterParameter, IdOperators?> id =
      ZorphyField<FacetFilterParameter, IdOperators?>(
        name: 'id',
        jsonKey: 'id',
        pointer: FacetFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<FacetFilterParameter, StringOperators?>
  languageCode = ZorphyField<FacetFilterParameter, StringOperators?>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: FacetFilterParameter.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<FacetFilterParameter, StringOperators?> name =
      ZorphyField<FacetFilterParameter, StringOperators?>(
        name: 'name',
        jsonKey: 'name',
        pointer: FacetFilterParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<FacetFilterParameter, DateOperators?> updatedAt =
      ZorphyField<FacetFilterParameter, DateOperators?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: FacetFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<FacetFilterParameter, Object?>> all =
      List.unmodifiable([
        and.asObject,
        or.asObject,
        code.asObject,
        createdAt.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        updatedAt.asObject,
      ]);

  static List<FacetFilterParameter>? _getAnd(FacetFilterParameter root) =>
      root.and;

  static FacetFilterParameter _setAnd(
    FacetFilterParameter root,
    List<FacetFilterParameter>? value,
  ) => root.copyWith(and: value);

  static List<FacetFilterParameter>? _getOr(FacetFilterParameter root) =>
      root.or;

  static FacetFilterParameter _setOr(
    FacetFilterParameter root,
    List<FacetFilterParameter>? value,
  ) => root.copyWith(or: value);

  static StringOperators? _getCode(FacetFilterParameter root) => root.code;

  static FacetFilterParameter _setCode(
    FacetFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(code: value);

  static DateOperators? _getCreatedAt(FacetFilterParameter root) =>
      root.createdAt;

  static FacetFilterParameter _setCreatedAt(
    FacetFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  static IdOperators? _getId(FacetFilterParameter root) => root.id;

  static FacetFilterParameter _setId(
    FacetFilterParameter root,
    IdOperators? value,
  ) => root.copyWith(id: value);

  static StringOperators? _getLanguageCode(FacetFilterParameter root) =>
      root.languageCode;

  static FacetFilterParameter _setLanguageCode(
    FacetFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  static StringOperators? _getName(FacetFilterParameter root) => root.name;

  static FacetFilterParameter _setName(
    FacetFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  static DateOperators? _getUpdatedAt(FacetFilterParameter root) =>
      root.updatedAt;

  static FacetFilterParameter _setUpdatedAt(
    FacetFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}
