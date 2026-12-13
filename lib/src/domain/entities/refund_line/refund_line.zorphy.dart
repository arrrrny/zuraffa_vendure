// dart format width=80
part of 'refund_line.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class RefundLine implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RefundLine.fromTrusted({
    required this.orderLineId,
    required this.quantity,
    required this.refundId,
  });

  final String orderLineId;

  final int quantity;

  final String refundId;

  static const RefundLineLenses lenses = RefundLineLenses();

  static const String orderLineIdPointer = '/orderLineId';

  static const String quantityPointer = '/quantity';

  static const String refundIdPointer = '/refundId';

  RefundLineCopyWith get copyWith => _RefundLineCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RefundLine &&
        this.orderLineId == other.orderLineId &&
        this.quantity == other.quantity &&
        this.refundId == other.refundId;
  }

  @override
  int get hashCode => Object.hashAll([orderLineId, quantity, refundId]);

  @override
  String toString() =>
      'RefundLine(orderLineId: ${orderLineId}, quantity: ${quantity}, refundId: ${refundId})';

  static ZorphyBoundaryResult<RefundLine> fromWire(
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
      return BoundaryErr<RefundLine>(
        targetType: 'RefundLine',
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
        if (!<String>{'orderLineId', 'quantity', 'refundId'}.contains(key)) {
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
    final Object? raw_orderLineId = rawMap['orderLineId'];
    final String? _orderLineId = _boundaryAs<String>(
      raw_orderLineId,
      orderLineIdPointer,
      violations,
    );
    final Object? raw_quantity = rawMap['quantity'];
    final int? _quantity = _boundaryAs<int>(
      raw_quantity,
      quantityPointer,
      violations,
    );
    final Object? raw_refundId = rawMap['refundId'];
    final String? _refundId = _boundaryAs<String>(
      raw_refundId,
      refundIdPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<RefundLine>(
        targetType: 'RefundLine',
        violations: violations,
      );
    }
    return BoundaryOk<RefundLine>(
      RefundLine.fromTrusted(
        orderLineId: _orderLineId!,
        quantity: _quantity!,
        refundId: _refundId!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RefundLine',
      );
    }
    final map = <String, Object?>{};
    map['orderLineId'] = this.orderLineId;
    map['quantity'] = this.quantity;
    map['refundId'] = this.refundId;
    return map;
  }

  static ZorphyBoundaryResult<RefundLine> fromJson(Map<String, dynamic> json) {
    return RefundLine.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RefundLine].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RefundLine, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      orderLineIdPointer => ZorphyLens<RefundLine, Object?>(
        path: orderLineIdPointer,
        get: (root) => root.orderLineId,
        set: (root, value) => root.copyWith(orderLineId: value as String),
      ),
      quantityPointer => ZorphyLens<RefundLine, Object?>(
        path: quantityPointer,
        get: (root) => root.quantity,
        set: (root, value) => root.copyWith(quantity: value as int),
      ),
      refundIdPointer => ZorphyLens<RefundLine, Object?>(
        path: refundIdPointer,
        get: (root) => root.refundId,
        set: (root, value) => root.copyWith(refundId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class RefundLineCopyWith {
  RefundLine call({String? orderLineId, int? quantity, String? refundId});
}

final class _RefundLineCopyWith implements RefundLineCopyWith {
  const _RefundLineCopyWith(this._value);

  final RefundLine _value;

  @override
  RefundLine call({Object? orderLineId, Object? quantity, Object? refundId}) {
    _value;
    return RefundLine.fromTrusted(
      orderLineId: orderLineId == null
          ? _value.orderLineId
          : orderLineId as String,
      quantity: quantity == null ? _value.quantity : quantity as int,
      refundId: refundId == null ? _value.refundId : refundId as String,
    );
  }
}

class RefundLineMockData {
  RefundLineMockData._();

  static RefundLine single({int seed = 0, int depth = 0}) {
    return RefundLine.fromTrusted(
      orderLineId: 'orderlineid-${seed}',
      quantity: seed % 97 + 555,
      refundId: 'refundid-${seed}',
    );
  }

  static RefundLine? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RefundLine> list({int count = 10}) {
    return List<RefundLine>.generate(count, (index) => single(seed: index));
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

/// Typed lenses over [RefundLine] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RefundLine.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RefundLineLenses {
  const RefundLineLenses();

  ZorphyLens<RefundLine, String> get orderLineId =>
      const ZorphyLens<RefundLine, String>(
        path: RefundLine.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static String _getOrderLineId(RefundLine root) => root.orderLineId;

  static RefundLine _setOrderLineId(RefundLine root, String value) =>
      root.copyWith(orderLineId: value);

  ZorphyLens<RefundLine, int> get quantity => const ZorphyLens<RefundLine, int>(
    path: RefundLine.quantityPointer,
    get: _getQuantity,
    set: _setQuantity,
  );

  static int _getQuantity(RefundLine root) => root.quantity;

  static RefundLine _setQuantity(RefundLine root, int value) =>
      root.copyWith(quantity: value);

  ZorphyLens<RefundLine, String> get refundId =>
      const ZorphyLens<RefundLine, String>(
        path: RefundLine.refundIdPointer,
        get: _getRefundId,
        set: _setRefundId,
      );

  static String _getRefundId(RefundLine root) => root.refundId;

  static RefundLine _setRefundId(RefundLine root, String value) =>
      root.copyWith(refundId: value);
}

/// Typed field descriptors over [RefundLine] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RefundLineFields.all`.
abstract final class RefundLineFields {
  static const ZorphyField<RefundLine, String> orderLineId =
      ZorphyField<RefundLine, String>(
        name: 'orderLineId',
        jsonKey: 'orderLineId',
        pointer: RefundLine.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static const ZorphyField<RefundLine, int> quantity =
      ZorphyField<RefundLine, int>(
        name: 'quantity',
        jsonKey: 'quantity',
        pointer: RefundLine.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static const ZorphyField<RefundLine, String> refundId =
      ZorphyField<RefundLine, String>(
        name: 'refundId',
        jsonKey: 'refundId',
        pointer: RefundLine.refundIdPointer,
        get: _getRefundId,
        set: _setRefundId,
      );

  static final List<ZorphyField<RefundLine, Object?>> all = List.unmodifiable([
    orderLineId.asObject,
    quantity.asObject,
    refundId.asObject,
  ]);

  static String _getOrderLineId(RefundLine root) => root.orderLineId;

  static RefundLine _setOrderLineId(RefundLine root, String value) =>
      root.copyWith(orderLineId: value);

  static int _getQuantity(RefundLine root) => root.quantity;

  static RefundLine _setQuantity(RefundLine root, int value) =>
      root.copyWith(quantity: value);

  static String _getRefundId(RefundLine root) => root.refundId;

  static RefundLine _setRefundId(RefundLine root, String value) =>
      root.copyWith(refundId: value);
}
