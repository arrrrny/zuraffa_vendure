// dart format width=80
part of 'date_time_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class DateTimeCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  DateTimeCustomFieldConfig.fromTrusted({
    List<LocalizedString>? description,
    this.internal,
    List<LocalizedString>? label,
    required this.list,
    this.max,
    this.min,
    required this.name,
    this.nullable,
    this.readonly,
    List<Permission>? requiresPermission,
    this.step,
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

  final String? max;

  final String? min;

  final String name;

  final bool? nullable;

  final bool? readonly;

  final List<Permission>? requiresPermission;

  final int? step;

  final String type;

  final Map<String, dynamic>? ui;

  static const DateTimeCustomFieldConfigLenses lenses =
      DateTimeCustomFieldConfigLenses();

  static const String descriptionPointer = '/description';

  static const String internalPointer = '/internal';

  static const String labelPointer = '/label';

  static const String listPointer = '/list';

  static const String maxPointer = '/max';

  static const String minPointer = '/min';

  static const String namePointer = '/name';

  static const String nullablePointer = '/nullable';

  static const String readonlyPointer = '/readonly';

  static const String requiresPermissionPointer = '/requiresPermission';

  static const String stepPointer = '/step';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  DateTimeCustomFieldConfigCopyWith get copyWith =>
      _DateTimeCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DateTimeCustomFieldConfig &&
        ZorphyCollections.equals(this.description, other.description) &&
        this.internal == other.internal &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.list == other.list &&
        this.max == other.max &&
        this.min == other.min &&
        this.name == other.name &&
        this.nullable == other.nullable &&
        this.readonly == other.readonly &&
        ZorphyCollections.equals(
          this.requiresPermission,
          other.requiresPermission,
        ) &&
        this.step == other.step &&
        this.type == other.type &&
        ZorphyCollections.equals(this.ui, other.ui);
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(description),
    internal,
    ZorphyCollections.hash(label),
    list,
    max,
    min,
    name,
    nullable,
    readonly,
    ZorphyCollections.hash(requiresPermission),
    step,
    type,
    ZorphyCollections.hash(ui),
  ]);

  @override
  String toString() =>
      'DateTimeCustomFieldConfig(description: ${description}, internal: ${internal}, label: ${label}, list: ${list}, max: ${max}, min: ${min}, name: ${name}, nullable: ${nullable}, readonly: ${readonly}, requiresPermission: ${requiresPermission}, step: ${step}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<DateTimeCustomFieldConfig> fromWire(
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
      return BoundaryErr<DateTimeCustomFieldConfig>(
        targetType: 'DateTimeCustomFieldConfig',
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
          'max',
          'min',
          'name',
          'nullable',
          'readonly',
          'requiresPermission',
          'step',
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
    final Object? raw_max = rawMap['max'];
    String? _max;
    if (raw_max != null) {
      _max = _boundaryAs<String>(raw_max, maxPointer, violations);
    }
    final Object? raw_min = rawMap['min'];
    String? _min;
    if (raw_min != null) {
      _min = _boundaryAs<String>(raw_min, minPointer, violations);
    }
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
    final Object? raw_step = rawMap['step'];
    int? _step;
    if (raw_step != null) {
      _step = _boundaryAs<int>(raw_step, stepPointer, violations);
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
      return BoundaryErr<DateTimeCustomFieldConfig>(
        targetType: 'DateTimeCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<DateTimeCustomFieldConfig>(
      DateTimeCustomFieldConfig.fromTrusted(
        description: _description,
        internal: _internal,
        label: _label,
        list: _list!,
        max: _max,
        min: _min,
        name: _name!,
        nullable: _nullable,
        readonly: _readonly,
        requiresPermission: _requiresPermission,
        step: _step,
        type: _type!,
        ui: _ui,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DateTimeCustomFieldConfig',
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
    final _max = this.max;
    if (_max != null) {
      map['max'] = _max;
    }
    final _min = this.min;
    if (_min != null) {
      map['min'] = _min;
    }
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
    final _step = this.step;
    if (_step != null) {
      map['step'] = _step;
    }
    map['type'] = this.type;
    final _ui = this.ui;
    if (_ui != null) {
      map['ui'] = _ui;
    }
    return map;
  }

  static ZorphyBoundaryResult<DateTimeCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return DateTimeCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DateTimeCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DateTimeCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      listPointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: listPointer,
        get: (root) => root.list,
        set: (root, value) => root.copyWith(list: value as bool),
      ),
      maxPointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: maxPointer,
        get: (root) => root.max,
        set: (root, value) => root.copyWith(max: value as String?),
      ),
      minPointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: minPointer,
        get: (root) => root.min,
        set: (root, value) => root.copyWith(min: value as String?),
      ),
      namePointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      readonlyPointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      requiresPermissionPointer =>
        ZorphyLens<DateTimeCustomFieldConfig, Object?>(
          path: requiresPermissionPointer,
          get: (root) => root.requiresPermission,
          set: (root, value) =>
              root.copyWith(requiresPermission: value as List<Permission>?),
        ),
      stepPointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: stepPointer,
        get: (root) => root.step,
        set: (root, value) => root.copyWith(step: value as int?),
      ),
      typePointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<DateTimeCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value as Map<String, dynamic>?),
      ),
      _ => null,
    };
  }
}

abstract interface class DateTimeCustomFieldConfigCopyWith {
  DateTimeCustomFieldConfig call({
    List<LocalizedString>? description,
    bool? internal,
    List<LocalizedString>? label,
    bool? list,
    String? max,
    String? min,
    String? name,
    bool? nullable,
    bool? readonly,
    List<Permission>? requiresPermission,
    int? step,
    String? type,
    Map<String, dynamic>? ui,
  });
}

final class _DateTimeCustomFieldConfigCopyWith
    implements DateTimeCustomFieldConfigCopyWith {
  const _DateTimeCustomFieldConfigCopyWith(this._value);

  final DateTimeCustomFieldConfig _value;

  @override
  DateTimeCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? list,
    Object? max = _sentinel,
    Object? min = _sentinel,
    Object? name,
    Object? nullable = _sentinel,
    Object? readonly = _sentinel,
    Object? requiresPermission = _sentinel,
    Object? step = _sentinel,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return DateTimeCustomFieldConfig.fromTrusted(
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
      max: _zorphyCopyWithIdentical(max, _sentinel)
          ? _value.max
          : max as String?,
      min: _zorphyCopyWithIdentical(min, _sentinel)
          ? _value.min
          : min as String?,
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
      step: _zorphyCopyWithIdentical(step, _sentinel)
          ? _value.step
          : step as int?,
      type: type == null ? _value.type : type as String,
      ui: _zorphyCopyWithIdentical(ui, _sentinel)
          ? _value.ui
          : ui as Map<String, dynamic>?,
    );
  }
}

class DateTimeCustomFieldConfigMockData {
  DateTimeCustomFieldConfigMockData._();

  static DateTimeCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'DateTimeCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return DateTimeCustomFieldConfig.fromTrusted(
      description: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      internal: (seed + 701) % 2 == 0,
      label: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      list: seed.isEven,
      max: 'max-${seed}',
      min: 'min-${seed}',
      name: 'name-${seed}',
      nullable: (seed + 817) % 2 == 0,
      readonly: seed.isEven,
      requiresPermission: [Permission.values[seed % Permission.values.length]],
      step: seed % 97 + 684,
      type: 'type-${seed}',
      ui: {},
    );
  }

  static DateTimeCustomFieldConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DateTimeCustomFieldConfig> list({int count = 10}) {
    return List<DateTimeCustomFieldConfig>.generate(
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

/// Typed lenses over [DateTimeCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DateTimeCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DateTimeCustomFieldConfigLenses {
  const DateTimeCustomFieldConfigLenses();

  ZorphyLens<DateTimeCustomFieldConfig, List<LocalizedString>?>
  get description =>
      const ZorphyLens<DateTimeCustomFieldConfig, List<LocalizedString>?>(
        path: DateTimeCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(
    DateTimeCustomFieldConfig root,
  ) => root.description;

  static DateTimeCustomFieldConfig _setDescription(
    DateTimeCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<DateTimeCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<DateTimeCustomFieldConfig, bool?>(
        path: DateTimeCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(DateTimeCustomFieldConfig root) => root.internal;

  static DateTimeCustomFieldConfig _setInternal(
    DateTimeCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<DateTimeCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<DateTimeCustomFieldConfig, List<LocalizedString>?>(
        path: DateTimeCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(DateTimeCustomFieldConfig root) =>
      root.label;

  static DateTimeCustomFieldConfig _setLabel(
    DateTimeCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<DateTimeCustomFieldConfig, bool> get list =>
      const ZorphyLens<DateTimeCustomFieldConfig, bool>(
        path: DateTimeCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static bool _getList(DateTimeCustomFieldConfig root) => root.list;

  static DateTimeCustomFieldConfig _setList(
    DateTimeCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  ZorphyLens<DateTimeCustomFieldConfig, String?> get max =>
      const ZorphyLens<DateTimeCustomFieldConfig, String?>(
        path: DateTimeCustomFieldConfig.maxPointer,
        get: _getMax,
        set: _setMax,
      );

  static String? _getMax(DateTimeCustomFieldConfig root) => root.max;

  static DateTimeCustomFieldConfig _setMax(
    DateTimeCustomFieldConfig root,
    String? value,
  ) => root.copyWith(max: value);

  ZorphyLens<DateTimeCustomFieldConfig, String?> get min =>
      const ZorphyLens<DateTimeCustomFieldConfig, String?>(
        path: DateTimeCustomFieldConfig.minPointer,
        get: _getMin,
        set: _setMin,
      );

  static String? _getMin(DateTimeCustomFieldConfig root) => root.min;

  static DateTimeCustomFieldConfig _setMin(
    DateTimeCustomFieldConfig root,
    String? value,
  ) => root.copyWith(min: value);

  ZorphyLens<DateTimeCustomFieldConfig, String> get name =>
      const ZorphyLens<DateTimeCustomFieldConfig, String>(
        path: DateTimeCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(DateTimeCustomFieldConfig root) => root.name;

  static DateTimeCustomFieldConfig _setName(
    DateTimeCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<DateTimeCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<DateTimeCustomFieldConfig, bool?>(
        path: DateTimeCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(DateTimeCustomFieldConfig root) => root.nullable;

  static DateTimeCustomFieldConfig _setNullable(
    DateTimeCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<DateTimeCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<DateTimeCustomFieldConfig, bool?>(
        path: DateTimeCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(DateTimeCustomFieldConfig root) => root.readonly;

  static DateTimeCustomFieldConfig _setReadonly(
    DateTimeCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<DateTimeCustomFieldConfig, List<Permission>?>
  get requiresPermission =>
      const ZorphyLens<DateTimeCustomFieldConfig, List<Permission>?>(
        path: DateTimeCustomFieldConfig.requiresPermissionPointer,
        get: _getRequiresPermission,
        set: _setRequiresPermission,
      );

  static List<Permission>? _getRequiresPermission(
    DateTimeCustomFieldConfig root,
  ) => root.requiresPermission;

  static DateTimeCustomFieldConfig _setRequiresPermission(
    DateTimeCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  ZorphyLens<DateTimeCustomFieldConfig, int?> get step =>
      const ZorphyLens<DateTimeCustomFieldConfig, int?>(
        path: DateTimeCustomFieldConfig.stepPointer,
        get: _getStep,
        set: _setStep,
      );

  static int? _getStep(DateTimeCustomFieldConfig root) => root.step;

  static DateTimeCustomFieldConfig _setStep(
    DateTimeCustomFieldConfig root,
    int? value,
  ) => root.copyWith(step: value);

  ZorphyLens<DateTimeCustomFieldConfig, String> get type =>
      const ZorphyLens<DateTimeCustomFieldConfig, String>(
        path: DateTimeCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(DateTimeCustomFieldConfig root) => root.type;

  static DateTimeCustomFieldConfig _setType(
    DateTimeCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<DateTimeCustomFieldConfig, Map<String, dynamic>?> get ui =>
      const ZorphyLens<DateTimeCustomFieldConfig, Map<String, dynamic>?>(
        path: DateTimeCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Map<String, dynamic>? _getUi(DateTimeCustomFieldConfig root) =>
      root.ui;

  static DateTimeCustomFieldConfig _setUi(
    DateTimeCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [DateTimeCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DateTimeCustomFieldConfigFields.all`.
abstract final class DateTimeCustomFieldConfigFields {
  static const ZorphyField<DateTimeCustomFieldConfig, List<LocalizedString>?>
  description = ZorphyField<DateTimeCustomFieldConfig, List<LocalizedString>?>(
    name: 'description',
    jsonKey: 'description',
    pointer: DateTimeCustomFieldConfig.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<DateTimeCustomFieldConfig, bool?> internal =
      ZorphyField<DateTimeCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: DateTimeCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, List<LocalizedString>?>
  label = ZorphyField<DateTimeCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: DateTimeCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<DateTimeCustomFieldConfig, bool> list =
      ZorphyField<DateTimeCustomFieldConfig, bool>(
        name: 'list',
        jsonKey: 'list',
        pointer: DateTimeCustomFieldConfig.listPointer,
        get: _getList,
        set: _setList,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, String?> max =
      ZorphyField<DateTimeCustomFieldConfig, String?>(
        name: 'max',
        jsonKey: 'max',
        pointer: DateTimeCustomFieldConfig.maxPointer,
        get: _getMax,
        set: _setMax,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, String?> min =
      ZorphyField<DateTimeCustomFieldConfig, String?>(
        name: 'min',
        jsonKey: 'min',
        pointer: DateTimeCustomFieldConfig.minPointer,
        get: _getMin,
        set: _setMin,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, String> name =
      ZorphyField<DateTimeCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: DateTimeCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, bool?> nullable =
      ZorphyField<DateTimeCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: DateTimeCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, bool?> readonly =
      ZorphyField<DateTimeCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: DateTimeCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, List<Permission>?>
  requiresPermission =
      ZorphyField<DateTimeCustomFieldConfig, List<Permission>?>(
        name: 'requiresPermission',
        jsonKey: 'requiresPermission',
        pointer: DateTimeCustomFieldConfig.requiresPermissionPointer,
        get: _getRequiresPermission,
        set: _setRequiresPermission,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, int?> step =
      ZorphyField<DateTimeCustomFieldConfig, int?>(
        name: 'step',
        jsonKey: 'step',
        pointer: DateTimeCustomFieldConfig.stepPointer,
        get: _getStep,
        set: _setStep,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, String> type =
      ZorphyField<DateTimeCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: DateTimeCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<DateTimeCustomFieldConfig, Map<String, dynamic>?>
  ui = ZorphyField<DateTimeCustomFieldConfig, Map<String, dynamic>?>(
    name: 'ui',
    jsonKey: 'ui',
    pointer: DateTimeCustomFieldConfig.uiPointer,
    get: _getUi,
    set: _setUi,
  );

  static final List<ZorphyField<DateTimeCustomFieldConfig, Object?>> all =
      List.unmodifiable([
        description.asObject,
        internal.asObject,
        label.asObject,
        list.asObject,
        max.asObject,
        min.asObject,
        name.asObject,
        nullable.asObject,
        readonly.asObject,
        requiresPermission.asObject,
        step.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static List<LocalizedString>? _getDescription(
    DateTimeCustomFieldConfig root,
  ) => root.description;

  static DateTimeCustomFieldConfig _setDescription(
    DateTimeCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(DateTimeCustomFieldConfig root) => root.internal;

  static DateTimeCustomFieldConfig _setInternal(
    DateTimeCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(DateTimeCustomFieldConfig root) =>
      root.label;

  static DateTimeCustomFieldConfig _setLabel(
    DateTimeCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static bool _getList(DateTimeCustomFieldConfig root) => root.list;

  static DateTimeCustomFieldConfig _setList(
    DateTimeCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list: value);

  static String? _getMax(DateTimeCustomFieldConfig root) => root.max;

  static DateTimeCustomFieldConfig _setMax(
    DateTimeCustomFieldConfig root,
    String? value,
  ) => root.copyWith(max: value);

  static String? _getMin(DateTimeCustomFieldConfig root) => root.min;

  static DateTimeCustomFieldConfig _setMin(
    DateTimeCustomFieldConfig root,
    String? value,
  ) => root.copyWith(min: value);

  static String _getName(DateTimeCustomFieldConfig root) => root.name;

  static DateTimeCustomFieldConfig _setName(
    DateTimeCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(DateTimeCustomFieldConfig root) => root.nullable;

  static DateTimeCustomFieldConfig _setNullable(
    DateTimeCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static bool? _getReadonly(DateTimeCustomFieldConfig root) => root.readonly;

  static DateTimeCustomFieldConfig _setReadonly(
    DateTimeCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static List<Permission>? _getRequiresPermission(
    DateTimeCustomFieldConfig root,
  ) => root.requiresPermission;

  static DateTimeCustomFieldConfig _setRequiresPermission(
    DateTimeCustomFieldConfig root,
    List<Permission>? value,
  ) => root.copyWith(requiresPermission: value);

  static int? _getStep(DateTimeCustomFieldConfig root) => root.step;

  static DateTimeCustomFieldConfig _setStep(
    DateTimeCustomFieldConfig root,
    int? value,
  ) => root.copyWith(step: value);

  static String _getType(DateTimeCustomFieldConfig root) => root.type;

  static DateTimeCustomFieldConfig _setType(
    DateTimeCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Map<String, dynamic>? _getUi(DateTimeCustomFieldConfig root) =>
      root.ui;

  static DateTimeCustomFieldConfig _setUi(
    DateTimeCustomFieldConfig root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}
