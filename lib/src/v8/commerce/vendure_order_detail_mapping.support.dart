part of 'vendure_order_detail_mapping.dart';

// Part of `vendure_order_detail_mapping.dart`: the `_Wire` JSON reader, the
// optional-field helpers, the shared entity shells and the epoch sentinel.
// Shares the main library's imports and private namespace (no imports here).

/// An optional `OrderAddress` under [key]: null when the wire value is null,
/// otherwise the decoded address (every scalar is nullable, so a null wire
/// value maps to a null field rather than a boundary failure).
OrderAddress? _optionalAddress(_Wire wire, String key) {
  final raw = wire.optionalObject(key);
  if (raw == null) return null;
  final address = _Wire(raw, '${wire.path}/$key');
  return OrderAddress.fromTrusted(
    city: address.optionalString('city'),
    company: address.optionalString('company'),
    country: address.optionalString('country'),
    countryCode: address.optionalString('countryCode'),
    fullName: address.optionalString('fullName'),
    phoneNumber: address.optionalString('phoneNumber'),
    postalCode: address.optionalString('postalCode'),
    province: address.optionalString('province'),
    streetLine1: address.optionalString('streetLine1'),
    streetLine2: address.optionalString('streetLine2'),
  );
}

/// An optional `Asset` under [key]: null when the wire value is null,
/// otherwise the decoded asset.
Asset? _optionalAsset(_Wire wire, String key) {
  final raw = wire.optionalObject(key);
  if (raw == null) return null;
  final path = '${wire.path}/$key';
  return _assetFromWire(_Wire(raw, path), path);
}

/// An optional `Coordinate` under [key] (`{x, y}`), or null.
Coordinate? _optionalCoordinate(_Wire wire, String key, String path) {
  final raw = wire.optionalObject(key);
  if (raw == null) return null;
  final coordinate = _Wire(raw, '$path/$key');
  return Coordinate.fromTrusted(
    x: coordinate.number('x'),
    y: coordinate.number('y'),
  );
}

/// A minimal zero `ProductVariant` shell (used for the nested order-line shell's
/// required `productVariant`).
ProductVariant _productVariantShell(String id) => ProductVariant.fromTrusted(
  assets: const [],
  createdAt: _epoch,
  currencyCode: CurrencyCode.USD,
  facetValues: const [],
  id: id,
  languageCode: LanguageCode.en,
  name: '',
  options: const [],
  price: 0,
  priceWithTax: 0,
  product: _productShell(''),
  productId: '',
  sku: '',
  stockLevel: '',
  taxCategory: _taxCategoryShell(),
  taxRateApplied: _taxRateShell,
  translations: const [],
  updatedAt: _epoch,
);

/// A `Product` shell carrying [id] plus zero values (the fragment selects only
/// `product { id }`).
Product _productShell(String id) => Product.fromTrusted(
  assets: const [],
  collections: const [],
  createdAt: _epoch,
  description: '',
  enabled: false,
  facetValues: const [],
  id: id,
  languageCode: LanguageCode.en,
  name: '',
  optionGroups: const [],
  slug: '',
  translations: const [],
  updatedAt: _epoch,
  variantList: ProductVariantList.fromTrusted(items: const [], totalItems: 0),
  variants: const [],
);

TaxCategory _taxCategoryShell({
  String id = '',
  String name = '',
  bool isDefault = false,
}) => TaxCategory.fromTrusted(
  createdAt: _epoch,
  id: id,
  isDefault: isDefault,
  name: name,
  updatedAt: _epoch,
);

Zone _zoneShell({String id = '', String name = ''}) => Zone.fromTrusted(
  createdAt: _epoch,
  id: id,
  members: const [],
  name: name,
  updatedAt: _epoch,
);

CustomerGroup _customerGroupShell({String id = '', String name = ''}) =>
    CustomerGroup.fromTrusted(
      createdAt: _epoch,
      customers: CustomerList.fromTrusted(items: const [], totalItems: 0),
      id: id,
      name: name,
      updatedAt: _epoch,
    );

final TaxRate _taxRateShell = TaxRate.fromTrusted(
  category: _taxCategoryShell(),
  createdAt: _epoch,
  enabled: false,
  id: '',
  name: '',
  updatedAt: _epoch,
  value: 0,
  zone: _zoneShell(),
);

final HistoryEntryList _emptyHistory = HistoryEntryList.fromTrusted(
  items: const [],
  totalItems: 0,
);

final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

/// A JSON object under a selection, with typed readers that raise a boundary
/// [AppFailure] naming the JSON pointer instead of a cast error. The
/// optional-reading variants mirror the entity's nullable fields.
final class _Wire {
  _Wire(this.map, this.path);

  final Map<String, Object?> map;
  final String path;

  String string(String key) {
    final value = map[key];
    if (value is String) return value;
    throw _violation(key, 'String', value);
  }

  int integer(String key) {
    final value = map[key];
    if (value is int) return value;
    if (value is num && value == value.truncateToDouble()) return value.toInt();
    throw _violation(key, 'int', value);
  }

  int? optionalInteger(String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is int) return value;
    if (value is num && value == value.truncateToDouble()) return value.toInt();
    throw _violation(key, 'int', value);
  }

  double number(String key) {
    final value = map[key];
    if (value is num) return value.toDouble();
    throw _violation(key, 'num', value);
  }

  CurrencyCode currencyCode(String key) {
    final raw = string(key);
    for (final code in CurrencyCode.values) {
      if (code.wire == raw) return code;
    }
    throw _violation(key, 'CurrencyCode', raw);
  }

  bool boolean(String key) {
    final value = map[key];
    if (value is bool) return value;
    throw _violation(key, 'bool', value);
  }

  DateTime dateTime(String key) {
    final value = map[key];
    if (value is DateTime) return value;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw _violation(key, 'DateTime', value);
  }

  DateTime? optionalDateTime(String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw _violation(key, 'DateTime', value);
  }

  String? optionalString(String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is String) return value;
    throw _violation(key, 'String', value);
  }

  Object? optionalJson(String key) => map[key];

  Object requiredJson(String key) {
    final value = map[key];
    if (value == null) throw _violation(key, 'JSON (non-null)', value);
    return value;
  }

  List<String> strings(String key) {
    final value = map[key];
    if (value is! List) throw _violation(key, 'List<String>', value);
    return <String>[
      for (final item in value)
        if (item is String)
          item
        else
          throw _violation(key, 'List<String>', item),
    ];
  }

  Map<String, Object?> object(String key) {
    final value = optionalObject(key);
    if (value == null) throw _violation(key, 'Map', value);
    return value;
  }

  Map<String, Object?>? optionalObject(String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is Map<String, Object?>) return value;
    if (value is Map) {
      return value.map((field, item) => MapEntry('$field', item));
    }
    throw _violation(key, 'Map', value);
  }

  List<Map<String, Object?>> objects(String key) {
    final value = map[key];
    if (value is! List) throw _violation(key, 'List', value);
    return <Map<String, Object?>>[
      for (final item in value)
        if (item is Map<String, Object?>)
          item
        else if (item is Map)
          item.map((field, entry) => MapEntry('$field', entry))
        else
          throw _violation(key, 'List<Map>', item),
    ];
  }

  /// Maps a nullable list field: null when the wire value is null, otherwise
  /// maps every element through [decode] against the element's JSON pointer.
  List<T>? optionalObjects<T>(
    String key,
    T Function(Map<String, Object?> raw, String childPath) decode,
  ) {
    final value = map[key];
    if (value == null) return null;
    if (value is! List) throw _violation(key, 'List', value);
    return <T>[
      for (var index = 0; index < value.length; index++)
        decode(_coerceMap(value[index]), '$path/$key[$index]'),
    ];
  }

  Map<String, Object?> _coerceMap(Object? item) {
    if (item is Map<String, Object?>) return item;
    if (item is Map) {
      return item.map((field, entry) => MapEntry('$field', entry));
    }
    throw _violation('item', 'Map', item);
  }

  Never _violation(String key, String expected, Object? actual) =>
      throw AppFailure.unexpected(
        message:
            'Boundary decode failed at $path/$key: expected $expected, '
            'got ${actual.runtimeType}',
        code: 'vendure.boundary',
      );
}
