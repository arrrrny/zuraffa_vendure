// dart format width=80
part of 'current_user_channel.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CurrentUserChannel
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const CurrentUserChannel.fromTrusted({
    this.code,
    required this.id,
    required this.token,
  });

  final String? code;

  final String id;

  final String token;

  static const CurrentUserChannelLenses lenses = CurrentUserChannelLenses();

  static const ZorphySingleKeyDescriptor<CurrentUserChannel> descriptor =
      _CurrentUserChannelDescriptor._();

  static const String codePointer = '/code';

  static const String idPointer = '/id';

  static const String tokenPointer = '/token';

  CurrentUserChannelCopyWith get copyWith => _CurrentUserChannelCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CurrentUserChannel &&
        this.code == other.code &&
        this.id == other.id &&
        this.token == other.token;
  }

  @override
  int get hashCode => Object.hashAll([code, id, token]);

  @override
  String toString() =>
      'CurrentUserChannel(code: ${code}, id: ${id}, token: ${token})';

  String get principalKey => id;

  static ZorphyBoundaryResult<CurrentUserChannel> fromWire(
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
      return BoundaryErr<CurrentUserChannel>(
        targetType: 'CurrentUserChannel',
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
        if (!<String>{'code', 'id', 'token'}.contains(key)) {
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
    final Object? raw_code = rawMap['code'];
    String? _code;
    if (raw_code != null) {
      _code = _boundaryAs<String>(raw_code, codePointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_token = rawMap['token'];
    final String? _token = _boundaryAs<String>(
      raw_token,
      tokenPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<CurrentUserChannel>(
        targetType: 'CurrentUserChannel',
        violations: violations,
      );
    }
    return BoundaryOk<CurrentUserChannel>(
      CurrentUserChannel.fromTrusted(code: _code, id: _id!, token: _token!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CurrentUserChannel',
      );
    }
    final map = <String, Object?>{};
    final _code = this.code;
    if (_code != null) {
      map['code'] = _code;
    }
    map['id'] = this.id;
    map['token'] = this.token;
    return map;
  }

  static ZorphyBoundaryResult<CurrentUserChannel> fromJson(
    Map<String, dynamic> json,
  ) {
    return CurrentUserChannel.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CurrentUserChannel].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CurrentUserChannel, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      codePointer => ZorphyLens<CurrentUserChannel, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String?),
      ),
      idPointer => ZorphyLens<CurrentUserChannel, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      tokenPointer => ZorphyLens<CurrentUserChannel, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CurrentUserChannelCopyWith {
  CurrentUserChannel call({String? code, String? id, String? token});
}

final class _CurrentUserChannelCopyWith implements CurrentUserChannelCopyWith {
  const _CurrentUserChannelCopyWith(this._value);

  final CurrentUserChannel _value;

  @override
  CurrentUserChannel call({
    Object? code = _sentinel,
    Object? id,
    Object? token,
  }) {
    _value;
    return CurrentUserChannel.fromTrusted(
      code: _zorphyCopyWithIdentical(code, _sentinel)
          ? _value.code
          : code as String?,
      id: id == null ? _value.id : id as String,
      token: token == null ? _value.token : token as String,
    );
  }
}

final class CurrentUserChannelPatch implements ZorphyPatch<CurrentUserChannel> {
  CurrentUserChannelPatch({
    PatchValue<String?> code = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> token = const PatchValue.unchanged(),
  }) : code = code,
       id = id,
       token = token;

  final PatchValue<String?> code;

  final PatchValue<String> id;

  final PatchValue<String> token;

  CurrentUserChannelPatch withCode(String? value) {
    return CurrentUserChannelPatch(
      code: PatchValue.set(value),
      id: this.id,
      token: this.token,
    );
  }

  CurrentUserChannelPatch withId(String value) {
    return CurrentUserChannelPatch(
      code: this.code,
      id: PatchValue.set(value),
      token: this.token,
    );
  }

  CurrentUserChannelPatch withToken(String value) {
    return CurrentUserChannelPatch(
      code: this.code,
      id: this.id,
      token: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return code.isUnchanged && id.isUnchanged && token.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CurrentUserChannel.codePointer
            : '${CurrentUserChannel.codePointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CurrentUserChannel.idPointer
            : '${CurrentUserChannel.idPointer}$pointer',
      );
    }
    for (final pointer in this.token.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CurrentUserChannel.tokenPointer
            : '${CurrentUserChannel.tokenPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CurrentUserChannel apply(covariant CurrentUserChannel target) {
    if (isEmpty) return target;
    return target.copyWith(
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      token: this.token.isUnchanged ? target.token : this.token.valueOrNull,
    );
  }

  @override
  CurrentUserChannelPatch compose(ZorphyPatch<CurrentUserChannel> next) {
    if (next.isEmpty) return this;
    if (next is! CurrentUserChannelPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CurrentUserChannelPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CurrentUserChannelPatch(
      code: next.code.isUnchanged ? this.code : next.code,
      id: next.id.isUnchanged ? this.id : next.id,
      token: next.token.isUnchanged ? this.token : next.token,
    );
  }

  @override
  CurrentUserChannelPatch invert(CurrentUserChannel before) {
    return CurrentUserChannelPatch(
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      token: this.token.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.token),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.token.isSet) wire['token'] = this.token.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CurrentUserChannel',
      'patchKind': 'CurrentUserChannel',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CurrentUserChannelPatch diff(
    CurrentUserChannel previous,
    CurrentUserChannel next,
  ) {
    if (identical(previous, next)) return CurrentUserChannelPatch();
    final patch_code = previous.code != next.code
        ? PatchValue<String?>.set(next.code)
        : const PatchValue<String?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_token = previous.token != next.token
        ? PatchValue<String>.set(next.token)
        : const PatchValue<String>.unchanged();
    return CurrentUserChannelPatch(
      code: patch_code,
      id: patch_id,
      token: patch_token,
    );
  }

  static ZorphyBoundaryResult<CurrentUserChannelPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String?>? codeValue;
    if (ops != null && ops.containsKey('code')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['code'],
        '$prefix/code',
        violations,
      );
      codeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final codeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/code',
          violations,
        );
        return codeDecoded == null
            ? null
            : PatchValue<String?>.set(codeDecoded);
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<String>? tokenValue;
    if (ops != null && ops.containsKey('token')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['token'],
        '$prefix/token',
        violations,
      );
      tokenValue = (() {
        final tokenDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/token',
          violations,
        );
        return tokenDecoded == null
            ? null
            : PatchValue<String>.set(tokenDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CurrentUserChannelPatch>(
        targetType: 'CurrentUserChannelPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CurrentUserChannelPatch>(
      CurrentUserChannelPatch(
        code: codeValue ?? const PatchValue<String?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        token: tokenValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class CurrentUserChannelMockData {
  CurrentUserChannelMockData._();

  static CurrentUserChannel single({int seed = 0, int depth = 0}) {
    return CurrentUserChannel.fromTrusted(
      code: 'code-${seed}',
      id: 'id-${seed}',
      token: 'token-${seed}',
    );
  }

  static CurrentUserChannel? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CurrentUserChannel> list({int count = 10}) {
    return List<CurrentUserChannel>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static CurrentUserChannelPatch samplePatch() {
    var patch = CurrentUserChannelPatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withToken('token-${0}');
    return patch;
  }
}

class CurrentUserChannelWireFixtures {
  CurrentUserChannelWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CurrentUserChannelMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('token'));
    maps.add(Map<String, Object?>.of(base)..['token'] = 12345);
    return maps;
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

/// Typed lenses over [CurrentUserChannel] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CurrentUserChannel.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CurrentUserChannelLenses {
  const CurrentUserChannelLenses();

  ZorphyLens<CurrentUserChannel, String?> get code =>
      const ZorphyLens<CurrentUserChannel, String?>(
        path: CurrentUserChannel.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String? _getCode(CurrentUserChannel root) => root.code;

  static CurrentUserChannel _setCode(CurrentUserChannel root, String? value) =>
      root.copyWith(code: value);

  ZorphyLens<CurrentUserChannel, String> get id =>
      const ZorphyLens<CurrentUserChannel, String>(
        path: CurrentUserChannel.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(CurrentUserChannel root) => root.id;

  static CurrentUserChannel _setId(CurrentUserChannel root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<CurrentUserChannel, String> get token =>
      const ZorphyLens<CurrentUserChannel, String>(
        path: CurrentUserChannel.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static String _getToken(CurrentUserChannel root) => root.token;

  static CurrentUserChannel _setToken(CurrentUserChannel root, String value) =>
      root.copyWith(token: value);
}

/// Typed field descriptors over [CurrentUserChannel] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CurrentUserChannelFields.all`.
abstract final class CurrentUserChannelFields {
  static const ZorphyField<CurrentUserChannel, String?> code =
      ZorphyField<CurrentUserChannel, String?>(
        name: 'code',
        jsonKey: 'code',
        pointer: CurrentUserChannel.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<CurrentUserChannel, String> id =
      ZorphyField<CurrentUserChannel, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: CurrentUserChannel.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<CurrentUserChannel, String> token =
      ZorphyField<CurrentUserChannel, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: CurrentUserChannel.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static final List<ZorphyField<CurrentUserChannel, Object?>> all =
      List.unmodifiable([code.asObject, id.asObject, token.asObject]);

  static String? _getCode(CurrentUserChannel root) => root.code;

  static CurrentUserChannel _setCode(CurrentUserChannel root, String? value) =>
      root.copyWith(code: value);

  static String _getId(CurrentUserChannel root) => root.id;

  static CurrentUserChannel _setId(CurrentUserChannel root, String value) =>
      root.copyWith(id: value);

  static String _getToken(CurrentUserChannel root) => root.token;

  static CurrentUserChannel _setToken(CurrentUserChannel root, String value) =>
      root.copyWith(token: value);
}

/// The reflection-free descriptor for [CurrentUserChannel] (issue #251).
final class _CurrentUserChannelDescriptor
    implements ZorphySingleKeyDescriptor<CurrentUserChannel> {
  const _CurrentUserChannelDescriptor._();

  String get typeName {
    return 'CurrentUserChannel';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<CurrentUserChannel, Object?>> get principalKeyFields {
    return [
      Field<CurrentUserChannel, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<CurrentUserChannel, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(CurrentUserChannel entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(CurrentUserChannel entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'CurrentUserChannel',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(CurrentUserChannel entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  Object? keyComponent(CurrentUserChannel entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: CurrentUserChannel.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'CurrentUserChannel',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<CurrentUserChannel, Object?>> get fields {
    return [
      Field<CurrentUserChannel, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String?),
      ),
      Field<CurrentUserChannel, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<CurrentUserChannel, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
    ];
  }

  List<ZorphyIndex<CurrentUserChannel>> get indexes {
    return const <ZorphyIndex<CurrentUserChannel>>[];
  }

  ZorphyPatch<CurrentUserChannel> diff(
    CurrentUserChannel previous,
    CurrentUserChannel next,
  ) {
    return CurrentUserChannelPatch.diff(previous, next);
  }

  CurrentUserChannel applyPatch(
    CurrentUserChannel entity,
    ZorphyPatch<CurrentUserChannel> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(CurrentUserChannel entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CurrentUserChannel> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CurrentUserChannel.fromWire(raw, mode: mode);
  }

  Object principalKeyOf(CurrentUserChannel entity) {
    return entity.id;
  }

  Field<CurrentUserChannel, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<CurrentUserChannel> a,
    ZorphyPatch<CurrentUserChannel> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<CurrentUserChannel> composePatches(
    ZorphyPatch<CurrentUserChannel> base,
    ZorphyPatch<CurrentUserChannel> next,
  ) {
    return base.compose(next);
  }
}
