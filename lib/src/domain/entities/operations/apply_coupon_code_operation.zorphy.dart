// dart format width=80
part of 'apply_coupon_code_operation.dart';

// ignore_for_file: type=lint
final class ApplyCouponCodeVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ApplyCouponCodeVariables.fromTrusted({required this.couponCode});

  final String couponCode;

  static const ApplyCouponCodeVariablesLenses lenses =
      ApplyCouponCodeVariablesLenses();

  static const ZorphyValueDescriptor<ApplyCouponCodeVariables> descriptor =
      _ApplyCouponCodeVariablesDescriptor._();

  static const String couponCodePointer = '/couponCode';

  ApplyCouponCodeVariablesCopyWith get copyWith =>
      _ApplyCouponCodeVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApplyCouponCodeVariables &&
        this.couponCode == other.couponCode;
  }

  @override
  int get hashCode => Object.hashAll([couponCode]);

  @override
  String toString() => 'ApplyCouponCodeVariables(couponCode: ${couponCode})';

  static ZorphyBoundaryResult<ApplyCouponCodeVariables> fromWire(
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
      return BoundaryErr<ApplyCouponCodeVariables>(
        targetType: 'ApplyCouponCodeVariables',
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
        if (!<String>{'couponCode'}.contains(key)) {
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
    final Object? raw_couponCode = rawMap['couponCode'];
    final String? _couponCode = _boundaryAs<String>(
      raw_couponCode,
      couponCodePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ApplyCouponCodeVariables>(
        targetType: 'ApplyCouponCodeVariables',
        violations: violations,
      );
    }
    return BoundaryOk<ApplyCouponCodeVariables>(
      ApplyCouponCodeVariables.fromTrusted(couponCode: _couponCode!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ApplyCouponCodeVariables',
      );
    }
    final map = <String, Object?>{};
    map['couponCode'] = this.couponCode;
    return map;
  }

  static ZorphyBoundaryResult<ApplyCouponCodeVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return ApplyCouponCodeVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ApplyCouponCodeVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ApplyCouponCodeVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      couponCodePointer => ZorphyLens<ApplyCouponCodeVariables, Object?>(
        path: couponCodePointer,
        get: (root) => root.couponCode,
        set: (root, value) => root.copyWith(couponCode: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ApplyCouponCodeVariablesCopyWith {
  ApplyCouponCodeVariables call({String? couponCode});
}

final class _ApplyCouponCodeVariablesCopyWith
    implements ApplyCouponCodeVariablesCopyWith {
  const _ApplyCouponCodeVariablesCopyWith(this._value);

  final ApplyCouponCodeVariables _value;

  @override
  ApplyCouponCodeVariables call({Object? couponCode}) {
    _value;
    return ApplyCouponCodeVariables.fromTrusted(
      couponCode: couponCode == null ? _value.couponCode : couponCode as String,
    );
  }
}

class ApplyCouponCodeVariablesMockData {
  ApplyCouponCodeVariablesMockData._();

  static ApplyCouponCodeVariables single({int seed = 0, int depth = 0}) {
    return ApplyCouponCodeVariables.fromTrusted(
      couponCode: 'couponcode-${seed}',
    );
  }

  static ApplyCouponCodeVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ApplyCouponCodeVariables> list({int count = 10}) {
    return List<ApplyCouponCodeVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

final class ApplyCouponCodeData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ApplyCouponCodeData.fromTrusted({required this.applyCouponCode});

  final Object applyCouponCode;

  static const ApplyCouponCodeDataLenses lenses = ApplyCouponCodeDataLenses();

  static const ZorphyValueDescriptor<ApplyCouponCodeData> descriptor =
      _ApplyCouponCodeDataDescriptor._();

  static const String applyCouponCodePointer = '/applyCouponCode';

  ApplyCouponCodeDataCopyWith get copyWith =>
      _ApplyCouponCodeDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApplyCouponCodeData &&
        this.applyCouponCode == other.applyCouponCode;
  }

  @override
  int get hashCode => Object.hashAll([applyCouponCode]);

  @override
  String toString() =>
      'ApplyCouponCodeData(applyCouponCode: ${applyCouponCode})';

  static ZorphyBoundaryResult<ApplyCouponCodeData> fromWire(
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
      return BoundaryErr<ApplyCouponCodeData>(
        targetType: 'ApplyCouponCodeData',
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
        if (!<String>{'applyCouponCode'}.contains(key)) {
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
    final Object? raw_applyCouponCode = rawMap['applyCouponCode'];
    final Object? _applyCouponCode = _boundaryAs<Object>(
      raw_applyCouponCode,
      applyCouponCodePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ApplyCouponCodeData>(
        targetType: 'ApplyCouponCodeData',
        violations: violations,
      );
    }
    return BoundaryOk<ApplyCouponCodeData>(
      ApplyCouponCodeData.fromTrusted(applyCouponCode: _applyCouponCode!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ApplyCouponCodeData',
      );
    }
    final map = <String, Object?>{};
    map['applyCouponCode'] = this.applyCouponCode;
    return map;
  }

  static ZorphyBoundaryResult<ApplyCouponCodeData> fromJson(
    Map<String, dynamic> json,
  ) {
    return ApplyCouponCodeData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ApplyCouponCodeData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ApplyCouponCodeData, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      applyCouponCodePointer => ZorphyLens<ApplyCouponCodeData, Object?>(
        path: applyCouponCodePointer,
        get: (root) => root.applyCouponCode,
        set: (root, value) => root.copyWith(applyCouponCode: value as Object),
      ),
      _ => null,
    };
  }
}

abstract interface class ApplyCouponCodeDataCopyWith {
  ApplyCouponCodeData call({Object? applyCouponCode});
}

final class _ApplyCouponCodeDataCopyWith
    implements ApplyCouponCodeDataCopyWith {
  const _ApplyCouponCodeDataCopyWith(this._value);

  final ApplyCouponCodeData _value;

  @override
  ApplyCouponCodeData call({Object? applyCouponCode}) {
    _value;
    return ApplyCouponCodeData.fromTrusted(
      applyCouponCode: applyCouponCode == null
          ? _value.applyCouponCode
          : applyCouponCode,
    );
  }
}

class ApplyCouponCodeDataMockData {
  ApplyCouponCodeDataMockData._();

  static ApplyCouponCodeData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'ApplyCouponCodeDataMockData has no seedable value: applyCouponCode is Object, which this emitter cannot seed',
    );
  }

  static ApplyCouponCodeData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ApplyCouponCodeData> list({int count = 10}) {
    return List<ApplyCouponCodeData>.generate(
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

/// Typed lenses over [ApplyCouponCodeVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ApplyCouponCodeVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ApplyCouponCodeVariablesLenses {
  const ApplyCouponCodeVariablesLenses();

  ZorphyLens<ApplyCouponCodeVariables, String> get couponCode =>
      const ZorphyLens<ApplyCouponCodeVariables, String>(
        path: ApplyCouponCodeVariables.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static String _getCouponCode(ApplyCouponCodeVariables root) =>
      root.couponCode;

  static ApplyCouponCodeVariables _setCouponCode(
    ApplyCouponCodeVariables root,
    String value,
  ) => root.copyWith(couponCode: value);
}

/// Typed lenses over [ApplyCouponCodeData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ApplyCouponCodeData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ApplyCouponCodeDataLenses {
  const ApplyCouponCodeDataLenses();

  ZorphyLens<ApplyCouponCodeData, Object> get applyCouponCode =>
      const ZorphyLens<ApplyCouponCodeData, Object>(
        path: ApplyCouponCodeData.applyCouponCodePointer,
        get: _getApplyCouponCode,
        set: _setApplyCouponCode,
      );

  static Object _getApplyCouponCode(ApplyCouponCodeData root) =>
      root.applyCouponCode;

  static ApplyCouponCodeData _setApplyCouponCode(
    ApplyCouponCodeData root,
    Object value,
  ) => root.copyWith(applyCouponCode: value);
}

/// Typed field descriptors over [ApplyCouponCodeVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ApplyCouponCodeVariablesFields.all`.
abstract final class ApplyCouponCodeVariablesFields {
  static const ZorphyField<ApplyCouponCodeVariables, String> couponCode =
      ZorphyField<ApplyCouponCodeVariables, String>(
        name: 'couponCode',
        jsonKey: 'couponCode',
        pointer: ApplyCouponCodeVariables.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static final List<ZorphyField<ApplyCouponCodeVariables, Object?>> all =
      List.unmodifiable([couponCode.asObject]);

  static String _getCouponCode(ApplyCouponCodeVariables root) =>
      root.couponCode;

  static ApplyCouponCodeVariables _setCouponCode(
    ApplyCouponCodeVariables root,
    String value,
  ) => root.copyWith(couponCode: value);
}

/// Typed field descriptors over [ApplyCouponCodeData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ApplyCouponCodeDataFields.all`.
abstract final class ApplyCouponCodeDataFields {
  static const ZorphyField<ApplyCouponCodeData, Object> applyCouponCode =
      ZorphyField<ApplyCouponCodeData, Object>(
        name: 'applyCouponCode',
        jsonKey: 'applyCouponCode',
        pointer: ApplyCouponCodeData.applyCouponCodePointer,
        get: _getApplyCouponCode,
        set: _setApplyCouponCode,
      );

  static final List<ZorphyField<ApplyCouponCodeData, Object?>> all =
      List.unmodifiable([applyCouponCode.asObject]);

  static Object _getApplyCouponCode(ApplyCouponCodeData root) =>
      root.applyCouponCode;

  static ApplyCouponCodeData _setApplyCouponCode(
    ApplyCouponCodeData root,
    Object value,
  ) => root.copyWith(applyCouponCode: value);
}

/// The reflection-free value descriptor for [ApplyCouponCodeVariables] (arrrrny/zorphy#1167).
final class _ApplyCouponCodeVariablesDescriptor
    implements ZorphyValueDescriptor<ApplyCouponCodeVariables> {
  const _ApplyCouponCodeVariablesDescriptor._();

  String get typeName {
    return 'ApplyCouponCodeVariables';
  }

  List<Field<ApplyCouponCodeVariables, Object?>> get fields {
    return [
      Field<ApplyCouponCodeVariables, Object?>(
        'couponCode',
        (entity) => entity.couponCode,
        (entity, value) => entity.copyWith(couponCode: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ApplyCouponCodeVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ApplyCouponCodeVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ApplyCouponCodeVariables.fromWire(raw, mode: mode);
  }

  Field<ApplyCouponCodeVariables, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ApplyCouponCodeData] (arrrrny/zorphy#1167).
final class _ApplyCouponCodeDataDescriptor
    implements ZorphyValueDescriptor<ApplyCouponCodeData> {
  const _ApplyCouponCodeDataDescriptor._();

  String get typeName {
    return 'ApplyCouponCodeData';
  }

  List<Field<ApplyCouponCodeData, Object?>> get fields {
    return [
      Field<ApplyCouponCodeData, Object?>(
        'applyCouponCode',
        (entity) => entity.applyCouponCode,
        (entity, value) => entity.copyWith(applyCouponCode: value as Object),
      ),
    ];
  }

  Map<String, Object?> toWire(ApplyCouponCodeData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ApplyCouponCodeData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ApplyCouponCodeData.fromWire(raw, mode: mode);
  }

  Field<ApplyCouponCodeData, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
