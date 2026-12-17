// dart format width=80
part of 'request_update_customer_email_address_operation.dart';

// ignore_for_file: type=lint
final class RequestUpdateCustomerEmailAddressVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestUpdateCustomerEmailAddressVariables.fromTrusted({
    required this.password,
    required this.newEmailAddress,
  });

  final String password;

  final String newEmailAddress;

  static const RequestUpdateCustomerEmailAddressVariablesLenses lenses =
      RequestUpdateCustomerEmailAddressVariablesLenses();

  static const ZorphyValueDescriptor<RequestUpdateCustomerEmailAddressVariables>
  descriptor = _RequestUpdateCustomerEmailAddressVariablesDescriptor._();

  static const String passwordPointer = '/password';

  static const String newEmailAddressPointer = '/newEmailAddress';

  RequestUpdateCustomerEmailAddressVariablesCopyWith get copyWith =>
      _RequestUpdateCustomerEmailAddressVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RequestUpdateCustomerEmailAddressVariables &&
        this.password == other.password &&
        this.newEmailAddress == other.newEmailAddress;
  }

  @override
  int get hashCode => Object.hashAll([password, newEmailAddress]);

  @override
  String toString() =>
      'RequestUpdateCustomerEmailAddressVariables(password: ${password}, newEmailAddress: ${newEmailAddress})';

  static ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressVariables>
  fromWire(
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
      return BoundaryErr<RequestUpdateCustomerEmailAddressVariables>(
        targetType: 'RequestUpdateCustomerEmailAddressVariables',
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
        if (!<String>{'password', 'newEmailAddress'}.contains(key)) {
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
    final Object? raw_password = rawMap['password'];
    final String? _password = _boundaryAs<String>(
      raw_password,
      passwordPointer,
      violations,
    );
    final Object? raw_newEmailAddress = rawMap['newEmailAddress'];
    final String? _newEmailAddress = _boundaryAs<String>(
      raw_newEmailAddress,
      newEmailAddressPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<RequestUpdateCustomerEmailAddressVariables>(
        targetType: 'RequestUpdateCustomerEmailAddressVariables',
        violations: violations,
      );
    }
    return BoundaryOk<RequestUpdateCustomerEmailAddressVariables>(
      RequestUpdateCustomerEmailAddressVariables.fromTrusted(
        password: _password!,
        newEmailAddress: _newEmailAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestUpdateCustomerEmailAddressVariables',
      );
    }
    final map = <String, Object?>{};
    map['password'] = this.password;
    map['newEmailAddress'] = this.newEmailAddress;
    return map;
  }

  static ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressVariables>
  fromJson(Map<String, dynamic> json) {
    return RequestUpdateCustomerEmailAddressVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestUpdateCustomerEmailAddressVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RequestUpdateCustomerEmailAddressVariables, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      passwordPointer =>
        ZorphyLens<RequestUpdateCustomerEmailAddressVariables, Object?>(
          path: passwordPointer,
          get: (root) => root.password,
          set: (root, value) => root.copyWith(password: value as String),
        ),
      newEmailAddressPointer =>
        ZorphyLens<RequestUpdateCustomerEmailAddressVariables, Object?>(
          path: newEmailAddressPointer,
          get: (root) => root.newEmailAddress,
          set: (root, value) => root.copyWith(newEmailAddress: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class RequestUpdateCustomerEmailAddressVariablesCopyWith {
  RequestUpdateCustomerEmailAddressVariables call({
    String? password,
    String? newEmailAddress,
  });
}

final class _RequestUpdateCustomerEmailAddressVariablesCopyWith
    implements RequestUpdateCustomerEmailAddressVariablesCopyWith {
  const _RequestUpdateCustomerEmailAddressVariablesCopyWith(this._value);

  final RequestUpdateCustomerEmailAddressVariables _value;

  @override
  RequestUpdateCustomerEmailAddressVariables call({
    Object? password,
    Object? newEmailAddress,
  }) {
    _value;
    return RequestUpdateCustomerEmailAddressVariables.fromTrusted(
      password: password == null ? _value.password : password as String,
      newEmailAddress: newEmailAddress == null
          ? _value.newEmailAddress
          : newEmailAddress as String,
    );
  }
}

class RequestUpdateCustomerEmailAddressVariablesMockData {
  RequestUpdateCustomerEmailAddressVariablesMockData._();

  static RequestUpdateCustomerEmailAddressVariables single({
    int seed = 0,
    int depth = 0,
  }) {
    return RequestUpdateCustomerEmailAddressVariables.fromTrusted(
      password: 'password-${seed}',
      newEmailAddress: 'newemailaddress-${seed}',
    );
  }

  static RequestUpdateCustomerEmailAddressVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestUpdateCustomerEmailAddressVariables> list({
    int count = 10,
  }) {
    return List<RequestUpdateCustomerEmailAddressVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

final class RequestUpdateCustomerEmailAddressData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestUpdateCustomerEmailAddressData.fromTrusted({
    required this.requestUpdateCustomerEmailAddress,
  });

  final Object requestUpdateCustomerEmailAddress;

  static const RequestUpdateCustomerEmailAddressDataLenses lenses =
      RequestUpdateCustomerEmailAddressDataLenses();

  static const ZorphyValueDescriptor<RequestUpdateCustomerEmailAddressData>
  descriptor = _RequestUpdateCustomerEmailAddressDataDescriptor._();

  static const String requestUpdateCustomerEmailAddressPointer =
      '/requestUpdateCustomerEmailAddress';

  RequestUpdateCustomerEmailAddressDataCopyWith get copyWith =>
      _RequestUpdateCustomerEmailAddressDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RequestUpdateCustomerEmailAddressData &&
        this.requestUpdateCustomerEmailAddress ==
            other.requestUpdateCustomerEmailAddress;
  }

  @override
  int get hashCode => Object.hashAll([requestUpdateCustomerEmailAddress]);

  @override
  String toString() =>
      'RequestUpdateCustomerEmailAddressData(requestUpdateCustomerEmailAddress: ${requestUpdateCustomerEmailAddress})';

  static ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressData> fromWire(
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
      return BoundaryErr<RequestUpdateCustomerEmailAddressData>(
        targetType: 'RequestUpdateCustomerEmailAddressData',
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
        if (!<String>{'requestUpdateCustomerEmailAddress'}.contains(key)) {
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
    final Object? raw_requestUpdateCustomerEmailAddress =
        rawMap['requestUpdateCustomerEmailAddress'];
    final Object? _requestUpdateCustomerEmailAddress = _boundaryAs<Object>(
      raw_requestUpdateCustomerEmailAddress,
      requestUpdateCustomerEmailAddressPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<RequestUpdateCustomerEmailAddressData>(
        targetType: 'RequestUpdateCustomerEmailAddressData',
        violations: violations,
      );
    }
    return BoundaryOk<RequestUpdateCustomerEmailAddressData>(
      RequestUpdateCustomerEmailAddressData.fromTrusted(
        requestUpdateCustomerEmailAddress: _requestUpdateCustomerEmailAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestUpdateCustomerEmailAddressData',
      );
    }
    final map = <String, Object?>{};
    map['requestUpdateCustomerEmailAddress'] =
        this.requestUpdateCustomerEmailAddress;
    return map;
  }

  static ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressData> fromJson(
    Map<String, dynamic> json,
  ) {
    return RequestUpdateCustomerEmailAddressData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestUpdateCustomerEmailAddressData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RequestUpdateCustomerEmailAddressData, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      requestUpdateCustomerEmailAddressPointer =>
        ZorphyLens<RequestUpdateCustomerEmailAddressData, Object?>(
          path: requestUpdateCustomerEmailAddressPointer,
          get: (root) => root.requestUpdateCustomerEmailAddress,
          set: (root, value) =>
              root.copyWith(requestUpdateCustomerEmailAddress: value as Object),
        ),
      _ => null,
    };
  }
}

abstract interface class RequestUpdateCustomerEmailAddressDataCopyWith {
  RequestUpdateCustomerEmailAddressData call({
    Object? requestUpdateCustomerEmailAddress,
  });
}

final class _RequestUpdateCustomerEmailAddressDataCopyWith
    implements RequestUpdateCustomerEmailAddressDataCopyWith {
  const _RequestUpdateCustomerEmailAddressDataCopyWith(this._value);

  final RequestUpdateCustomerEmailAddressData _value;

  @override
  RequestUpdateCustomerEmailAddressData call({
    Object? requestUpdateCustomerEmailAddress,
  }) {
    _value;
    return RequestUpdateCustomerEmailAddressData.fromTrusted(
      requestUpdateCustomerEmailAddress:
          requestUpdateCustomerEmailAddress == null
          ? _value.requestUpdateCustomerEmailAddress
          : requestUpdateCustomerEmailAddress,
    );
  }
}

class RequestUpdateCustomerEmailAddressDataMockData {
  RequestUpdateCustomerEmailAddressDataMockData._();

  static RequestUpdateCustomerEmailAddressData single({
    int seed = 0,
    int depth = 0,
  }) {
    throw UnsupportedError(
      'RequestUpdateCustomerEmailAddressDataMockData has no seedable value: requestUpdateCustomerEmailAddress is Object, which this emitter cannot seed',
    );
  }

  static RequestUpdateCustomerEmailAddressData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestUpdateCustomerEmailAddressData> list({int count = 10}) {
    return List<RequestUpdateCustomerEmailAddressData>.generate(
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

/// Typed lenses over [RequestUpdateCustomerEmailAddressVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestUpdateCustomerEmailAddressVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestUpdateCustomerEmailAddressVariablesLenses {
  const RequestUpdateCustomerEmailAddressVariablesLenses();

  ZorphyLens<RequestUpdateCustomerEmailAddressVariables, String> get password =>
      const ZorphyLens<RequestUpdateCustomerEmailAddressVariables, String>(
        path: RequestUpdateCustomerEmailAddressVariables.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static String _getPassword(RequestUpdateCustomerEmailAddressVariables root) =>
      root.password;

  static RequestUpdateCustomerEmailAddressVariables _setPassword(
    RequestUpdateCustomerEmailAddressVariables root,
    String value,
  ) => root.copyWith(password: value);

  ZorphyLens<RequestUpdateCustomerEmailAddressVariables, String>
  get newEmailAddress =>
      const ZorphyLens<RequestUpdateCustomerEmailAddressVariables, String>(
        path: RequestUpdateCustomerEmailAddressVariables.newEmailAddressPointer,
        get: _getNewEmailAddress,
        set: _setNewEmailAddress,
      );

  static String _getNewEmailAddress(
    RequestUpdateCustomerEmailAddressVariables root,
  ) => root.newEmailAddress;

  static RequestUpdateCustomerEmailAddressVariables _setNewEmailAddress(
    RequestUpdateCustomerEmailAddressVariables root,
    String value,
  ) => root.copyWith(newEmailAddress: value);
}

/// Typed lenses over [RequestUpdateCustomerEmailAddressData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestUpdateCustomerEmailAddressData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestUpdateCustomerEmailAddressDataLenses {
  const RequestUpdateCustomerEmailAddressDataLenses();

  ZorphyLens<RequestUpdateCustomerEmailAddressData, Object>
  get requestUpdateCustomerEmailAddress =>
      const ZorphyLens<RequestUpdateCustomerEmailAddressData, Object>(
        path: RequestUpdateCustomerEmailAddressData
            .requestUpdateCustomerEmailAddressPointer,
        get: _getRequestUpdateCustomerEmailAddress,
        set: _setRequestUpdateCustomerEmailAddress,
      );

  static Object _getRequestUpdateCustomerEmailAddress(
    RequestUpdateCustomerEmailAddressData root,
  ) => root.requestUpdateCustomerEmailAddress;

  static RequestUpdateCustomerEmailAddressData
  _setRequestUpdateCustomerEmailAddress(
    RequestUpdateCustomerEmailAddressData root,
    Object value,
  ) => root.copyWith(requestUpdateCustomerEmailAddress: value);
}

/// Typed field descriptors over [RequestUpdateCustomerEmailAddressVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestUpdateCustomerEmailAddressVariablesFields.all`.
abstract final class RequestUpdateCustomerEmailAddressVariablesFields {
  static const ZorphyField<RequestUpdateCustomerEmailAddressVariables, String>
  password = ZorphyField<RequestUpdateCustomerEmailAddressVariables, String>(
    name: 'password',
    jsonKey: 'password',
    pointer: RequestUpdateCustomerEmailAddressVariables.passwordPointer,
    get: _getPassword,
    set: _setPassword,
  );

  static const ZorphyField<RequestUpdateCustomerEmailAddressVariables, String>
  newEmailAddress =
      ZorphyField<RequestUpdateCustomerEmailAddressVariables, String>(
        name: 'newEmailAddress',
        jsonKey: 'newEmailAddress',
        pointer:
            RequestUpdateCustomerEmailAddressVariables.newEmailAddressPointer,
        get: _getNewEmailAddress,
        set: _setNewEmailAddress,
      );

  static final List<
    ZorphyField<RequestUpdateCustomerEmailAddressVariables, Object?>
  >
  all = List.unmodifiable([password.asObject, newEmailAddress.asObject]);

  static String _getPassword(RequestUpdateCustomerEmailAddressVariables root) =>
      root.password;

  static RequestUpdateCustomerEmailAddressVariables _setPassword(
    RequestUpdateCustomerEmailAddressVariables root,
    String value,
  ) => root.copyWith(password: value);

  static String _getNewEmailAddress(
    RequestUpdateCustomerEmailAddressVariables root,
  ) => root.newEmailAddress;

  static RequestUpdateCustomerEmailAddressVariables _setNewEmailAddress(
    RequestUpdateCustomerEmailAddressVariables root,
    String value,
  ) => root.copyWith(newEmailAddress: value);
}

/// Typed field descriptors over [RequestUpdateCustomerEmailAddressData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestUpdateCustomerEmailAddressDataFields.all`.
abstract final class RequestUpdateCustomerEmailAddressDataFields {
  static const ZorphyField<RequestUpdateCustomerEmailAddressData, Object>
  requestUpdateCustomerEmailAddress =
      ZorphyField<RequestUpdateCustomerEmailAddressData, Object>(
        name: 'requestUpdateCustomerEmailAddress',
        jsonKey: 'requestUpdateCustomerEmailAddress',
        pointer: RequestUpdateCustomerEmailAddressData
            .requestUpdateCustomerEmailAddressPointer,
        get: _getRequestUpdateCustomerEmailAddress,
        set: _setRequestUpdateCustomerEmailAddress,
      );

  static final List<ZorphyField<RequestUpdateCustomerEmailAddressData, Object?>>
  all = List.unmodifiable([requestUpdateCustomerEmailAddress.asObject]);

  static Object _getRequestUpdateCustomerEmailAddress(
    RequestUpdateCustomerEmailAddressData root,
  ) => root.requestUpdateCustomerEmailAddress;

  static RequestUpdateCustomerEmailAddressData
  _setRequestUpdateCustomerEmailAddress(
    RequestUpdateCustomerEmailAddressData root,
    Object value,
  ) => root.copyWith(requestUpdateCustomerEmailAddress: value);
}

/// The reflection-free value descriptor for [RequestUpdateCustomerEmailAddressVariables] (arrrrny/zorphy#1167).
final class _RequestUpdateCustomerEmailAddressVariablesDescriptor
    implements
        ZorphyValueDescriptor<RequestUpdateCustomerEmailAddressVariables> {
  const _RequestUpdateCustomerEmailAddressVariablesDescriptor._();

  String get typeName {
    return 'RequestUpdateCustomerEmailAddressVariables';
  }

  List<Field<RequestUpdateCustomerEmailAddressVariables, Object?>> get fields {
    return [
      Field<RequestUpdateCustomerEmailAddressVariables, Object?>(
        'password',
        (entity) => entity.password,
        (entity, value) => entity.copyWith(password: value as String),
      ),
      Field<RequestUpdateCustomerEmailAddressVariables, Object?>(
        'newEmailAddress',
        (entity) => entity.newEmailAddress,
        (entity, value) => entity.copyWith(newEmailAddress: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    RequestUpdateCustomerEmailAddressVariables entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestUpdateCustomerEmailAddressVariables.fromWire(raw, mode: mode);
  }

  Field<RequestUpdateCustomerEmailAddressVariables, Object?>? fieldByPath(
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

/// The reflection-free value descriptor for [RequestUpdateCustomerEmailAddressData] (arrrrny/zorphy#1167).
final class _RequestUpdateCustomerEmailAddressDataDescriptor
    implements ZorphyValueDescriptor<RequestUpdateCustomerEmailAddressData> {
  const _RequestUpdateCustomerEmailAddressDataDescriptor._();

  String get typeName {
    return 'RequestUpdateCustomerEmailAddressData';
  }

  List<Field<RequestUpdateCustomerEmailAddressData, Object?>> get fields {
    return [
      Field<RequestUpdateCustomerEmailAddressData, Object?>(
        'requestUpdateCustomerEmailAddress',
        (entity) => entity.requestUpdateCustomerEmailAddress,
        (entity, value) =>
            entity.copyWith(requestUpdateCustomerEmailAddress: value as Object),
      ),
    ];
  }

  Map<String, Object?> toWire(RequestUpdateCustomerEmailAddressData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestUpdateCustomerEmailAddressData.fromWire(raw, mode: mode);
  }

  Field<RequestUpdateCustomerEmailAddressData, Object?>? fieldByPath(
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
