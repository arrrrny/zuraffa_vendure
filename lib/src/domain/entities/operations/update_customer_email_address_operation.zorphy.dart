// dart format width=80
part of 'update_customer_email_address_operation.dart';

// ignore_for_file: type=lint
final class UpdateCustomerEmailAddressVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerEmailAddressVariables.fromTrusted({required this.token});

  final String token;

  static const UpdateCustomerEmailAddressVariablesLenses lenses =
      UpdateCustomerEmailAddressVariablesLenses();

  static const ZorphyValueDescriptor<UpdateCustomerEmailAddressVariables>
  descriptor = _UpdateCustomerEmailAddressVariablesDescriptor._();

  static const String tokenPointer = '/token';

  UpdateCustomerEmailAddressVariablesCopyWith get copyWith =>
      _UpdateCustomerEmailAddressVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerEmailAddressVariables &&
        this.token == other.token;
  }

  @override
  int get hashCode => Object.hashAll([token]);

  @override
  String toString() => 'UpdateCustomerEmailAddressVariables(token: ${token})';

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressVariables> fromWire(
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
      return BoundaryErr<UpdateCustomerEmailAddressVariables>(
        targetType: 'UpdateCustomerEmailAddressVariables',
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
        if (!<String>{'token'}.contains(key)) {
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
    final Object? raw_token = rawMap['token'];
    final String? _token = _boundaryAs<String>(
      raw_token,
      tokenPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerEmailAddressVariables>(
        targetType: 'UpdateCustomerEmailAddressVariables',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerEmailAddressVariables>(
      UpdateCustomerEmailAddressVariables.fromTrusted(token: _token!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerEmailAddressVariables',
      );
    }
    final map = <String, Object?>{};
    map['token'] = this.token;
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerEmailAddressVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerEmailAddressVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerEmailAddressVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      tokenPointer => ZorphyLens<UpdateCustomerEmailAddressVariables, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerEmailAddressVariablesCopyWith {
  UpdateCustomerEmailAddressVariables call({String? token});
}

final class _UpdateCustomerEmailAddressVariablesCopyWith
    implements UpdateCustomerEmailAddressVariablesCopyWith {
  const _UpdateCustomerEmailAddressVariablesCopyWith(this._value);

  final UpdateCustomerEmailAddressVariables _value;

  @override
  UpdateCustomerEmailAddressVariables call({Object? token}) {
    _value;
    return UpdateCustomerEmailAddressVariables.fromTrusted(
      token: token == null ? _value.token : token as String,
    );
  }
}

class UpdateCustomerEmailAddressVariablesMockData {
  UpdateCustomerEmailAddressVariablesMockData._();

  static UpdateCustomerEmailAddressVariables single({
    int seed = 0,
    int depth = 0,
  }) {
    return UpdateCustomerEmailAddressVariables.fromTrusted(
      token: 'token-${seed}',
    );
  }

  static UpdateCustomerEmailAddressVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerEmailAddressVariables> list({int count = 10}) {
    return List<UpdateCustomerEmailAddressVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

final class UpdateCustomerEmailAddressData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerEmailAddressData.fromTrusted({
    required this.updateCustomerEmailAddress,
  });

  final Object updateCustomerEmailAddress;

  static const UpdateCustomerEmailAddressDataLenses lenses =
      UpdateCustomerEmailAddressDataLenses();

  static const ZorphyValueDescriptor<UpdateCustomerEmailAddressData>
  descriptor = _UpdateCustomerEmailAddressDataDescriptor._();

  static const String updateCustomerEmailAddressPointer =
      '/updateCustomerEmailAddress';

  UpdateCustomerEmailAddressDataCopyWith get copyWith =>
      _UpdateCustomerEmailAddressDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerEmailAddressData &&
        this.updateCustomerEmailAddress == other.updateCustomerEmailAddress;
  }

  @override
  int get hashCode => Object.hashAll([updateCustomerEmailAddress]);

  @override
  String toString() =>
      'UpdateCustomerEmailAddressData(updateCustomerEmailAddress: ${updateCustomerEmailAddress})';

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressData> fromWire(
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
      return BoundaryErr<UpdateCustomerEmailAddressData>(
        targetType: 'UpdateCustomerEmailAddressData',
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
        if (!<String>{'updateCustomerEmailAddress'}.contains(key)) {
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
    final Object? raw_updateCustomerEmailAddress =
        rawMap['updateCustomerEmailAddress'];
    final Object? _updateCustomerEmailAddress = _boundaryAs<Object>(
      raw_updateCustomerEmailAddress,
      updateCustomerEmailAddressPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerEmailAddressData>(
        targetType: 'UpdateCustomerEmailAddressData',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerEmailAddressData>(
      UpdateCustomerEmailAddressData.fromTrusted(
        updateCustomerEmailAddress: _updateCustomerEmailAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerEmailAddressData',
      );
    }
    final map = <String, Object?>{};
    map['updateCustomerEmailAddress'] = this.updateCustomerEmailAddress;
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressData> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerEmailAddressData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerEmailAddressData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerEmailAddressData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      updateCustomerEmailAddressPointer =>
        ZorphyLens<UpdateCustomerEmailAddressData, Object?>(
          path: updateCustomerEmailAddressPointer,
          get: (root) => root.updateCustomerEmailAddress,
          set: (root, value) =>
              root.copyWith(updateCustomerEmailAddress: value as Object),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerEmailAddressDataCopyWith {
  UpdateCustomerEmailAddressData call({Object? updateCustomerEmailAddress});
}

final class _UpdateCustomerEmailAddressDataCopyWith
    implements UpdateCustomerEmailAddressDataCopyWith {
  const _UpdateCustomerEmailAddressDataCopyWith(this._value);

  final UpdateCustomerEmailAddressData _value;

  @override
  UpdateCustomerEmailAddressData call({Object? updateCustomerEmailAddress}) {
    _value;
    return UpdateCustomerEmailAddressData.fromTrusted(
      updateCustomerEmailAddress: updateCustomerEmailAddress == null
          ? _value.updateCustomerEmailAddress
          : updateCustomerEmailAddress,
    );
  }
}

class UpdateCustomerEmailAddressDataMockData {
  UpdateCustomerEmailAddressDataMockData._();

  static UpdateCustomerEmailAddressData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'UpdateCustomerEmailAddressDataMockData has no seedable value: updateCustomerEmailAddress is Object, which this emitter cannot seed',
    );
  }

  static UpdateCustomerEmailAddressData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerEmailAddressData> list({int count = 10}) {
    return List<UpdateCustomerEmailAddressData>.generate(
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

/// Typed lenses over [UpdateCustomerEmailAddressVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerEmailAddressVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerEmailAddressVariablesLenses {
  const UpdateCustomerEmailAddressVariablesLenses();

  ZorphyLens<UpdateCustomerEmailAddressVariables, String> get token =>
      const ZorphyLens<UpdateCustomerEmailAddressVariables, String>(
        path: UpdateCustomerEmailAddressVariables.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static String _getToken(UpdateCustomerEmailAddressVariables root) =>
      root.token;

  static UpdateCustomerEmailAddressVariables _setToken(
    UpdateCustomerEmailAddressVariables root,
    String value,
  ) => root.copyWith(token: value);
}

/// Typed lenses over [UpdateCustomerEmailAddressData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerEmailAddressData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerEmailAddressDataLenses {
  const UpdateCustomerEmailAddressDataLenses();

  ZorphyLens<UpdateCustomerEmailAddressData, Object>
  get updateCustomerEmailAddress =>
      const ZorphyLens<UpdateCustomerEmailAddressData, Object>(
        path: UpdateCustomerEmailAddressData.updateCustomerEmailAddressPointer,
        get: _getUpdateCustomerEmailAddress,
        set: _setUpdateCustomerEmailAddress,
      );

  static Object _getUpdateCustomerEmailAddress(
    UpdateCustomerEmailAddressData root,
  ) => root.updateCustomerEmailAddress;

  static UpdateCustomerEmailAddressData _setUpdateCustomerEmailAddress(
    UpdateCustomerEmailAddressData root,
    Object value,
  ) => root.copyWith(updateCustomerEmailAddress: value);
}

/// Typed field descriptors over [UpdateCustomerEmailAddressVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerEmailAddressVariablesFields.all`.
abstract final class UpdateCustomerEmailAddressVariablesFields {
  static const ZorphyField<UpdateCustomerEmailAddressVariables, String> token =
      ZorphyField<UpdateCustomerEmailAddressVariables, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: UpdateCustomerEmailAddressVariables.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static final List<ZorphyField<UpdateCustomerEmailAddressVariables, Object?>>
  all = List.unmodifiable([token.asObject]);

  static String _getToken(UpdateCustomerEmailAddressVariables root) =>
      root.token;

  static UpdateCustomerEmailAddressVariables _setToken(
    UpdateCustomerEmailAddressVariables root,
    String value,
  ) => root.copyWith(token: value);
}

/// Typed field descriptors over [UpdateCustomerEmailAddressData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerEmailAddressDataFields.all`.
abstract final class UpdateCustomerEmailAddressDataFields {
  static const ZorphyField<UpdateCustomerEmailAddressData, Object>
  updateCustomerEmailAddress =
      ZorphyField<UpdateCustomerEmailAddressData, Object>(
        name: 'updateCustomerEmailAddress',
        jsonKey: 'updateCustomerEmailAddress',
        pointer:
            UpdateCustomerEmailAddressData.updateCustomerEmailAddressPointer,
        get: _getUpdateCustomerEmailAddress,
        set: _setUpdateCustomerEmailAddress,
      );

  static final List<ZorphyField<UpdateCustomerEmailAddressData, Object?>> all =
      List.unmodifiable([updateCustomerEmailAddress.asObject]);

  static Object _getUpdateCustomerEmailAddress(
    UpdateCustomerEmailAddressData root,
  ) => root.updateCustomerEmailAddress;

  static UpdateCustomerEmailAddressData _setUpdateCustomerEmailAddress(
    UpdateCustomerEmailAddressData root,
    Object value,
  ) => root.copyWith(updateCustomerEmailAddress: value);
}

/// The reflection-free value descriptor for [UpdateCustomerEmailAddressVariables] (arrrrny/zorphy#1167).
final class _UpdateCustomerEmailAddressVariablesDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerEmailAddressVariables> {
  const _UpdateCustomerEmailAddressVariablesDescriptor._();

  String get typeName {
    return 'UpdateCustomerEmailAddressVariables';
  }

  List<Field<UpdateCustomerEmailAddressVariables, Object?>> get fields {
    return [
      Field<UpdateCustomerEmailAddressVariables, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerEmailAddressVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerEmailAddressVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerEmailAddressVariables.fromWire(raw, mode: mode);
  }

  Field<UpdateCustomerEmailAddressVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [UpdateCustomerEmailAddressData] (arrrrny/zorphy#1167).
final class _UpdateCustomerEmailAddressDataDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerEmailAddressData> {
  const _UpdateCustomerEmailAddressDataDescriptor._();

  String get typeName {
    return 'UpdateCustomerEmailAddressData';
  }

  List<Field<UpdateCustomerEmailAddressData, Object?>> get fields {
    return [
      Field<UpdateCustomerEmailAddressData, Object?>(
        'updateCustomerEmailAddress',
        (entity) => entity.updateCustomerEmailAddress,
        (entity, value) =>
            entity.copyWith(updateCustomerEmailAddress: value as Object),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerEmailAddressData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerEmailAddressData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerEmailAddressData.fromWire(raw, mode: mode);
  }

  Field<UpdateCustomerEmailAddressData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
