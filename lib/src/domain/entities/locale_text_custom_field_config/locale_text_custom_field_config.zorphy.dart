// dart format width=80
part of 'locale_text_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class LocaleTextCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  LocaleTextCustomFieldConfig.fromTrusted({
    List<LocalizedString>? description,
    this.internal,
    List<LocalizedString>? label,
    required this.list,
    required this.name,
    this.nullable,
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

  final bool list;

  final String name;

  final bool? nullable;

  final bool? readonly;

  final List<Permission>? requiresPermission;

  final String type;

  final Map<String, dynamic>? ui;

  static const LocaleTextCustomFieldConfigLenses lenses =
      LocaleTextCustomFieldConfigLenses();

  static const String descriptionPointer = '/description';

  static const String internalPointer = '/internal';

  static const String labelPointer = '/label';

  static const String listPointer = '/list';

  static const String namePointer = '/name';

  static const String nullablePointer = '/nullable';

  static const String readonlyPointer = '/readonly';

  static const String requiresPermissionPointer = '/requiresPermission';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  LocaleTextCustomFieldConfigCopyWith get copyWith =>
      _LocaleTextCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocaleTextCustomFieldConfig &&
        ZorphyCollections.equals(this.description, other.description) &&
        this.internal == other.internal &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.list == other.list &&
        this.name == other.name &&
        this.nullable == other.nullable &&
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
    list,
    name,
    nullable,
    readonly,
    ZorphyCollections.hash(requiresPermission),
    type,
    ZorphyCollections.hash(ui),
  ]);

  @override
  String toString() =>
      'LocaleTextCustomFieldConfig(description: ${description}, internal: ${internal}, label: ${label}, list: ${list}, name: ${name}, nullable: ${nullable}, readonly: ${readonly}, requiresPermission: ${requiresPermission}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<LocaleTextCustomFieldConfig> fromWire(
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
      return BoundaryErr<LocaleTextCustomFieldConfig>(
        targetType: 'LocaleTextCustomFieldConfig',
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
          'list',
          'name',
          'nullable',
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
      return BoundaryErr<LocaleTextCustomFieldConfig>(
        targetType: 'LocaleTextCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<LocaleTextCustomFieldConfig>(
      LocaleTextCustomFieldConfig.fromTrusted(
        description: _description,
        internal: _internal,
        label: _label,
        list: _list!,
        name: _name!,
        nullable: _nullable,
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding LocaleTextCustomFieldConfig',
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
    map['list'] = this.list;
    map['name'] = this.name;
    final _nullable = this.nullable;
    if (_nullable != null) {
      map['nullable'] = _nullable;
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

  static ZorphyBoundaryResult<LocaleTextCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return LocaleTextCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [LocaleTextCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<LocaleTextCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      listPointer => ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
        path: listPointer,
        get: (root) => root.list,
        set: (root, value) => root.copyWith(list: value as bool),
      ),
      namePointer => ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      readonlyPointer => ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      requiresPermissionPointer =>
        ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
          path: requiresPermissionPointer,
          get: (root) => root.requiresPermission,
          set: (root, value) =>
              root.copyWith(requiresPermission: value as List<Permission>?),
        ),
      typePointer => ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<LocaleTextCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value as Map<String, dynamic>?),
      ),
      _ => null,
    };
  }
}

abstract interface class LocaleTextCustomFieldConfigCopyWith {
  LocaleTextCustomFieldConfig call({
    List<LocalizedString>? description,
    bool? internal,
    List<LocalizedString>? label,
    bool? list,
    String? name,
    bool? nullable,
    bool? readonly,
    List<Permission>? requiresPermission,
    String? type,
    Map<String, dynamic>? ui,
  });
}

final class _LocaleTextCustomFieldConfigCopyWith
    implements LocaleTextCustomFieldConfigCopyWith {
  const _LocaleTextCustomFieldConfigCopyWith(this._value);

  final LocaleTextCustomFieldConfig _value;

  @override
  LocaleTextCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? list,
    Object? name,
    Object? nullable = _sentinel,
    Object? readonly = _sentinel,
    Object? requiresPermission = _sentinel,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return LocaleTextCustomFieldConfig.fromTrusted(
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as List<LocalizedString>?,
      internal: _zorphyCopyWithIdentical(internal, _sentinel)
          ? _value.internal
          : internal as bool?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as List<LocalizedString>?,
      list: list == null ? _value.list : list as bool,
      name: name == null ? _value.name : name as String,
      nullable: _zorphyCopyWithIdentical(nullable, _sentinel)
          ? _value.nullable
          : nullable as bool?,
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

class LocaleTextCustomFieldConfigMockData {
  LocaleTextCustomFieldConfigMockData._();

  static LocaleTextCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'LocaleTextCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return LocaleTextCustomFieldConfig.fromTrusted(
      description: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      internal: (seed + 701) % 2 == 0,
      label: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      list: seed.isEven,
      name: 'name-${seed}',
      nullable: (seed + 817) % 2 == 0,
      readonly: seed.isEven,
      requiresPermission: [Permission.values[seed % Permission.values.length]],
      type: 'type-${seed}',
      ui: {},
    );
  }

  static LocaleTextCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<LocaleTextCustomFieldConfig> list({int count = 10}) {
    return List<LocaleTextCustomFieldConfig>.generate(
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

/// Typed lenses over [LocaleTextCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `LocaleTextCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class LocaleTextCustomFieldConfigLenses {
  const LocaleTextCustomFieldConfigLenses();

  ZorphyLens<LocaleTextCustomFieldConfig, List<LocalizedString>?>
  get description =>
      const ZorphyLens<LocaleTextCustomFieldConfig, List<LocalizedString>?>(
        path: LocaleTextCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(
    LocaleTextCustomFieldConfig root,
  ) => root.description;

  static LocaleTextCustomFieldConfig _setDescription(
    LocaleTextCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<LocaleTextCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<LocaleTextCustomFieldConfig, bool?>(
        path: LocaleTextCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(LocaleTextCustomFieldConfig root) => root.internal;

  static LocaleTextCustomFieldConfig _setInternal(
    LocaleTextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<LocaleTextCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<LocaleTextCustomFieldConfig, List<LocalizedString>?>(
        path: LocaleTextCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(LocaleTextCustomFieldConfig root) =>
      root.label;

  static LocaleTextCustomFieldConfig _setLabel(
    LocaleTextCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<LocaleTextCustomFieldConfig, bool> get list =>
      const ZorphyLens<LocaleTextCustomFieldConfig, bool>(
        path: LocaleTextCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static bool _getList(LocaleTextCustomFieldConfig root) => root.list;

  static LocaleTextCustomFieldConfig _setList(
    LocaleTextCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  ZorphyLens<LocaleTextCustomFieldConfig, String> get name =>
      const ZorphyLens<LocaleTextCustomFieldConfig, String>(
        path: LocaleTextCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(LocaleTextCustomFieldConfig root) => root.name;

  static LocaleTextCustomFieldConfig _setName(
    LocaleTextCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<LocaleTextCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<LocaleTextCustomFieldConfig, bool?>(
        path: LocaleTextCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(LocaleTextCustomFieldConfig root) => root.nullable;

  static LocaleTextCustomFieldConfig _setNullable(
    LocaleTextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<LocaleTextCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<LocaleTextCustomFieldConfig, bool?>(
        path: LocaleTextCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(LocaleTextCustomFieldConfig root) => root.readonly;

  static LocaleTextCustomFieldConfig _setReadonly(
    LocaleTextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<LocaleTextCustomFieldConfig, List<Permission>?>
  get requiresPermission =>
      const ZorphyLens<LocaleTextCustomFieldConfig, List<Permission>?>(
        path: LocaleTextCustomFieldConfig.requiresPermissionPointer,
        get: _getRequiresPermission,
        set: _setRequiresPermission,
      );

  static List<Permission>? _getRequiresPermission(
    LocaleTextCustomFieldConfig root,
  ) => root.requiresPermission;

  static LocaleTextCustomFieldConfig _setRequiresPermission(
    LocaleTextCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  ZorphyLens<LocaleTextCustomFieldConfig, String> get type =>
      const ZorphyLens<LocaleTextCustomFieldConfig, String>(
        path: LocaleTextCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(LocaleTextCustomFieldConfig root) => root.type;

  static LocaleTextCustomFieldConfig _setType(
    LocaleTextCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<LocaleTextCustomFieldConfig, Map<String, dynamic>?> get ui =>
      const ZorphyLens<LocaleTextCustomFieldConfig, Map<String, dynamic>?>(
        path: LocaleTextCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Map<String, dynamic>? _getUi(LocaleTextCustomFieldConfig root) =>
      root.ui;

  static LocaleTextCustomFieldConfig _setUi(
    LocaleTextCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [LocaleTextCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `LocaleTextCustomFieldConfigFields.all`.
abstract final class LocaleTextCustomFieldConfigFields {
  static const ZorphyField<LocaleTextCustomFieldConfig, List<LocalizedString>?>
  description =
      ZorphyField<LocaleTextCustomFieldConfig, List<LocalizedString>?>(
        name: 'description',
        jsonKey: 'description',
        pointer: LocaleTextCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<LocaleTextCustomFieldConfig, bool?> internal =
      ZorphyField<LocaleTextCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: LocaleTextCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<LocaleTextCustomFieldConfig, List<LocalizedString>?>
  label = ZorphyField<LocaleTextCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: LocaleTextCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<LocaleTextCustomFieldConfig, bool> list =
      ZorphyField<LocaleTextCustomFieldConfig, bool>(
        name: 'list',
        jsonKey: 'list',
        pointer: LocaleTextCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static const ZorphyField<LocaleTextCustomFieldConfig, String> name =
      ZorphyField<LocaleTextCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: LocaleTextCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<LocaleTextCustomFieldConfig, bool?> nullable =
      ZorphyField<LocaleTextCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: LocaleTextCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<LocaleTextCustomFieldConfig, bool?> readonly =
      ZorphyField<LocaleTextCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: LocaleTextCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<LocaleTextCustomFieldConfig, List<Permission>?>
  requiresPermission =
      ZorphyField<LocaleTextCustomFieldConfig, List<Permission>?>(
        name: 'requiresPermission',
        jsonKey: 'requiresPermission',
        pointer: LocaleTextCustomFieldConfig.requiresPermissionPointer,
        get: _getRequiresPermission,
        set: _setRequiresPermission,
      );

  static const ZorphyField<LocaleTextCustomFieldConfig, String> type =
      ZorphyField<LocaleTextCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: LocaleTextCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<LocaleTextCustomFieldConfig, Map<String, dynamic>?>
  ui = ZorphyField<LocaleTextCustomFieldConfig, Map<String, dynamic>?>(
    name: 'ui',
    jsonKey: 'ui',
    pointer: LocaleTextCustomFieldConfig.uiPointer,
    get: _getUi,
    set: _setUi,
  );

  static final List<ZorphyField<LocaleTextCustomFieldConfig, Object?>> all =
      List.unmodifiable([
        description.asObject,
        internal.asObject,
        label.asObject,
        list.asObject,
        name.asObject,
        nullable.asObject,
        readonly.asObject,
        requiresPermission.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static List<LocalizedString>? _getDescription(
    LocaleTextCustomFieldConfig root,
  ) => root.description;

  static LocaleTextCustomFieldConfig _setDescription(
    LocaleTextCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(LocaleTextCustomFieldConfig root) => root.internal;

  static LocaleTextCustomFieldConfig _setInternal(
    LocaleTextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(LocaleTextCustomFieldConfig root) =>
      root.label;

  static LocaleTextCustomFieldConfig _setLabel(
    LocaleTextCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static bool _getList(LocaleTextCustomFieldConfig root) => root.list;

  static LocaleTextCustomFieldConfig _setList(
    LocaleTextCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  static String _getName(LocaleTextCustomFieldConfig root) => root.name;

  static LocaleTextCustomFieldConfig _setName(
    LocaleTextCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(LocaleTextCustomFieldConfig root) => root.nullable;

  static LocaleTextCustomFieldConfig _setNullable(
    LocaleTextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static bool? _getReadonly(LocaleTextCustomFieldConfig root) => root.readonly;

  static LocaleTextCustomFieldConfig _setReadonly(
    LocaleTextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static List<Permission>? _getRequiresPermission(
    LocaleTextCustomFieldConfig root,
  ) => root.requiresPermission;

  static LocaleTextCustomFieldConfig _setRequiresPermission(
    LocaleTextCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  static String _getType(LocaleTextCustomFieldConfig root) => root.type;

  static LocaleTextCustomFieldConfig _setType(
    LocaleTextCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Map<String, dynamic>? _getUi(LocaleTextCustomFieldConfig root) =>
      root.ui;

  static LocaleTextCustomFieldConfig _setUi(
    LocaleTextCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}
