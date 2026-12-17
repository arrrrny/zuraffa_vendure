// dart format width=80
part of 'boolean_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class BooleanCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  BooleanCustomFieldConfig.fromTrusted({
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

  static const BooleanCustomFieldConfigLenses lenses =
      BooleanCustomFieldConfigLenses();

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

  BooleanCustomFieldConfigCopyWith get copyWith =>
      _BooleanCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BooleanCustomFieldConfig &&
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
      'BooleanCustomFieldConfig(description: ${description}, internal: ${internal}, label: ${label}, list: ${list}, name: ${name}, nullable: ${nullable}, readonly: ${readonly}, requiresPermission: ${requiresPermission}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<BooleanCustomFieldConfig> fromWire(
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
      return BoundaryErr<BooleanCustomFieldConfig>(
        targetType: 'BooleanCustomFieldConfig',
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
      return BoundaryErr<BooleanCustomFieldConfig>(
        targetType: 'BooleanCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<BooleanCustomFieldConfig>(
      BooleanCustomFieldConfig.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding BooleanCustomFieldConfig',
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

  static ZorphyBoundaryResult<BooleanCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return BooleanCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [BooleanCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<BooleanCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<BooleanCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<BooleanCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<BooleanCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      listPointer => ZorphyLens<BooleanCustomFieldConfig, Object?>(
        path: listPointer,
        get: (root) => root.list,
        set: (root, value) => root.copyWith(list: value as bool),
      ),
      namePointer => ZorphyLens<BooleanCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<BooleanCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      readonlyPointer => ZorphyLens<BooleanCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      requiresPermissionPointer =>
        ZorphyLens<BooleanCustomFieldConfig, Object?>(
          path: requiresPermissionPointer,
          get: (root) => root.requiresPermission,
          set: (root, value) =>
              root.copyWith(requiresPermission: value as List<Permission>?),
        ),
      typePointer => ZorphyLens<BooleanCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<BooleanCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value as Map<String, dynamic>?),
      ),
      _ => null,
    };
  }
}

abstract interface class BooleanCustomFieldConfigCopyWith {
  BooleanCustomFieldConfig call({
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

final class _BooleanCustomFieldConfigCopyWith
    implements BooleanCustomFieldConfigCopyWith {
  const _BooleanCustomFieldConfigCopyWith(this._value);

  final BooleanCustomFieldConfig _value;

  @override
  BooleanCustomFieldConfig call({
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
    return BooleanCustomFieldConfig.fromTrusted(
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

class BooleanCustomFieldConfigMockData {
  BooleanCustomFieldConfigMockData._();

  static BooleanCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'BooleanCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return BooleanCustomFieldConfig.fromTrusted(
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

  static BooleanCustomFieldConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<BooleanCustomFieldConfig> list({int count = 10}) {
    return List<BooleanCustomFieldConfig>.generate(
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

/// Typed lenses over [BooleanCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `BooleanCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class BooleanCustomFieldConfigLenses {
  const BooleanCustomFieldConfigLenses();

  ZorphyLens<BooleanCustomFieldConfig, List<LocalizedString>?>
  get description =>
      const ZorphyLens<BooleanCustomFieldConfig, List<LocalizedString>?>(
        path: BooleanCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(
    BooleanCustomFieldConfig root,
  ) => root.description;

  static BooleanCustomFieldConfig _setDescription(
    BooleanCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<BooleanCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<BooleanCustomFieldConfig, bool?>(
        path: BooleanCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(BooleanCustomFieldConfig root) => root.internal;

  static BooleanCustomFieldConfig _setInternal(
    BooleanCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<BooleanCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<BooleanCustomFieldConfig, List<LocalizedString>?>(
        path: BooleanCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(BooleanCustomFieldConfig root) =>
      root.label;

  static BooleanCustomFieldConfig _setLabel(
    BooleanCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<BooleanCustomFieldConfig, bool> get list =>
      const ZorphyLens<BooleanCustomFieldConfig, bool>(
        path: BooleanCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static bool _getList(BooleanCustomFieldConfig root) => root.list;

  static BooleanCustomFieldConfig _setList(
    BooleanCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  ZorphyLens<BooleanCustomFieldConfig, String> get name =>
      const ZorphyLens<BooleanCustomFieldConfig, String>(
        path: BooleanCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(BooleanCustomFieldConfig root) => root.name;

  static BooleanCustomFieldConfig _setName(
    BooleanCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<BooleanCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<BooleanCustomFieldConfig, bool?>(
        path: BooleanCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(BooleanCustomFieldConfig root) => root.nullable;

  static BooleanCustomFieldConfig _setNullable(
    BooleanCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<BooleanCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<BooleanCustomFieldConfig, bool?>(
        path: BooleanCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(BooleanCustomFieldConfig root) => root.readonly;

  static BooleanCustomFieldConfig _setReadonly(
    BooleanCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<BooleanCustomFieldConfig, List<Permission>?>
  get requiresPermission =>
      const ZorphyLens<BooleanCustomFieldConfig, List<Permission>?>(
        path: BooleanCustomFieldConfig.requiresPermissionPointer,
        get: _getRequiresPermission,
        set: _setRequiresPermission,
      );

  static List<Permission>? _getRequiresPermission(
    BooleanCustomFieldConfig root,
  ) => root.requiresPermission;

  static BooleanCustomFieldConfig _setRequiresPermission(
    BooleanCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  ZorphyLens<BooleanCustomFieldConfig, String> get type =>
      const ZorphyLens<BooleanCustomFieldConfig, String>(
        path: BooleanCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(BooleanCustomFieldConfig root) => root.type;

  static BooleanCustomFieldConfig _setType(
    BooleanCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<BooleanCustomFieldConfig, Map<String, dynamic>?> get ui =>
      const ZorphyLens<BooleanCustomFieldConfig, Map<String, dynamic>?>(
        path: BooleanCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Map<String, dynamic>? _getUi(BooleanCustomFieldConfig root) => root.ui;

  static BooleanCustomFieldConfig _setUi(
    BooleanCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [BooleanCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `BooleanCustomFieldConfigFields.all`.
abstract final class BooleanCustomFieldConfigFields {
  static const ZorphyField<BooleanCustomFieldConfig, List<LocalizedString>?>
  description = ZorphyField<BooleanCustomFieldConfig, List<LocalizedString>?>(
    name: 'description',
    jsonKey: 'description',
    pointer: BooleanCustomFieldConfig.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<BooleanCustomFieldConfig, bool?> internal =
      ZorphyField<BooleanCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: BooleanCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<BooleanCustomFieldConfig, List<LocalizedString>?>
  label = ZorphyField<BooleanCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: BooleanCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<BooleanCustomFieldConfig, bool> list =
      ZorphyField<BooleanCustomFieldConfig, bool>(
        name: 'list',
        jsonKey: 'list',
        pointer: BooleanCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static const ZorphyField<BooleanCustomFieldConfig, String> name =
      ZorphyField<BooleanCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: BooleanCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<BooleanCustomFieldConfig, bool?> nullable =
      ZorphyField<BooleanCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: BooleanCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<BooleanCustomFieldConfig, bool?> readonly =
      ZorphyField<BooleanCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: BooleanCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<BooleanCustomFieldConfig, List<Permission>?>
  requiresPermission = ZorphyField<BooleanCustomFieldConfig, List<Permission>?>(
    name: 'requiresPermission',
    jsonKey: 'requiresPermission',
    pointer: BooleanCustomFieldConfig.requiresPermissionPointer,
    get: _getRequiresPermission,
    set: _setRequiresPermission,
  );

  static const ZorphyField<BooleanCustomFieldConfig, String> type =
      ZorphyField<BooleanCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: BooleanCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<BooleanCustomFieldConfig, Map<String, dynamic>?> ui =
      ZorphyField<BooleanCustomFieldConfig, Map<String, dynamic>?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: BooleanCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<BooleanCustomFieldConfig, Object?>> all =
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
    BooleanCustomFieldConfig root,
  ) => root.description;

  static BooleanCustomFieldConfig _setDescription(
    BooleanCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(BooleanCustomFieldConfig root) => root.internal;

  static BooleanCustomFieldConfig _setInternal(
    BooleanCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(BooleanCustomFieldConfig root) =>
      root.label;

  static BooleanCustomFieldConfig _setLabel(
    BooleanCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static bool _getList(BooleanCustomFieldConfig root) => root.list;

  static BooleanCustomFieldConfig _setList(
    BooleanCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  static String _getName(BooleanCustomFieldConfig root) => root.name;

  static BooleanCustomFieldConfig _setName(
    BooleanCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(BooleanCustomFieldConfig root) => root.nullable;

  static BooleanCustomFieldConfig _setNullable(
    BooleanCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static bool? _getReadonly(BooleanCustomFieldConfig root) => root.readonly;

  static BooleanCustomFieldConfig _setReadonly(
    BooleanCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static List<Permission>? _getRequiresPermission(
    BooleanCustomFieldConfig root,
  ) => root.requiresPermission;

  static BooleanCustomFieldConfig _setRequiresPermission(
    BooleanCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  static String _getType(BooleanCustomFieldConfig root) => root.type;

  static BooleanCustomFieldConfig _setType(
    BooleanCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Map<String, dynamic>? _getUi(BooleanCustomFieldConfig root) => root.ui;

  static BooleanCustomFieldConfig _setUi(
    BooleanCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}
