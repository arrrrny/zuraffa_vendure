// dart format width=80
part of 'string_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class StringCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  StringCustomFieldConfig.fromTrusted({
    List<LocalizedString>? description,
    this.internal,
    List<LocalizedString>? label,
    this.length,
    required this.list,
    required this.name,
    this.nullable,
    List<StringFieldOption>? options,
    this.pattern,
    this.readonly,
    List<Permission>? requiresPermission,
    required this.type,
    Map<String, dynamic>? ui,
  }) : description = description == null
           ? null
           : List<LocalizedString>.unmodifiable(description),
       label = label == null ? null : List<LocalizedString>.unmodifiable(label),
       options = options == null
           ? null
           : List<StringFieldOption>.unmodifiable(options),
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

  final List<StringFieldOption>? options;

  final String? pattern;

  final bool? readonly;

  final List<Permission>? requiresPermission;

  final String type;

  final Map<String, dynamic>? ui;

  static const StringCustomFieldConfigLenses lenses =
      StringCustomFieldConfigLenses();

  static const String descriptionPointer = '/description';

  static const String internalPointer = '/internal';

  static const String labelPointer = '/label';

  static const String lengthPointer = '/length';

  static const String listPointer = '/list';

  static const String namePointer = '/name';

  static const String nullablePointer = '/nullable';

  static const String optionsPointer = '/options';

  static const String patternPointer = '/pattern';

  static const String readonlyPointer = '/readonly';

  static const String requiresPermissionPointer = '/requiresPermission';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  StringCustomFieldConfigCopyWith get copyWith =>
      _StringCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StringCustomFieldConfig &&
        ZorphyCollections.equals(this.description, other.description) &&
        this.internal == other.internal &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.length == other.length &&
        this.list == other.list &&
        this.name == other.name &&
        this.nullable == other.nullable &&
        ZorphyCollections.equals(this.options, other.options) &&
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
    ZorphyCollections.hash(options),
    pattern,
    readonly,
    ZorphyCollections.hash(requiresPermission),
    type,
    ZorphyCollections.hash(ui),
  ]);

  @override
  String toString() =>
      'StringCustomFieldConfig(description: ${description}, internal: ${internal}, label: ${label}, length: ${length}, list: ${list}, name: ${name}, nullable: ${nullable}, options: ${options}, pattern: ${pattern}, readonly: ${readonly}, requiresPermission: ${requiresPermission}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<StringCustomFieldConfig> fromWire(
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
      return BoundaryErr<StringCustomFieldConfig>(
        targetType: 'StringCustomFieldConfig',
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
          'options',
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
    final Object? raw_options = rawMap['options'];
    List<StringFieldOption>? _options;
    if (raw_options != null) {
      final list_options = _boundaryList(
        raw_options,
        optionsPointer,
        violations,
      );
      if (list_options != null) {
        final decoded_options = <StringFieldOption>[];
        for (var i = 0; i < list_options.length; i++) {
          final path_options = optionsPointer + '[$i]';
          final element_options = _boundaryObject(
            list_options[i],
            path_options,
            violations,
          );
          if (element_options != null) {
            StringFieldOption.fromWire(
              element_options,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_options.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_options),
              ),
            );
          }
        }
        _options = decoded_options;
      }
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
      return BoundaryErr<StringCustomFieldConfig>(
        targetType: 'StringCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<StringCustomFieldConfig>(
      StringCustomFieldConfig.fromTrusted(
        description: _description,
        internal: _internal,
        label: _label,
        length: _length,
        list: _list!,
        name: _name!,
        nullable: _nullable,
        options: _options,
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StringCustomFieldConfig',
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
    final _options = this.options;
    if (_options != null) {
      map['options'] = _options
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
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

  static ZorphyBoundaryResult<StringCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return StringCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StringCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StringCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      lengthPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: lengthPointer,
        get: (root) => root.length,
        set: (root, value) => root.copyWith(length: value as int?),
      ),
      listPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: listPointer,
        get: (root) => root.list,
        set: (root, value) => root.copyWith(list: value as bool),
      ),
      namePointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      optionsPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) =>
            root.copyWith(options: value as List<StringFieldOption>?),
      ),
      patternPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: patternPointer,
        get: (root) => root.pattern,
        set: (root, value) => root.copyWith(pattern: value as String?),
      ),
      readonlyPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      requiresPermissionPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: requiresPermissionPointer,
        get: (root) => root.requiresPermission,
        set: (root, value) =>
            root.copyWith(requiresPermission: value as List<Permission>?),
      ),
      typePointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value as Map<String, dynamic>?),
      ),
      _ => null,
    };
  }
}

abstract interface class StringCustomFieldConfigCopyWith {
  StringCustomFieldConfig call({
    List<LocalizedString>? description,
    bool? internal,
    List<LocalizedString>? label,
    int? length,
    bool? list,
    String? name,
    bool? nullable,
    List<StringFieldOption>? options,
    String? pattern,
    bool? readonly,
    List<Permission>? requiresPermission,
    String? type,
    Map<String, dynamic>? ui,
  });
}

final class _StringCustomFieldConfigCopyWith
    implements StringCustomFieldConfigCopyWith {
  const _StringCustomFieldConfigCopyWith(this._value);

  final StringCustomFieldConfig _value;

  @override
  StringCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? length = _sentinel,
    Object? list,
    Object? name,
    Object? nullable = _sentinel,
    Object? options = _sentinel,
    Object? pattern = _sentinel,
    Object? readonly = _sentinel,
    Object? requiresPermission = _sentinel,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return StringCustomFieldConfig.fromTrusted(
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
      options: _zorphyCopyWithIdentical(options, _sentinel)
          ? _value.options
          : options as List<StringFieldOption>?,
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

class StringCustomFieldConfigMockData {
  StringCustomFieldConfigMockData._();

  static StringCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'StringCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return StringCustomFieldConfig.fromTrusted(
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
      options: [
        ?StringFieldOptionMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      pattern: 'pattern-${seed}',
      readonly: seed.isEven,
      requiresPermission: [Permission.values[seed % Permission.values.length]],
      type: 'type-${seed}',
      ui: {},
    );
  }

  static StringCustomFieldConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StringCustomFieldConfig> list({int count = 10}) {
    return List<StringCustomFieldConfig>.generate(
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

/// Typed lenses over [StringCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StringCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StringCustomFieldConfigLenses {
  const StringCustomFieldConfigLenses();

  ZorphyLens<StringCustomFieldConfig, List<LocalizedString>?> get description =>
      const ZorphyLens<StringCustomFieldConfig, List<LocalizedString>?>(
        path: StringCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(StringCustomFieldConfig root) =>
      root.description;

  static StringCustomFieldConfig _setDescription(
    StringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<StringCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<StringCustomFieldConfig, bool?>(
        path: StringCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(StringCustomFieldConfig root) => root.internal;

  static StringCustomFieldConfig _setInternal(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<StringCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<StringCustomFieldConfig, List<LocalizedString>?>(
        path: StringCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(StringCustomFieldConfig root) =>
      root.label;

  static StringCustomFieldConfig _setLabel(
    StringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<StringCustomFieldConfig, int?> get length =>
      const ZorphyLens<StringCustomFieldConfig, int?>(
        path: StringCustomFieldConfig.lengthPointer,
        get: _getLength,
        set: _setLength,
      );

  static int? _getLength(StringCustomFieldConfig root) => root.length;

  static StringCustomFieldConfig _setLength(
    StringCustomFieldConfig root,
    int? value,
  ) => root.copyWith(length: value);

  ZorphyLens<StringCustomFieldConfig, bool> get list =>
      const ZorphyLens<StringCustomFieldConfig, bool>(
        path: StringCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static bool _getList(StringCustomFieldConfig root) => root.list;

  static StringCustomFieldConfig _setList(
    StringCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  ZorphyLens<StringCustomFieldConfig, String> get name =>
      const ZorphyLens<StringCustomFieldConfig, String>(
        path: StringCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(StringCustomFieldConfig root) => root.name;

  static StringCustomFieldConfig _setName(
    StringCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<StringCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<StringCustomFieldConfig, bool?>(
        path: StringCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(StringCustomFieldConfig root) => root.nullable;

  static StringCustomFieldConfig _setNullable(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<StringCustomFieldConfig, List<StringFieldOption>?> get options =>
      const ZorphyLens<StringCustomFieldConfig, List<StringFieldOption>?>(
        path: StringCustomFieldConfig.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static List<StringFieldOption>? _getOptions(StringCustomFieldConfig root) =>
      root.options;

  static StringCustomFieldConfig _setOptions(
    StringCustomFieldConfig root,
    List<StringFieldOption>? value,
  ) => root.copyWith(options: value);

  ZorphyLens<StringCustomFieldConfig, String?> get pattern =>
      const ZorphyLens<StringCustomFieldConfig, String?>(
        path: StringCustomFieldConfig.patternPointer,
        get: _getPattern,
        set: _setPattern,
      );

  static String? _getPattern(StringCustomFieldConfig root) => root.pattern;

  static StringCustomFieldConfig _setPattern(
    StringCustomFieldConfig root,
    String? value,
  ) => root.copyWith(pattern: value);

  ZorphyLens<StringCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<StringCustomFieldConfig, bool?>(
        path: StringCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(StringCustomFieldConfig root) => root.readonly;

  static StringCustomFieldConfig _setReadonly(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<StringCustomFieldConfig, List<Permission>?>
  get requiresPermission =>
      const ZorphyLens<StringCustomFieldConfig, List<Permission>?>(
        path: StringCustomFieldConfig.requiresPermissionPointer,
        get: _getRequiresPermission,
        set: _setRequiresPermission,
      );

  static List<Permission>? _getRequiresPermission(
    StringCustomFieldConfig root,
  ) => root.requiresPermission;

  static StringCustomFieldConfig _setRequiresPermission(
    StringCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  ZorphyLens<StringCustomFieldConfig, String> get type =>
      const ZorphyLens<StringCustomFieldConfig, String>(
        path: StringCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(StringCustomFieldConfig root) => root.type;

  static StringCustomFieldConfig _setType(
    StringCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<StringCustomFieldConfig, Map<String, dynamic>?> get ui =>
      const ZorphyLens<StringCustomFieldConfig, Map<String, dynamic>?>(
        path: StringCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Map<String, dynamic>? _getUi(StringCustomFieldConfig root) => root.ui;

  static StringCustomFieldConfig _setUi(
    StringCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [StringCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StringCustomFieldConfigFields.all`.
abstract final class StringCustomFieldConfigFields {
  static const ZorphyField<StringCustomFieldConfig, List<LocalizedString>?>
  description = ZorphyField<StringCustomFieldConfig, List<LocalizedString>?>(
    name: 'description',
    jsonKey: 'description',
    pointer: StringCustomFieldConfig.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<StringCustomFieldConfig, bool?> internal =
      ZorphyField<StringCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: StringCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<StringCustomFieldConfig, List<LocalizedString>?>
  label = ZorphyField<StringCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: StringCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<StringCustomFieldConfig, int?> length =
      ZorphyField<StringCustomFieldConfig, int?>(
        name: 'length',
        jsonKey: 'length',
        pointer: StringCustomFieldConfig.lengthPointer,
        get: _getLength,
        set: _setLength,
      );

  static const ZorphyField<StringCustomFieldConfig, bool> list =
      ZorphyField<StringCustomFieldConfig, bool>(
        name: 'list',
        jsonKey: 'list',
        pointer: StringCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static const ZorphyField<StringCustomFieldConfig, String> name =
      ZorphyField<StringCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: StringCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<StringCustomFieldConfig, bool?> nullable =
      ZorphyField<StringCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: StringCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<StringCustomFieldConfig, List<StringFieldOption>?>
  options = ZorphyField<StringCustomFieldConfig, List<StringFieldOption>?>(
    name: 'options',
    jsonKey: 'options',
    pointer: StringCustomFieldConfig.optionsPointer,
    get: _getOptions,
    set: _setOptions,
  );

  static const ZorphyField<StringCustomFieldConfig, String?> pattern =
      ZorphyField<StringCustomFieldConfig, String?>(
        name: 'pattern',
        jsonKey: 'pattern',
        pointer: StringCustomFieldConfig.patternPointer,
        get: _getPattern,
        set: _setPattern,
      );

  static const ZorphyField<StringCustomFieldConfig, bool?> readonly =
      ZorphyField<StringCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: StringCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<StringCustomFieldConfig, List<Permission>?>
  requiresPermission = ZorphyField<StringCustomFieldConfig, List<Permission>?>(
    name: 'requiresPermission',
    jsonKey: 'requiresPermission',
    pointer: StringCustomFieldConfig.requiresPermissionPointer,
    get: _getRequiresPermission,
    set: _setRequiresPermission,
  );

  static const ZorphyField<StringCustomFieldConfig, String> type =
      ZorphyField<StringCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: StringCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<StringCustomFieldConfig, Map<String, dynamic>?> ui =
      ZorphyField<StringCustomFieldConfig, Map<String, dynamic>?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: StringCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<StringCustomFieldConfig, Object?>> all =
      List.unmodifiable([
        description.asObject,
        internal.asObject,
        label.asObject,
        length.asObject,
        list.asObject,
        name.asObject,
        nullable.asObject,
        options.asObject,
        pattern.asObject,
        readonly.asObject,
        requiresPermission.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static List<LocalizedString>? _getDescription(StringCustomFieldConfig root) =>
      root.description;

  static StringCustomFieldConfig _setDescription(
    StringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(StringCustomFieldConfig root) => root.internal;

  static StringCustomFieldConfig _setInternal(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(StringCustomFieldConfig root) =>
      root.label;

  static StringCustomFieldConfig _setLabel(
    StringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static int? _getLength(StringCustomFieldConfig root) => root.length;

  static StringCustomFieldConfig _setLength(
    StringCustomFieldConfig root,
    int? value,
  ) => root.copyWith(length: value);

  static bool _getList(StringCustomFieldConfig root) => root.list;

  static StringCustomFieldConfig _setList(
    StringCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  static String _getName(StringCustomFieldConfig root) => root.name;

  static StringCustomFieldConfig _setName(
    StringCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(StringCustomFieldConfig root) => root.nullable;

  static StringCustomFieldConfig _setNullable(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static List<StringFieldOption>? _getOptions(StringCustomFieldConfig root) =>
      root.options;

  static StringCustomFieldConfig _setOptions(
    StringCustomFieldConfig root,
    List<StringFieldOption>? value,
  ) => root.copyWith(options: value);

  static String? _getPattern(StringCustomFieldConfig root) => root.pattern;

  static StringCustomFieldConfig _setPattern(
    StringCustomFieldConfig root,
    String? value,
  ) => root.copyWith(pattern: value);

  static bool? _getReadonly(StringCustomFieldConfig root) => root.readonly;

  static StringCustomFieldConfig _setReadonly(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static List<Permission>? _getRequiresPermission(
    StringCustomFieldConfig root,
  ) => root.requiresPermission;

  static StringCustomFieldConfig _setRequiresPermission(
    StringCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  static String _getType(StringCustomFieldConfig root) => root.type;

  static StringCustomFieldConfig _setType(
    StringCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Map<String, dynamic>? _getUi(StringCustomFieldConfig root) => root.ui;

  static StringCustomFieldConfig _setUi(
    StringCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}
