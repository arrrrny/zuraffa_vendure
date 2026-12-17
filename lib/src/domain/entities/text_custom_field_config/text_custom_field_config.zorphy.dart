// dart format width=80
part of 'text_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class TextCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  TextCustomFieldConfig.fromTrusted({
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

  static const TextCustomFieldConfigLenses lenses =
      TextCustomFieldConfigLenses();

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

  TextCustomFieldConfigCopyWith get copyWith =>
      _TextCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TextCustomFieldConfig &&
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
      'TextCustomFieldConfig(description: ${description}, internal: ${internal}, label: ${label}, list: ${list}, name: ${name}, nullable: ${nullable}, readonly: ${readonly}, requiresPermission: ${requiresPermission}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<TextCustomFieldConfig> fromWire(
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
      return BoundaryErr<TextCustomFieldConfig>(
        targetType: 'TextCustomFieldConfig',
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
      return BoundaryErr<TextCustomFieldConfig>(
        targetType: 'TextCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<TextCustomFieldConfig>(
      TextCustomFieldConfig.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TextCustomFieldConfig',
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

  static ZorphyBoundaryResult<TextCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return TextCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TextCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TextCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      listPointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: listPointer,
        get: (root) => root.list,
        set: (root, value) => root.copyWith(list: value as bool),
      ),
      namePointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      readonlyPointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      requiresPermissionPointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: requiresPermissionPointer,
        get: (root) => root.requiresPermission,
        set: (root, value) =>
            root.copyWith(requiresPermission: value as List<Permission>?),
      ),
      typePointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<TextCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value as Map<String, dynamic>?),
      ),
      _ => null,
    };
  }
}

abstract interface class TextCustomFieldConfigCopyWith {
  TextCustomFieldConfig call({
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

final class _TextCustomFieldConfigCopyWith
    implements TextCustomFieldConfigCopyWith {
  const _TextCustomFieldConfigCopyWith(this._value);

  final TextCustomFieldConfig _value;

  @override
  TextCustomFieldConfig call({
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
    return TextCustomFieldConfig.fromTrusted(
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

class TextCustomFieldConfigMockData {
  TextCustomFieldConfigMockData._();

  static TextCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'TextCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return TextCustomFieldConfig.fromTrusted(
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

  static TextCustomFieldConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TextCustomFieldConfig> list({int count = 10}) {
    return List<TextCustomFieldConfig>.generate(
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

/// Typed lenses over [TextCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TextCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TextCustomFieldConfigLenses {
  const TextCustomFieldConfigLenses();

  ZorphyLens<TextCustomFieldConfig, List<LocalizedString>?> get description =>
      const ZorphyLens<TextCustomFieldConfig, List<LocalizedString>?>(
        path: TextCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(TextCustomFieldConfig root) =>
      root.description;

  static TextCustomFieldConfig _setDescription(
    TextCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<TextCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<TextCustomFieldConfig, bool?>(
        path: TextCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(TextCustomFieldConfig root) => root.internal;

  static TextCustomFieldConfig _setInternal(
    TextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<TextCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<TextCustomFieldConfig, List<LocalizedString>?>(
        path: TextCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(TextCustomFieldConfig root) =>
      root.label;

  static TextCustomFieldConfig _setLabel(
    TextCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<TextCustomFieldConfig, bool> get list =>
      const ZorphyLens<TextCustomFieldConfig, bool>(
        path: TextCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static bool _getList(TextCustomFieldConfig root) => root.list;

  static TextCustomFieldConfig _setList(
    TextCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  ZorphyLens<TextCustomFieldConfig, String> get name =>
      const ZorphyLens<TextCustomFieldConfig, String>(
        path: TextCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(TextCustomFieldConfig root) => root.name;

  static TextCustomFieldConfig _setName(
    TextCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<TextCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<TextCustomFieldConfig, bool?>(
        path: TextCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(TextCustomFieldConfig root) => root.nullable;

  static TextCustomFieldConfig _setNullable(
    TextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<TextCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<TextCustomFieldConfig, bool?>(
        path: TextCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(TextCustomFieldConfig root) => root.readonly;

  static TextCustomFieldConfig _setReadonly(
    TextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<TextCustomFieldConfig, List<Permission>?> get requiresPermission =>
      const ZorphyLens<TextCustomFieldConfig, List<Permission>?>(
        path: TextCustomFieldConfig.requiresPermissionPointer,
        get: _getRequiresPermission,
        set: _setRequiresPermission,
      );

  static List<Permission>? _getRequiresPermission(TextCustomFieldConfig root) =>
      root.requiresPermission;

  static TextCustomFieldConfig _setRequiresPermission(
    TextCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  ZorphyLens<TextCustomFieldConfig, String> get type =>
      const ZorphyLens<TextCustomFieldConfig, String>(
        path: TextCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(TextCustomFieldConfig root) => root.type;

  static TextCustomFieldConfig _setType(
    TextCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<TextCustomFieldConfig, Map<String, dynamic>?> get ui =>
      const ZorphyLens<TextCustomFieldConfig, Map<String, dynamic>?>(
        path: TextCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Map<String, dynamic>? _getUi(TextCustomFieldConfig root) => root.ui;

  static TextCustomFieldConfig _setUi(
    TextCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [TextCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TextCustomFieldConfigFields.all`.
abstract final class TextCustomFieldConfigFields {
  static const ZorphyField<TextCustomFieldConfig, List<LocalizedString>?>
  description = ZorphyField<TextCustomFieldConfig, List<LocalizedString>?>(
    name: 'description',
    jsonKey: 'description',
    pointer: TextCustomFieldConfig.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<TextCustomFieldConfig, bool?> internal =
      ZorphyField<TextCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: TextCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<TextCustomFieldConfig, List<LocalizedString>?>
  label = ZorphyField<TextCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: TextCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<TextCustomFieldConfig, bool> list =
      ZorphyField<TextCustomFieldConfig, bool>(
        name: 'list',
        jsonKey: 'list',
        pointer: TextCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static const ZorphyField<TextCustomFieldConfig, String> name =
      ZorphyField<TextCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: TextCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<TextCustomFieldConfig, bool?> nullable =
      ZorphyField<TextCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: TextCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<TextCustomFieldConfig, bool?> readonly =
      ZorphyField<TextCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: TextCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<TextCustomFieldConfig, List<Permission>?>
  requiresPermission = ZorphyField<TextCustomFieldConfig, List<Permission>?>(
    name: 'requiresPermission',
    jsonKey: 'requiresPermission',
    pointer: TextCustomFieldConfig.requiresPermissionPointer,
    get: _getRequiresPermission,
    set: _setRequiresPermission,
  );

  static const ZorphyField<TextCustomFieldConfig, String> type =
      ZorphyField<TextCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: TextCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<TextCustomFieldConfig, Map<String, dynamic>?> ui =
      ZorphyField<TextCustomFieldConfig, Map<String, dynamic>?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: TextCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<TextCustomFieldConfig, Object?>> all =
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

  static List<LocalizedString>? _getDescription(TextCustomFieldConfig root) =>
      root.description;

  static TextCustomFieldConfig _setDescription(
    TextCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(TextCustomFieldConfig root) => root.internal;

  static TextCustomFieldConfig _setInternal(
    TextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(TextCustomFieldConfig root) =>
      root.label;

  static TextCustomFieldConfig _setLabel(
    TextCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static bool _getList(TextCustomFieldConfig root) => root.list;

  static TextCustomFieldConfig _setList(
    TextCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  static String _getName(TextCustomFieldConfig root) => root.name;

  static TextCustomFieldConfig _setName(
    TextCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(TextCustomFieldConfig root) => root.nullable;

  static TextCustomFieldConfig _setNullable(
    TextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static bool? _getReadonly(TextCustomFieldConfig root) => root.readonly;

  static TextCustomFieldConfig _setReadonly(
    TextCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static List<Permission>? _getRequiresPermission(TextCustomFieldConfig root) =>
      root.requiresPermission;

  static TextCustomFieldConfig _setRequiresPermission(
    TextCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  static String _getType(TextCustomFieldConfig root) => root.type;

  static TextCustomFieldConfig _setType(
    TextCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Map<String, dynamic>? _getUi(TextCustomFieldConfig root) => root.ui;

  static TextCustomFieldConfig _setUi(
    TextCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}
