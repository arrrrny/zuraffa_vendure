// dart format width=80
part of 'adjustment.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Adjustment implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  Adjustment.fromTrusted({
    required this.adjustmentSource,
    required this.amount,
    Map<String, dynamic>? data,
    required this.description,
    required this.type,
  }) : data = data == null ? null : Map<String, dynamic>.unmodifiable(data);

  final String adjustmentSource;

  final double amount;

  final Map<String, dynamic>? data;

  final String description;

  final AdjustmentType type;

  static const AdjustmentLenses lenses = AdjustmentLenses();

  static const String adjustmentSourcePointer = '/adjustmentSource';

  static const String amountPointer = '/amount';

  static const String dataPointer = '/data';

  static const String descriptionPointer = '/description';

  static const String typePointer = '/type';

  AdjustmentCopyWith get copyWith => _AdjustmentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Adjustment &&
        this.adjustmentSource == other.adjustmentSource &&
        this.amount == other.amount &&
        ZorphyCollections.equals(this.data, other.data) &&
        this.description == other.description &&
        this.type == other.type;
  }

  @override
  int get hashCode => Object.hashAll([
    adjustmentSource,
    amount,
    ZorphyCollections.hash(data),
    description,
    type,
  ]);

  @override
  String toString() =>
      'Adjustment(adjustmentSource: ${adjustmentSource}, amount: ${amount}, data: ${data}, description: ${description}, type: ${type})';

  static ZorphyBoundaryResult<Adjustment> fromWire(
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
      return BoundaryErr<Adjustment>(
        targetType: 'Adjustment',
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
          'adjustmentSource',
          'amount',
          'data',
          'description',
          'type',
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
    final Object? raw_adjustmentSource = rawMap['adjustmentSource'];
    final String? _adjustmentSource = _boundaryAs<String>(
      raw_adjustmentSource,
      adjustmentSourcePointer,
      violations,
    );
    final Object? raw_amount = rawMap['amount'];
    final double? _amount = _boundaryDouble(
      raw_amount,
      amountPointer,
      violations,
    );
    final Object? raw_data = rawMap['data'];
    Map<String, dynamic>? _data;
    if (raw_data != null) {
      final map_data = _boundaryObject(raw_data, dataPointer, violations);
      if (map_data != null) {
        final decoded_data = <String, dynamic>{};
        for (final entry in map_data.entries) {
          final path_data =
              dataPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
          if (map_data[entry.key] == null) {
            decoded_data[entry.key] = null;
          } else {
            final element_data = _boundaryAs<dynamic>(
              map_data[entry.key],
              path_data,
              violations,
            );
            if (element_data != null) {
              decoded_data[entry.key] = element_data;
            }
          }
        }
        _data = decoded_data;
      }
    }
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final AdjustmentType? _type = ZorphyPatchWire.enumByName<AdjustmentType>(
      AdjustmentType.values,
      raw_type,
      typePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Adjustment>(
        targetType: 'Adjustment',
        violations: violations,
      );
    }
    return BoundaryOk<Adjustment>(
      Adjustment.fromTrusted(
        adjustmentSource: _adjustmentSource!,
        amount: _amount!,
        data: _data,
        description: _description!,
        type: _type!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Adjustment',
      );
    }
    final map = <String, Object?>{};
    map['adjustmentSource'] = this.adjustmentSource;
    map['amount'] = this.amount;
    final _data = this.data;
    if (_data != null) {
      map['data'] = _data;
    }
    map['description'] = this.description;
    map['type'] = this.type.name;
    return map;
  }

  static ZorphyBoundaryResult<Adjustment> fromJson(Map<String, dynamic> json) {
    return Adjustment.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Adjustment].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Adjustment, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      adjustmentSourcePointer => ZorphyLens<Adjustment, Object?>(
        path: adjustmentSourcePointer,
        get: (root) => root.adjustmentSource,
        set: (root, value) => root.copyWith(adjustmentSource: value as String),
      ),
      amountPointer => ZorphyLens<Adjustment, Object?>(
        path: amountPointer,
        get: (root) => root.amount,
        set: (root, value) => root.copyWith(amount: value as double),
      ),
      dataPointer => ZorphyLens<Adjustment, Object?>(
        path: dataPointer,
        get: (root) => root.data,
        set: (root, value) =>
            root.copyWith(data: value as Map<String, dynamic>?),
      ),
      descriptionPointer => ZorphyLens<Adjustment, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      typePointer => ZorphyLens<Adjustment, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as AdjustmentType),
      ),
      _ => null,
    };
  }
}

abstract interface class AdjustmentCopyWith {
  Adjustment call({
    String? adjustmentSource,
    double? amount,
    Map<String, dynamic>? data,
    String? description,
    AdjustmentType? type,
  });
}

final class _AdjustmentCopyWith implements AdjustmentCopyWith {
  const _AdjustmentCopyWith(this._value);

  final Adjustment _value;

  @override
  Adjustment call({
    Object? adjustmentSource,
    Object? amount,
    Object? data = _sentinel,
    Object? description,
    Object? type,
  }) {
    _value;
    return Adjustment.fromTrusted(
      adjustmentSource: adjustmentSource == null
          ? _value.adjustmentSource
          : adjustmentSource as String,
      amount: amount == null ? _value.amount : amount as double,
      data: _zorphyCopyWithIdentical(data, _sentinel)
          ? _value.data
          : data as Map<String, dynamic>?,
      description: description == null
          ? _value.description
          : description as String,
      type: type == null ? _value.type : type as AdjustmentType,
    );
  }
}

class AdjustmentMockData {
  AdjustmentMockData._();

  static Adjustment single({int seed = 0, int depth = 0}) {
    return Adjustment.fromTrusted(
      adjustmentSource: 'adjustmentsource-${seed}',
      amount: (seed % 97 + 200).toDouble() + 0.5,
      data: {},
      description: 'description-${seed}',
      type: AdjustmentType.values[seed % AdjustmentType.values.length],
    );
  }

  static Adjustment? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Adjustment> list({int count = 10}) {
    return List<Adjustment>.generate(count, (index) => single(seed: index));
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [Adjustment] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Adjustment.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AdjustmentLenses {
  const AdjustmentLenses();

  ZorphyLens<Adjustment, String> get adjustmentSource =>
      const ZorphyLens<Adjustment, String>(
        path: Adjustment.adjustmentSourcePointer,
        get: _getAdjustmentSource,
        set: _setAdjustmentSource,
      );

  static String _getAdjustmentSource(Adjustment root) => root.adjustmentSource;

  static Adjustment _setAdjustmentSource(Adjustment root, String value) =>
      root.copyWith(adjustmentSource: value);

  ZorphyLens<Adjustment, double> get amount =>
      const ZorphyLens<Adjustment, double>(
        path: Adjustment.amountPointer,
        get: _getAmount,
        set: _setAmount,
      );

  static double _getAmount(Adjustment root) => root.amount;

  static Adjustment _setAmount(Adjustment root, double value) =>
      root.copyWith(amount: value);

  ZorphyLens<Adjustment, Map<String, dynamic>?> get data =>
      const ZorphyLens<Adjustment, Map<String, dynamic>?>(
        path: Adjustment.dataPointer,
        get: _getData,
        set: _setData,
      );

  static Map<String, dynamic>? _getData(Adjustment root) => root.data;

  static Adjustment _setData(Adjustment root, Map<String, dynamic>? value) =>
      root.copyWith(data: value);

  ZorphyLens<Adjustment, String> get description =>
      const ZorphyLens<Adjustment, String>(
        path: Adjustment.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(Adjustment root) => root.description;

  static Adjustment _setDescription(Adjustment root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<Adjustment, AdjustmentType> get type =>
      const ZorphyLens<Adjustment, AdjustmentType>(
        path: Adjustment.typePointer,
        get: _getType,
        set: _setType,
      );

  static AdjustmentType _getType(Adjustment root) => root.type;

  static Adjustment _setType(Adjustment root, AdjustmentType value) =>
      root.copyWith(type: value);
}

/// Typed field descriptors over [Adjustment] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AdjustmentFields.all`.
abstract final class AdjustmentFields {
  static const ZorphyField<Adjustment, String> adjustmentSource =
      ZorphyField<Adjustment, String>(
        name: 'adjustmentSource',
        jsonKey: 'adjustmentSource',
        pointer: Adjustment.adjustmentSourcePointer,
        get: _getAdjustmentSource,
        set: _setAdjustmentSource,
      );

  static const ZorphyField<Adjustment, double> amount =
      ZorphyField<Adjustment, double>(
        name: 'amount',
        jsonKey: 'amount',
        pointer: Adjustment.amountPointer,
        get: _getAmount,
        set: _setAmount,
      );

  static const ZorphyField<Adjustment, Map<String, dynamic>?> data =
      ZorphyField<Adjustment, Map<String, dynamic>?>(
        name: 'data',
        jsonKey: 'data',
        pointer: Adjustment.dataPointer,
        get: _getData,
        set: _setData,
      );

  static const ZorphyField<Adjustment, String> description =
      ZorphyField<Adjustment, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: Adjustment.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<Adjustment, AdjustmentType> type =
      ZorphyField<Adjustment, AdjustmentType>(
        name: 'type',
        jsonKey: 'type',
        pointer: Adjustment.typePointer,
        get: _getType,
        set: _setType,
      );

  static final List<ZorphyField<Adjustment, Object?>> all = List.unmodifiable([
    adjustmentSource.asObject,
    amount.asObject,
    data.asObject,
    description.asObject,
    type.asObject,
  ]);

  static String _getAdjustmentSource(Adjustment root) => root.adjustmentSource;

  static Adjustment _setAdjustmentSource(Adjustment root, String value) =>
      root.copyWith(adjustmentSource: value);

  static double _getAmount(Adjustment root) => root.amount;

  static Adjustment _setAmount(Adjustment root, double value) =>
      root.copyWith(amount: value);

  static Map<String, dynamic>? _getData(Adjustment root) => root.data;

  static Adjustment _setData(Adjustment root, Map<String, dynamic>? value) =>
      root.copyWith(data: value);

  static String _getDescription(Adjustment root) => root.description;

  static Adjustment _setDescription(Adjustment root, String value) =>
      root.copyWith(description: value);

  static AdjustmentType _getType(Adjustment root) => root.type;

  static Adjustment _setType(Adjustment root, AdjustmentType value) =>
      root.copyWith(type: value);
}
