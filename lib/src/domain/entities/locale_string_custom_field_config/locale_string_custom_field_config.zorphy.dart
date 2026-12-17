// dart format width=80
part of 'locale_string_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class LocaleStringCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  LocaleStringCustomFieldConfig.fromTrusted({
    List<LocalizedString>? description,
    this.internal,
    List<LocalizedString>? label,
    this.length,
    required this.list,
    required this.name,
    this.nullable,
    this.pattern,
    this.readonly,
    List<Permission>? requiresPermission,
    required this.type,
    Map<String, dynamic>? ui,
  }) : description = description == null
           ? null
           : List<LocalizedString>.unmodifiable(description),
       label = label == null ? null : List<LocalizedString>.unmodifiable(label),
       requiresPermission = requiresPermission == null
           ? null
           : List<Permission>.unmodifiable(requiresPermission),
       ui = ui == null ? null : Map<String, dynamic>.unmodifiable(ui);

  final List<LocalizedString>? description;

  final bool? internal;

  final List<LocalizedString>? label;

  final int? length;

  final bool list;

  final String name;

  final bool? nullable;

  final String? pattern;

  final bool? readonly;

  final List<Permission>? requiresPermission;

  final String type;

  final Map<String, dynamic>? ui;

  static const LocaleStringCustomFieldConfigLenses lenses =
      LocaleStringCustomFieldConfigLenses();

  static const String descriptionPointer = '/description';

  static const String internalPointer = '/internal';

  static const String labelPointer = '/label';

  static const String lengthPointer = '/length';

  static const String listPointer = '/list';

  static const String namePointer = '/name';

  static const String nullablePointer = '/nullable';

  static const String patternPointer = '/pattern';

  static const String readonlyPointer = '/readonly';

  static const String requiresPermissionPointer = '/requiresPermission';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  LocaleStringCustomFieldConfigCopyWith get copyWith =>
      _LocaleStringCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocaleStringCustomFieldConfig &&
        ZorphyCollections.equals(this.description, other.description) &&
        this.internal == other.internal &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.length == other.length &&
        this.list == other.list &&
        this.name == other.name &&
        this.nullable == other.nullable &&
        this.pattern == other.pattern &&
        this.readonly == other.readonly &&
        ZorphyCollections.equals(
          this.requiresPermission,
          other.requiresPermission,
        ) &&
        this.type == other.type &&
        ZorphyCollections.equals(this.ui, other.ui);
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(description),
    internal,
    ZorphyCollections.hash(label),
    length,
    list,
    name,
    nullable,
    pattern,
    readonly,
    ZorphyCollections.hash(requiresPermission),
    type,
    ZorphyCollections.hash(ui),
  ]);

  @override
  String toString() =>
      'LocaleStringCustomFieldConfig(description: ${description}, internal: ${internal}, label: ${label}, length: ${length}, list: ${list}, name: ${name}, nullable: ${nullable}, pattern: ${pattern}, readonly: ${readonly}, requiresPermission: ${requiresPermission}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<LocaleStringCustomFieldConfig> fromWire(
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
      return BoundaryErr<LocaleStringCustomFieldConfig>(
        targetType: 'LocaleStringCustomFieldConfig',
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
          'description',
          'internal',
          'label',
          'length',
          'list',
          'name',
          'nullable',
          'pattern',
          'readonly',
          'requiresPermission',
          'type',
          'ui',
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
    final Object? raw_description = rawMap['description'];
    List<LocalizedString>? _description;
    if (raw_description != null) {
      final list_description = _boundaryList(
        raw_description,
        descriptionPointer,
        violations,
      );
      if (list_description != null) {
        final decoded_description = <LocalizedString>[];
        for (var i = 0; i < list_description.length; i++) {
          final path_description = descriptionPointer + '[$i]';
          final element_description = _boundaryObject(
            list_description[i],
            path_description,
            violations,
          );
          if (element_description != null) {
            LocalizedString.fromWire(
              element_description,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_description.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_description),
              ),
            );
          }
        }
        _description = decoded_description;
      }
    }
    final Object? raw_internal = rawMap['internal'];
    bool? _internal;
    if (raw_internal != null) {
      _internal = _boundaryAs<bool>(raw_internal, internalPointer, violations);
    }
    final Object? raw_label = rawMap['label'];
    List<LocalizedString>? _label;
    if (raw_label != null) {
      final list_label = _boundaryList(raw_label, labelPointer, violations);
      if (list_label != null) {
        final decoded_label = <LocalizedString>[];
        for (var i = 0; i < list_label.length; i++) {
          final path_label = labelPointer + '[$i]';
          final element_label = _boundaryObject(
            list_label[i],
            path_label,
            violations,
          );
          if (element_label != null) {
            LocalizedString.fromWire(
              element_label,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_label.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_label),
              ),
            );
          }
        }
        _label = decoded_label;
      }
    }
    final Object? raw_length = rawMap['length'];
    int? _length;
    if (raw_length != null) {
      _length = _boundaryAs<int>(raw_length, lengthPointer, violations);
    }
    final Object? raw_list = rawMap['list'];
    final bool? _list = _boundaryAs<bool>(raw_list, listPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_nullable = rawMap['nullable'];
    bool? _nullable;
    if (raw_nullable != null) {
      _nullable = _boundaryAs<bool>(raw_nullable, nullablePointer, violations);
    }
    final Object? raw_pattern = rawMap['pattern'];
    String? _pattern;
    if (raw_pattern != null) {
      _pattern = _boundaryAs<String>(raw_pattern, patternPointer, violations);
    }
    final Object? raw_readonly = rawMap['readonly'];
    bool? _readonly;
    if (raw_readonly != null) {
      _readonly = _boundaryAs<bool>(raw_readonly, readonlyPointer, violations);
    }
    final Object? raw_requiresPermission = rawMap['requiresPermission'];
    List<Permission>? _requiresPermission;
    if (raw_requiresPermission != null) {
      final list_requiresPermission = _boundaryList(
        raw_requiresPermission,
        requiresPermissionPointer,
        violations,
      );
      if (list_requiresPermission != null) {
        final decoded_requiresPermission = <Permission>[];
        for (var i = 0; i < list_requiresPermission.length; i++) {
          final path_requiresPermission = requiresPermissionPointer + '[$i]';
          final element_requiresPermission =
              ZorphyPatchWire.enumByName<Permission>(
                Permission.values,
                list_requiresPermission[i],
                path_requiresPermission,
                violations,
              );
          if (element_requiresPermission != null) {
            decoded_requiresPermission.add(element_requiresPermission);
          }
        }
        _requiresPermission = decoded_requiresPermission;
      }
    }
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_ui = rawMap['ui'];
    Map<String, dynamic>? _ui;
    if (raw_ui != null) {
      final map_ui = _boundaryObject(raw_ui, uiPointer, violations);
      if (map_ui != null) {
        final decoded_ui = <String, dynamic>{};
        for (final entry in map_ui.entries) {
          final path_ui =
              uiPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
          if (map_ui[entry.key] == null) {
            decoded_ui[entry.key] = null;
          } else {
            final element_ui = _boundaryAs<dynamic>(
              map_ui[entry.key],
              path_ui,
              violations,
            );
            if (element_ui != null) {
              decoded_ui[entry.key] = element_ui;
            }
          }
        }
        _ui = decoded_ui;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<LocaleStringCustomFieldConfig>(
        targetType: 'LocaleStringCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<LocaleStringCustomFieldConfig>(
      LocaleStringCustomFieldConfig.fromTrusted(
        description: _description,
        internal: _internal,
        label: _label,
        length: _length,
        list: _list!,
        name: _name!,
        nullable: _nullable,
        pattern: _pattern,
        readonly: _readonly,
        requiresPermission: _requiresPermission,
        type: _type!,
        ui: _ui,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding LocaleStringCustomFieldConfig',
      );
    }
    final map = <String, Object?>{};
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    final _internal = this.internal;
    if (_internal != null) {
      map['internal'] = _internal;
    }
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    final _length = this.length;
    if (_length != null) {
      map['length'] = _length;
    }
    map['list'] = this.list;
    map['name'] = this.name;
    final _nullable = this.nullable;
    if (_nullable != null) {
      map['nullable'] = _nullable;
    }
    final _pattern = this.pattern;
    if (_pattern != null) {
      map['pattern'] = _pattern;
    }
    final _readonly = this.readonly;
    if (_readonly != null) {
      map['readonly'] = _readonly;
    }
    final _requiresPermission = this.requiresPermission;
    if (_requiresPermission != null) {
      map['requiresPermission'] = _requiresPermission
          .map((e) => e.name)
          .toList();
    }
    map['type'] = this.type;
    final _ui = this.ui;
    if (_ui != null) {
      map['ui'] = _ui;
    }
    return map;
  }

  static ZorphyBoundaryResult<LocaleStringCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return LocaleStringCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [LocaleStringCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<LocaleStringCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      lengthPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: lengthPointer,
        get: (root) => root.length,
        set: (root, value) => root.copyWith(length: value as int?),
      ),
      listPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: listPointer,
        get: (root) => root.list,
        set: (root, value) => root.copyWith(list: value as bool),
      ),
      namePointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      patternPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: patternPointer,
        get: (root) => root.pattern,
        set: (root, value) => root.copyWith(pattern: value as String?),
      ),
      readonlyPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      requiresPermissionPointer =>
        ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
          path: requiresPermissionPointer,
          get: (root) => root.requiresPermission,
          set: (root, value) =>
              root.copyWith(requiresPermission: value as List<Permission>?),
        ),
      typePointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value as Map<String, dynamic>?),
      ),
      _ => null,
    };
  }
}

abstract interface class LocaleStringCustomFieldConfigCopyWith {
  LocaleStringCustomFieldConfig call({
    List<LocalizedString>? description,
    bool? internal,
    List<LocalizedString>? label,
    int? length,
    bool? list,
    String? name,
    bool? nullable,
    String? pattern,
    bool? readonly,
    List<Permission>? requiresPermission,
    String? type,
    Map<String, dynamic>? ui,
  });
}

final class _LocaleStringCustomFieldConfigCopyWith
    implements LocaleStringCustomFieldConfigCopyWith {
  const _LocaleStringCustomFieldConfigCopyWith(this._value);

  final LocaleStringCustomFieldConfig _value;

  @override
  LocaleStringCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? length = _sentinel,
    Object? list,
    Object? name,
    Object? nullable = _sentinel,
    Object? pattern = _sentinel,
    Object? readonly = _sentinel,
    Object? requiresPermission = _sentinel,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return LocaleStringCustomFieldConfig.fromTrusted(
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as List<LocalizedString>?,
      internal: _zorphyCopyWithIdentical(internal, _sentinel)
          ? _value.internal
          : internal as bool?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as List<LocalizedString>?,
      length: _zorphyCopyWithIdentical(length, _sentinel)
          ? _value.length
          : length as int?,
      list: list == null ? _value.list : list as bool,
      name: name == null ? _value.name : name as String,
      nullable: _zorphyCopyWithIdentical(nullable, _sentinel)
          ? _value.nullable
          : nullable as bool?,
      pattern: _zorphyCopyWithIdentical(pattern, _sentinel)
          ? _value.pattern
          : pattern as String?,
      readonly: _zorphyCopyWithIdentical(readonly, _sentinel)
          ? _value.readonly
          : readonly as bool?,
      requiresPermission:
          _zorphyCopyWithIdentical(requiresPermission, _sentinel)
          ? _value.requiresPermission
          : requiresPermission as List<Permission>?,
      type: type == null ? _value.type : type as String,
      ui: _zorphyCopyWithIdentical(ui, _sentinel)
          ? _value.ui
          : ui as Map<String, dynamic>?,
    );
  }
}

class LocaleStringCustomFieldConfigMockData {
  LocaleStringCustomFieldConfigMockData._();

  static LocaleStringCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'LocaleStringCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return LocaleStringCustomFieldConfig.fromTrusted(
      description: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      internal: (seed + 701) % 2 == 0,
      label: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      length: seed % 97 + 622,
      list: seed.isEven,
      name: 'name-${seed}',
      nullable: (seed + 817) % 2 == 0,
      pattern: 'pattern-${seed}',
      readonly: seed.isEven,
      requiresPermission: [Permission.values[seed % Permission.values.length]],
      type: 'type-${seed}',
      ui: {},
    );
  }

  static LocaleStringCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<LocaleStringCustomFieldConfig> list({int count = 10}) {
    return List<LocaleStringCustomFieldConfig>.generate(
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

/// Typed lenses over [LocaleStringCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `LocaleStringCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class LocaleStringCustomFieldConfigLenses {
  const LocaleStringCustomFieldConfigLenses();

  ZorphyLens<LocaleStringCustomFieldConfig, List<LocalizedString>?>
  get description =>
      const ZorphyLens<LocaleStringCustomFieldConfig, List<LocalizedString>?>(
        path: LocaleStringCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(
    LocaleStringCustomFieldConfig root,
  ) => root.description;

  static LocaleStringCustomFieldConfig _setDescription(
    LocaleStringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<LocaleStringCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<LocaleStringCustomFieldConfig, bool?>(
        path: LocaleStringCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(LocaleStringCustomFieldConfig root) =>
      root.internal;

  static LocaleStringCustomFieldConfig _setInternal(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<LocaleStringCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<LocaleStringCustomFieldConfig, List<LocalizedString>?>(
        path: LocaleStringCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(LocaleStringCustomFieldConfig root) =>
      root.label;

  static LocaleStringCustomFieldConfig _setLabel(
    LocaleStringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<LocaleStringCustomFieldConfig, int?> get length =>
      const ZorphyLens<LocaleStringCustomFieldConfig, int?>(
        path: LocaleStringCustomFieldConfig.lengthPointer,
        get: _getLength,
        set: _setLength,
      );

  static int? _getLength(LocaleStringCustomFieldConfig root) => root.length;

  static LocaleStringCustomFieldConfig _setLength(
    LocaleStringCustomFieldConfig root,
    int? value,
  ) => root.copyWith(length: value);

  ZorphyLens<LocaleStringCustomFieldConfig, bool> get list =>
      const ZorphyLens<LocaleStringCustomFieldConfig, bool>(
        path: LocaleStringCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static bool _getList(LocaleStringCustomFieldConfig root) => root.list;

  static LocaleStringCustomFieldConfig _setList(
    LocaleStringCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  ZorphyLens<LocaleStringCustomFieldConfig, String> get name =>
      const ZorphyLens<LocaleStringCustomFieldConfig, String>(
        path: LocaleStringCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(LocaleStringCustomFieldConfig root) => root.name;

  static LocaleStringCustomFieldConfig _setName(
    LocaleStringCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<LocaleStringCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<LocaleStringCustomFieldConfig, bool?>(
        path: LocaleStringCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(LocaleStringCustomFieldConfig root) =>
      root.nullable;

  static LocaleStringCustomFieldConfig _setNullable(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<LocaleStringCustomFieldConfig, String?> get pattern =>
      const ZorphyLens<LocaleStringCustomFieldConfig, String?>(
        path: LocaleStringCustomFieldConfig.patternPointer,
        get: _getPattern,
        set: _setPattern,
      );

  static String? _getPattern(LocaleStringCustomFieldConfig root) =>
      root.pattern;

  static LocaleStringCustomFieldConfig _setPattern(
    LocaleStringCustomFieldConfig root,
    String? value,
  ) => root.copyWith(pattern: value);

  ZorphyLens<LocaleStringCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<LocaleStringCustomFieldConfig, bool?>(
        path: LocaleStringCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(LocaleStringCustomFieldConfig root) =>
      root.readonly;

  static LocaleStringCustomFieldConfig _setReadonly(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<LocaleStringCustomFieldConfig, List<Permission>?>
  get requiresPermission =>
      const ZorphyLens<LocaleStringCustomFieldConfig, List<Permission>?>(
        path: LocaleStringCustomFieldConfig.requiresPermissionPointer,
        get: _getRequiresPermission,
        set: _setRequiresPermission,
      );

  static List<Permission>? _getRequiresPermission(
    LocaleStringCustomFieldConfig root,
  ) => root.requiresPermission;

  static LocaleStringCustomFieldConfig _setRequiresPermission(
    LocaleStringCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  ZorphyLens<LocaleStringCustomFieldConfig, String> get type =>
      const ZorphyLens<LocaleStringCustomFieldConfig, String>(
        path: LocaleStringCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(LocaleStringCustomFieldConfig root) => root.type;

  static LocaleStringCustomFieldConfig _setType(
    LocaleStringCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<LocaleStringCustomFieldConfig, Map<String, dynamic>?> get ui =>
      const ZorphyLens<LocaleStringCustomFieldConfig, Map<String, dynamic>?>(
        path: LocaleStringCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Map<String, dynamic>? _getUi(LocaleStringCustomFieldConfig root) =>
      root.ui;

  static LocaleStringCustomFieldConfig _setUi(
    LocaleStringCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [LocaleStringCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `LocaleStringCustomFieldConfigFields.all`.
abstract final class LocaleStringCustomFieldConfigFields {
  static const ZorphyField<
    LocaleStringCustomFieldConfig,
    List<LocalizedString>?
  >
  description =
      ZorphyField<LocaleStringCustomFieldConfig, List<LocalizedString>?>(
        name: 'description',
        jsonKey: 'description',
        pointer: LocaleStringCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, bool?> internal =
      ZorphyField<LocaleStringCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: LocaleStringCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<
    LocaleStringCustomFieldConfig,
    List<LocalizedString>?
  >
  label = ZorphyField<LocaleStringCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: LocaleStringCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<LocaleStringCustomFieldConfig, int?> length =
      ZorphyField<LocaleStringCustomFieldConfig, int?>(
        name: 'length',
        jsonKey: 'length',
        pointer: LocaleStringCustomFieldConfig.lengthPointer,
        get: _getLength,
        set: _setLength,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, bool> list =
      ZorphyField<LocaleStringCustomFieldConfig, bool>(
        name: 'list',
        jsonKey: 'list',
        pointer: LocaleStringCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, String> name =
      ZorphyField<LocaleStringCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: LocaleStringCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, bool?> nullable =
      ZorphyField<LocaleStringCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: LocaleStringCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, String?> pattern =
      ZorphyField<LocaleStringCustomFieldConfig, String?>(
        name: 'pattern',
        jsonKey: 'pattern',
        pointer: LocaleStringCustomFieldConfig.patternPointer,
        get: _getPattern,
        set: _setPattern,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, bool?> readonly =
      ZorphyField<LocaleStringCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: LocaleStringCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, List<Permission>?>
  requiresPermission =
      ZorphyField<LocaleStringCustomFieldConfig, List<Permission>?>(
        name: 'requiresPermission',
        jsonKey: 'requiresPermission',
        pointer: LocaleStringCustomFieldConfig.requiresPermissionPointer,
        get: _getRequiresPermission,
        set: _setRequiresPermission,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, String> type =
      ZorphyField<LocaleStringCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: LocaleStringCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, Map<String, dynamic>?>
  ui = ZorphyField<LocaleStringCustomFieldConfig, Map<String, dynamic>?>(
    name: 'ui',
    jsonKey: 'ui',
    pointer: LocaleStringCustomFieldConfig.uiPointer,
    get: _getUi,
    set: _setUi,
  );

  static final List<ZorphyField<LocaleStringCustomFieldConfig, Object?>> all =
      List.unmodifiable([
        description.asObject,
        internal.asObject,
        label.asObject,
        length.asObject,
        list.asObject,
        name.asObject,
        nullable.asObject,
        pattern.asObject,
        readonly.asObject,
        requiresPermission.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static List<LocalizedString>? _getDescription(
    LocaleStringCustomFieldConfig root,
  ) => root.description;

  static LocaleStringCustomFieldConfig _setDescription(
    LocaleStringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(LocaleStringCustomFieldConfig root) =>
      root.internal;

  static LocaleStringCustomFieldConfig _setInternal(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(LocaleStringCustomFieldConfig root) =>
      root.label;

  static LocaleStringCustomFieldConfig _setLabel(
    LocaleStringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static int? _getLength(LocaleStringCustomFieldConfig root) => root.length;

  static LocaleStringCustomFieldConfig _setLength(
    LocaleStringCustomFieldConfig root,
    int? value,
  ) => root.copyWith(length: value);

  static bool _getList(LocaleStringCustomFieldConfig root) => root.list;

  static LocaleStringCustomFieldConfig _setList(
    LocaleStringCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  static String _getName(LocaleStringCustomFieldConfig root) => root.name;

  static LocaleStringCustomFieldConfig _setName(
    LocaleStringCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(LocaleStringCustomFieldConfig root) =>
      root.nullable;

  static LocaleStringCustomFieldConfig _setNullable(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static String? _getPattern(LocaleStringCustomFieldConfig root) =>
      root.pattern;

  static LocaleStringCustomFieldConfig _setPattern(
    LocaleStringCustomFieldConfig root,
    String? value,
  ) => root.copyWith(pattern: value);

  static bool? _getReadonly(LocaleStringCustomFieldConfig root) =>
      root.readonly;

  static LocaleStringCustomFieldConfig _setReadonly(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static List<Permission>? _getRequiresPermission(
    LocaleStringCustomFieldConfig root,
  ) => root.requiresPermission;

  static LocaleStringCustomFieldConfig _setRequiresPermission(
    LocaleStringCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  static String _getType(LocaleStringCustomFieldConfig root) => root.type;

  static LocaleStringCustomFieldConfig _setType(
    LocaleStringCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Map<String, dynamic>? _getUi(LocaleStringCustomFieldConfig root) =>
      root.ui;

  static LocaleStringCustomFieldConfig _setUi(
    LocaleStringCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}
