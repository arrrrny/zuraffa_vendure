// dart format width=80
part of 'config_arg_definition.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ConfigArgDefinition
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ConfigArgDefinition.fromTrusted({
    Map<String, dynamic>? defaultValue,
    this.description,
    this.label,
    required this.list,
    required this.name,
    required this.required_,
    required this.type,
    Map<String, dynamic>? ui,
  }) : defaultValue = defaultValue == null
           ? null
           : Map<String, dynamic>.unmodifiable(defaultValue),
       ui = ui == null ? null : Map<String, dynamic>.unmodifiable(ui);

  final Map<String, dynamic>? defaultValue;

  final String? description;

  final String? label;

  final bool list;

  final String name;

  final bool required_;

  final String type;

  final Map<String, dynamic>? ui;

  static const ConfigArgDefinitionLenses lenses = ConfigArgDefinitionLenses();

  static const String defaultValuePointer = '/defaultValue';

  static const String descriptionPointer = '/description';

  static const String labelPointer = '/label';

  static const String listPointer = '/list';

  static const String namePointer = '/name';

  static const String required_Pointer = '/required_';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  ConfigArgDefinitionCopyWith get copyWith =>
      _ConfigArgDefinitionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConfigArgDefinition &&
        ZorphyCollections.equals(this.defaultValue, other.defaultValue) &&
        this.description == other.description &&
        this.label == other.label &&
        this.list == other.list &&
        this.name == other.name &&
        this.required_ == other.required_ &&
        this.type == other.type &&
        ZorphyCollections.equals(this.ui, other.ui);
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(defaultValue),
    description,
    label,
    list,
    name,
    required_,
    type,
    ZorphyCollections.hash(ui),
  ]);

  @override
  String toString() =>
      'ConfigArgDefinition(defaultValue: ${defaultValue}, description: ${description}, label: ${label}, list: ${list}, name: ${name}, required_: ${required_}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<ConfigArgDefinition> fromWire(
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
      return BoundaryErr<ConfigArgDefinition>(
        targetType: 'ConfigArgDefinition',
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
          'defaultValue',
          'description',
          'label',
          'list',
          'name',
          'required_',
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
    final Object? raw_defaultValue = rawMap['defaultValue'];
    Map<String, dynamic>? _defaultValue;
    if (raw_defaultValue != null) {
      final map_defaultValue = _boundaryObject(
        raw_defaultValue,
        defaultValuePointer,
        violations,
      );
      if (map_defaultValue != null) {
        final decoded_defaultValue = <String, dynamic>{};
        for (final entry in map_defaultValue.entries) {
          final path_defaultValue =
              defaultValuePointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          if (map_defaultValue[entry.key] == null) {
            decoded_defaultValue[entry.key] = null;
          } else {
            final element_defaultValue = _boundaryAs<dynamic>(
              map_defaultValue[entry.key],
              path_defaultValue,
              violations,
            );
            if (element_defaultValue != null) {
              decoded_defaultValue[entry.key] = element_defaultValue;
            }
          }
        }
        _defaultValue = decoded_defaultValue;
      }
    }
    final Object? raw_description = rawMap['description'];
    String? _description;
    if (raw_description != null) {
      _description = _boundaryAs<String>(
        raw_description,
        descriptionPointer,
        violations,
      );
    }
    final Object? raw_label = rawMap['label'];
    String? _label;
    if (raw_label != null) {
      _label = _boundaryAs<String>(raw_label, labelPointer, violations);
    }
    final Object? raw_list = rawMap['list'];
    final bool? _list = _boundaryAs<bool>(raw_list, listPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_required_ = rawMap['required_'];
    final bool? _required_ = _boundaryAs<bool>(
      raw_required_,
      required_Pointer,
      violations,
    );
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
      return BoundaryErr<ConfigArgDefinition>(
        targetType: 'ConfigArgDefinition',
        violations: violations,
      );
    }
    return BoundaryOk<ConfigArgDefinition>(
      ConfigArgDefinition.fromTrusted(
        defaultValue: _defaultValue,
        description: _description,
        label: _label,
        list: _list!,
        name: _name!,
        required_: _required_!,
        type: _type!,
        ui: _ui,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ConfigArgDefinition',
      );
    }
    final map = <String, Object?>{};
    final _defaultValue = this.defaultValue;
    if (_defaultValue != null) {
      map['defaultValue'] = _defaultValue;
    }
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description;
    }
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label;
    }
    map['list'] = this.list;
    map['name'] = this.name;
    map['required_'] = this.required_;
    map['type'] = this.type;
    final _ui = this.ui;
    if (_ui != null) {
      map['ui'] = _ui;
    }
    return map;
  }

  static ZorphyBoundaryResult<ConfigArgDefinition> fromJson(
    Map<String, dynamic> json,
  ) {
    return ConfigArgDefinition.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ConfigArgDefinition].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ConfigArgDefinition, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      defaultValuePointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: defaultValuePointer,
        get: (root) => root.defaultValue,
        set: (root, value) =>
            root.copyWith(defaultValue: value as Map<String, dynamic>?),
      ),
      descriptionPointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String?),
      ),
      labelPointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String?),
      ),
      listPointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: listPointer,
        get: (root) => root.list,
        set: (root, value) => root.copyWith(list: value as bool),
      ),
      namePointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      required_Pointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: required_Pointer,
        get: (root) => root.required_,
        set: (root, value) => root.copyWith(required_: value as bool),
      ),
      typePointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value as Map<String, dynamic>?),
      ),
      _ => null,
    };
  }
}

abstract interface class ConfigArgDefinitionCopyWith {
  ConfigArgDefinition call({
    Map<String, dynamic>? defaultValue,
    String? description,
    String? label,
    bool? list,
    String? name,
    bool? required_,
    String? type,
    Map<String, dynamic>? ui,
  });
}

final class _ConfigArgDefinitionCopyWith
    implements ConfigArgDefinitionCopyWith {
  const _ConfigArgDefinitionCopyWith(this._value);

  final ConfigArgDefinition _value;

  @override
  ConfigArgDefinition call({
    Object? defaultValue = _sentinel,
    Object? description = _sentinel,
    Object? label = _sentinel,
    Object? list,
    Object? name,
    Object? required_,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return ConfigArgDefinition.fromTrusted(
      defaultValue: _zorphyCopyWithIdentical(defaultValue, _sentinel)
          ? _value.defaultValue
          : defaultValue as Map<String, dynamic>?,
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as String?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as String?,
      list: list == null ? _value.list : list as bool,
      name: name == null ? _value.name : name as String,
      required_: required_ == null ? _value.required_ : required_ as bool,
      type: type == null ? _value.type : type as String,
      ui: _zorphyCopyWithIdentical(ui, _sentinel)
          ? _value.ui
          : ui as Map<String, dynamic>?,
    );
  }
}

class ConfigArgDefinitionMockData {
  ConfigArgDefinitionMockData._();

  static ConfigArgDefinition single({int seed = 0, int depth = 0}) {
    return ConfigArgDefinition.fromTrusted(
      defaultValue: {},
      description: 'description-${seed}',
      label: 'label-${seed}',
      list: seed.isEven,
      name: 'name-${seed}',
      required_: seed.isEven,
      type: 'type-${seed}',
      ui: {},
    );
  }

  static ConfigArgDefinition? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ConfigArgDefinition> list({int count = 10}) {
    return List<ConfigArgDefinition>.generate(
      count,
      (index) => single(seed: index),
    );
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

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) return value;
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ConfigArgDefinition] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ConfigArgDefinition.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ConfigArgDefinitionLenses {
  const ConfigArgDefinitionLenses();

  ZorphyLens<ConfigArgDefinition, Map<String, dynamic>?> get defaultValue =>
      const ZorphyLens<ConfigArgDefinition, Map<String, dynamic>?>(
        path: ConfigArgDefinition.defaultValuePointer,
        get: _getDefaultValue,
        set: _setDefaultValue,
      );

  static Map<String, dynamic>? _getDefaultValue(ConfigArgDefinition root) =>
      root.defaultValue;

  static ConfigArgDefinition _setDefaultValue(
    ConfigArgDefinition root,
    Map<String, dynamic>? value,
  ) => root.copyWith(defaultValue: value);

  ZorphyLens<ConfigArgDefinition, String?> get description =>
      const ZorphyLens<ConfigArgDefinition, String?>(
        path: ConfigArgDefinition.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String? _getDescription(ConfigArgDefinition root) => root.description;

  static ConfigArgDefinition _setDescription(
    ConfigArgDefinition root,
    String? value,
  ) => root.copyWith(description: value);

  ZorphyLens<ConfigArgDefinition, String?> get label =>
      const ZorphyLens<ConfigArgDefinition, String?>(
        path: ConfigArgDefinition.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String? _getLabel(ConfigArgDefinition root) => root.label;

  static ConfigArgDefinition _setLabel(
    ConfigArgDefinition root,
    String? value,
  ) => root.copyWith(label: value);

  ZorphyLens<ConfigArgDefinition, bool> get list =>
      const ZorphyLens<ConfigArgDefinition, bool>(
        path: ConfigArgDefinition.listPointer,
        get: _getList,
        set: _setList,
      );

  static bool _getList(ConfigArgDefinition root) => root.list;

  static ConfigArgDefinition _setList(ConfigArgDefinition root, bool value) =>
      root.copyWith(list: value);

  ZorphyLens<ConfigArgDefinition, String> get name =>
      const ZorphyLens<ConfigArgDefinition, String>(
        path: ConfigArgDefinition.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ConfigArgDefinition root) => root.name;

  static ConfigArgDefinition _setName(ConfigArgDefinition root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ConfigArgDefinition, bool> get required_ =>
      const ZorphyLens<ConfigArgDefinition, bool>(
        path: ConfigArgDefinition.required_Pointer,
        get: _getRequired_,
        set: _setRequired_,
      );

  static bool _getRequired_(ConfigArgDefinition root) => root.required_;

  static ConfigArgDefinition _setRequired_(
    ConfigArgDefinition root,
    bool value,
  ) => root.copyWith(required_: value);

  ZorphyLens<ConfigArgDefinition, String> get type =>
      const ZorphyLens<ConfigArgDefinition, String>(
        path: ConfigArgDefinition.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(ConfigArgDefinition root) => root.type;

  static ConfigArgDefinition _setType(ConfigArgDefinition root, String value) =>
      root.copyWith(type: value);

  ZorphyLens<ConfigArgDefinition, Map<String, dynamic>?> get ui =>
      const ZorphyLens<ConfigArgDefinition, Map<String, dynamic>?>(
        path: ConfigArgDefinition.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Map<String, dynamic>? _getUi(ConfigArgDefinition root) => root.ui;

  static ConfigArgDefinition _setUi(
    ConfigArgDefinition root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [ConfigArgDefinition] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ConfigArgDefinitionFields.all`.
abstract final class ConfigArgDefinitionFields {
  static const ZorphyField<ConfigArgDefinition, Map<String, dynamic>?>
  defaultValue = ZorphyField<ConfigArgDefinition, Map<String, dynamic>?>(
    name: 'defaultValue',
    jsonKey: 'defaultValue',
    pointer: ConfigArgDefinition.defaultValuePointer,
    get: _getDefaultValue,
    set: _setDefaultValue,
  );

  static const ZorphyField<ConfigArgDefinition, String?> description =
      ZorphyField<ConfigArgDefinition, String?>(
        name: 'description',
        jsonKey: 'description',
        pointer: ConfigArgDefinition.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<ConfigArgDefinition, String?> label =
      ZorphyField<ConfigArgDefinition, String?>(
        name: 'label',
        jsonKey: 'label',
        pointer: ConfigArgDefinition.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<ConfigArgDefinition, bool> list =
      ZorphyField<ConfigArgDefinition, bool>(
        name: 'list',
        jsonKey: 'list',
        pointer: ConfigArgDefinition.listPointer,
        get: _getList,
        set: _setList,
      );

  static const ZorphyField<ConfigArgDefinition, String> name =
      ZorphyField<ConfigArgDefinition, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ConfigArgDefinition.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ConfigArgDefinition, bool> required_ =
      ZorphyField<ConfigArgDefinition, bool>(
        name: 'required_',
        jsonKey: 'required_',
        pointer: ConfigArgDefinition.required_Pointer,
        get: _getRequired_,
        set: _setRequired_,
      );

  static const ZorphyField<ConfigArgDefinition, String> type =
      ZorphyField<ConfigArgDefinition, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: ConfigArgDefinition.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<ConfigArgDefinition, Map<String, dynamic>?> ui =
      ZorphyField<ConfigArgDefinition, Map<String, dynamic>?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: ConfigArgDefinition.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<ConfigArgDefinition, Object?>> all =
      List.unmodifiable([
        defaultValue.asObject,
        description.asObject,
        label.asObject,
        list.asObject,
        name.asObject,
        required_.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static Map<String, dynamic>? _getDefaultValue(ConfigArgDefinition root) =>
      root.defaultValue;

  static ConfigArgDefinition _setDefaultValue(
    ConfigArgDefinition root,
    Map<String, dynamic>? value,
  ) => root.copyWith(defaultValue: value);

  static String? _getDescription(ConfigArgDefinition root) => root.description;

  static ConfigArgDefinition _setDescription(
    ConfigArgDefinition root,
    String? value,
  ) => root.copyWith(description: value);

  static String? _getLabel(ConfigArgDefinition root) => root.label;

  static ConfigArgDefinition _setLabel(
    ConfigArgDefinition root,
    String? value,
  ) => root.copyWith(label: value);

  static bool _getList(ConfigArgDefinition root) => root.list;

  static ConfigArgDefinition _setList(ConfigArgDefinition root, bool value) =>
      root.copyWith(list: value);

  static String _getName(ConfigArgDefinition root) => root.name;

  static ConfigArgDefinition _setName(ConfigArgDefinition root, String value) =>
      root.copyWith(name: value);

  static bool _getRequired_(ConfigArgDefinition root) => root.required_;

  static ConfigArgDefinition _setRequired_(
    ConfigArgDefinition root,
    bool value,
  ) => root.copyWith(required_: value);

  static String _getType(ConfigArgDefinition root) => root.type;

  static ConfigArgDefinition _setType(ConfigArgDefinition root, String value) =>
      root.copyWith(type: value);

  static Map<String, dynamic>? _getUi(ConfigArgDefinition root) => root.ui;

  static ConfigArgDefinition _setUi(
    ConfigArgDefinition root,
    Map<String, dynamic>? value,
  ) => root.copyWith(ui: value);
}
