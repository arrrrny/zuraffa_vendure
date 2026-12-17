// dart format width=80
part of 'id_operators.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class IdOperators implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  IdOperators.fromTrusted({
    this.eq,
    List<String>? in_,
    this.isNull,
    this.notEq,
    List<String>? notIn,
  }) : in_ = in_ == null ? null : List<String>.unmodifiable(in_),
       notIn = notIn == null ? null : List<String>.unmodifiable(notIn);

  final String? eq;

  final List<String>? in_;

  final bool? isNull;

  final String? notEq;

  final List<String>? notIn;

  static const IdOperatorsLenses lenses = IdOperatorsLenses();

  static const String eqPointer = '/eq';

  static const String in_Pointer = '/in_';

  static const String isNullPointer = '/isNull';

  static const String notEqPointer = '/notEq';

  static const String notInPointer = '/notIn';

  IdOperatorsCopyWith get copyWith => _IdOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IdOperators &&
        this.eq == other.eq &&
        ZorphyCollections.equals(this.in_, other.in_) &&
        this.isNull == other.isNull &&
        this.notEq == other.notEq &&
        ZorphyCollections.equals(this.notIn, other.notIn);
  }

  @override
  int get hashCode => Object.hashAll([
    eq,
    ZorphyCollections.hash(in_),
    isNull,
    notEq,
    ZorphyCollections.hash(notIn),
  ]);

  @override
  String toString() =>
      'IdOperators(eq: ${eq}, in_: ${in_}, isNull: ${isNull}, notEq: ${notEq}, notIn: ${notIn})';

  static ZorphyBoundaryResult<IdOperators> fromWire(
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
      return BoundaryErr<IdOperators>(
        targetType: 'IdOperators',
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
        if (!<String>{'eq', 'in_', 'isNull', 'notEq', 'notIn'}.contains(key)) {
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
    final Object? raw_eq = rawMap['eq'];
    String? _eq;
    if (raw_eq != null) {
      _eq = _boundaryAs<String>(raw_eq, eqPointer, violations);
    }
    final Object? raw_in_ = rawMap['in_'];
    List<String>? _in_;
    if (raw_in_ != null) {
      final list_in_ = _boundaryList(raw_in_, in_Pointer, violations);
      if (list_in_ != null) {
        final decoded_in_ = <String>[];
        for (var i = 0; i < list_in_.length; i++) {
          final path_in_ = in_Pointer + '[$i]';
          final element_in_ = _boundaryAs<String>(
            list_in_[i],
            path_in_,
            violations,
          );
          if (element_in_ != null) {
            decoded_in_.add(element_in_);
          }
        }
        _in_ = decoded_in_;
      }
    }
    final Object? raw_isNull = rawMap['isNull'];
    bool? _isNull;
    if (raw_isNull != null) {
      _isNull = _boundaryAs<bool>(raw_isNull, isNullPointer, violations);
    }
    final Object? raw_notEq = rawMap['notEq'];
    String? _notEq;
    if (raw_notEq != null) {
      _notEq = _boundaryAs<String>(raw_notEq, notEqPointer, violations);
    }
    final Object? raw_notIn = rawMap['notIn'];
    List<String>? _notIn;
    if (raw_notIn != null) {
      final list_notIn = _boundaryList(raw_notIn, notInPointer, violations);
      if (list_notIn != null) {
        final decoded_notIn = <String>[];
        for (var i = 0; i < list_notIn.length; i++) {
          final path_notIn = notInPointer + '[$i]';
          final element_notIn = _boundaryAs<String>(
            list_notIn[i],
            path_notIn,
            violations,
          );
          if (element_notIn != null) {
            decoded_notIn.add(element_notIn);
          }
        }
        _notIn = decoded_notIn;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<IdOperators>(
        targetType: 'IdOperators',
        violations: violations,
      );
    }
    return BoundaryOk<IdOperators>(
      IdOperators.fromTrusted(
        eq: _eq,
        in_: _in_,
        isNull: _isNull,
        notEq: _notEq,
        notIn: _notIn,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IdOperators',
      );
    }
    final map = <String, Object?>{};
    final _eq = this.eq;
    if (_eq != null) {
      map['eq'] = _eq;
    }
    final _in_ = this.in_;
    if (_in_ != null) {
      map['in_'] = _in_;
    }
    final _isNull = this.isNull;
    if (_isNull != null) {
      map['isNull'] = _isNull;
    }
    final _notEq = this.notEq;
    if (_notEq != null) {
      map['notEq'] = _notEq;
    }
    final _notIn = this.notIn;
    if (_notIn != null) {
      map['notIn'] = _notIn;
    }
    return map;
  }

  static ZorphyBoundaryResult<IdOperators> fromJson(Map<String, dynamic> json) {
    return IdOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IdOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IdOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      eqPointer => ZorphyLens<IdOperators, Object?>(
        path: eqPointer,
        get: (root) => root.eq,
        set: (root, value) => root.copyWith(eq: value as String?),
      ),
      in_Pointer => ZorphyLens<IdOperators, Object?>(
        path: in_Pointer,
        get: (root) => root.in_,
        set: (root, value) => root.copyWith(in_: value as List<String>?),
      ),
      isNullPointer => ZorphyLens<IdOperators, Object?>(
        path: isNullPointer,
        get: (root) => root.isNull,
        set: (root, value) => root.copyWith(isNull: value as bool?),
      ),
      notEqPointer => ZorphyLens<IdOperators, Object?>(
        path: notEqPointer,
        get: (root) => root.notEq,
        set: (root, value) => root.copyWith(notEq: value as String?),
      ),
      notInPointer => ZorphyLens<IdOperators, Object?>(
        path: notInPointer,
        get: (root) => root.notIn,
        set: (root, value) => root.copyWith(notIn: value as List<String>?),
      ),
      _ => null,
    };
  }
}

abstract interface class IdOperatorsCopyWith {
  IdOperators call({
    String? eq,
    List<String>? in_,
    bool? isNull,
    String? notEq,
    List<String>? notIn,
  });
}

final class _IdOperatorsCopyWith implements IdOperatorsCopyWith {
  const _IdOperatorsCopyWith(this._value);

  final IdOperators _value;

  @override
  IdOperators call({
    Object? eq = _sentinel,
    Object? in_ = _sentinel,
    Object? isNull = _sentinel,
    Object? notEq = _sentinel,
    Object? notIn = _sentinel,
  }) {
    _value;
    return IdOperators.fromTrusted(
      eq: _zorphyCopyWithIdentical(eq, _sentinel) ? _value.eq : eq as String?,
      in_: _zorphyCopyWithIdentical(in_, _sentinel)
          ? _value.in_
          : in_ as List<String>?,
      isNull: _zorphyCopyWithIdentical(isNull, _sentinel)
          ? _value.isNull
          : isNull as bool?,
      notEq: _zorphyCopyWithIdentical(notEq, _sentinel)
          ? _value.notEq
          : notEq as String?,
      notIn: _zorphyCopyWithIdentical(notIn, _sentinel)
          ? _value.notIn
          : notIn as List<String>?,
    );
  }
}

class IdOperatorsMockData {
  IdOperatorsMockData._();

  static IdOperators single({int seed = 0, int depth = 0}) {
    return IdOperators.fromTrusted(
      eq: 'eq-${seed}',
      in_: ['in--${seed}'],
      isNull: (seed + 361) % 2 == 0,
      notEq: 'noteq-${seed}',
      notIn: ['notin-${seed}'],
    );
  }

  static IdOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IdOperators> list({int count = 10}) {
    return List<IdOperators>.generate(count, (index) => single(seed: index));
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

/// Typed lenses over [IdOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IdOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IdOperatorsLenses {
  const IdOperatorsLenses();

  ZorphyLens<IdOperators, String?> get eq =>
      const ZorphyLens<IdOperators, String?>(
        path: IdOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static String? _getEq(IdOperators root) => root.eq;

  static IdOperators _setEq(IdOperators root, String? value) =>
      root.copyWith(eq: value);

  ZorphyLens<IdOperators, List<String>?> get in_ =>
      const ZorphyLens<IdOperators, List<String>?>(
        path: IdOperators.in_Pointer,
        get: _getIn_,
        set: _setIn_,
      );

  static List<String>? _getIn_(IdOperators root) => root.in_;

  static IdOperators _setIn_(IdOperators root, List<String>? value) =>
      root.copyWith(in_: value);

  ZorphyLens<IdOperators, bool?> get isNull =>
      const ZorphyLens<IdOperators, bool?>(
        path: IdOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static bool? _getIsNull(IdOperators root) => root.isNull;

  static IdOperators _setIsNull(IdOperators root, bool? value) =>
      root.copyWith(isNull: value);

  ZorphyLens<IdOperators, String?> get notEq =>
      const ZorphyLens<IdOperators, String?>(
        path: IdOperators.notEqPointer,
        get: _getNotEq,
        set: _setNotEq,
      );

  static String? _getNotEq(IdOperators root) => root.notEq;

  static IdOperators _setNotEq(IdOperators root, String? value) =>
      root.copyWith(notEq: value);

  ZorphyLens<IdOperators, List<String>?> get notIn =>
      const ZorphyLens<IdOperators, List<String>?>(
        path: IdOperators.notInPointer,
        get: _getNotIn,
        set: _setNotIn,
      );

  static List<String>? _getNotIn(IdOperators root) => root.notIn;

  static IdOperators _setNotIn(IdOperators root, List<String>? value) =>
      root.copyWith(notIn: value);
}

/// Typed field descriptors over [IdOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IdOperatorsFields.all`.
abstract final class IdOperatorsFields {
  static const ZorphyField<IdOperators, String?> eq =
      ZorphyField<IdOperators, String?>(
        name: 'eq',
        jsonKey: 'eq',
        pointer: IdOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static const ZorphyField<IdOperators, List<String>?> in_ =
      ZorphyField<IdOperators, List<String>?>(
        name: 'in_',
        jsonKey: 'in_',
        pointer: IdOperators.in_Pointer,
        get: _getIn_,
        set: _setIn_,
      );

  static const ZorphyField<IdOperators, bool?> isNull =
      ZorphyField<IdOperators, bool?>(
        name: 'isNull',
        jsonKey: 'isNull',
        pointer: IdOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static const ZorphyField<IdOperators, String?> notEq =
      ZorphyField<IdOperators, String?>(
        name: 'notEq',
        jsonKey: 'notEq',
        pointer: IdOperators.notEqPointer,
        get: _getNotEq,
        set: _setNotEq,
      );

  static const ZorphyField<IdOperators, List<String>?> notIn =
      ZorphyField<IdOperators, List<String>?>(
        name: 'notIn',
        jsonKey: 'notIn',
        pointer: IdOperators.notInPointer,
        get: _getNotIn,
        set: _setNotIn,
      );

  static final List<ZorphyField<IdOperators, Object?>> all = List.unmodifiable([
    eq.asObject,
    in_.asObject,
    isNull.asObject,
    notEq.asObject,
    notIn.asObject,
  ]);

  static String? _getEq(IdOperators root) => root.eq;

  static IdOperators _setEq(IdOperators root, String? value) =>
      root.copyWith(eq: value);

  static List<String>? _getIn_(IdOperators root) => root.in_;

  static IdOperators _setIn_(IdOperators root, List<String>? value) =>
      root.copyWith(in_: value);

  static bool? _getIsNull(IdOperators root) => root.isNull;

  static IdOperators _setIsNull(IdOperators root, bool? value) =>
      root.copyWith(isNull: value);

  static String? _getNotEq(IdOperators root) => root.notEq;

  static IdOperators _setNotEq(IdOperators root, String? value) =>
      root.copyWith(notEq: value);

  static List<String>? _getNotIn(IdOperators root) => root.notIn;

  static IdOperators _setNotIn(IdOperators root, List<String>? value) =>
      root.copyWith(notIn: value);
}
