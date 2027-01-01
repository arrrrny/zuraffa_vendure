// Maps the deep catalog document selections onto the full-schema domain
// entities.
//
// `getProductById`, `getProductBySlug` and `getFacet` return documents that
// select only the relations each detail renders, while the domain entities
// carry every relation as non-nullable. Decoding those wires straight through
// the generated `fromWire` boundary fails on the first unselected non-nullable
// field (`/collections`, `/variants[0]/taxRateApplied`, ...). This mapper
// reads exactly what the document selects and fills every unselected
// non-nullable relation with its documented shell, so a detail read returns
// `Ok` on the real selection: an unselected relation says "not asked", never
// "does not exist".
//
// The `_Wire` helper is modeled on the one in `vendure_catalog_mapping.dart`.
import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/types/asset.dart';
import '../../domain/entities/types/asset_type.dart';
import '../../domain/entities/types/collection.dart';
import '../../domain/entities/types/coordinate.dart';
import '../../domain/entities/types/currency_code.dart';
import '../../domain/entities/types/facet.dart';
import '../../domain/entities/types/facet_translation.dart';
import '../../domain/entities/types/facet_value.dart';
import '../../domain/entities/types/facet_value_list.dart';
import '../../domain/entities/types/facet_value_translation.dart';
import '../../domain/entities/types/language_code.dart';
import '../../domain/entities/types/product.dart';
import '../../domain/entities/types/product_option.dart';
import '../../domain/entities/types/product_option_group.dart';
import '../../domain/entities/types/product_option_group_translation.dart';
import '../../domain/entities/types/product_option_translation.dart';
import '../../domain/entities/types/product_translation.dart';
import '../../domain/entities/types/product_variant.dart';
import '../../domain/entities/types/product_variant_list.dart';
import '../../domain/entities/types/product_variant_translation.dart';
import '../../domain/entities/types/tax_category.dart';
import '../../domain/entities/types/tax_rate.dart';
import '../../domain/entities/types/tag.dart';
import '../../domain/entities/types/zone.dart';

/// The epoch every "not selected" timestamp uses, matching
/// `vendure_order_mapping.dart`.
final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

/// Maps a `getProductById` / `getProductBySlug` `Product` selection onto a
/// full [Product]. Every field the `productFragment` selects is mapped
/// field-for-field; `collections` (not selected) is empty and the partial
/// relations inside variants/options/values become shells.
Product productDetailFromWire(
  Map<String, Object?> raw, {
  required String path,
}) {
  final wire = _Wire(raw, path);
  final variantList = _Wire(wire.object('variantList'), '$path/variantList');
  return Product.fromTrusted(
    assets: [
      for (final asset in wire.objects('assets'))
        _assetFromWire(asset, '$path/assets'),
    ],
    collections: const <Collection>[],
    createdAt: wire.dateTime('createdAt'),
    description: wire.string('description'),
    enabled: wire.boolean('enabled'),
    facetValues: [
      for (final facetValue in wire.objects('facetValues'))
        _facetValueFromWire(facetValue, '$path/facetValues'),
    ],
    featuredAsset: _optionalAsset(wire, 'featuredAsset', path),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    optionGroups: [
      for (final group in wire.objects('optionGroups'))
        _productOptionGroupFromWire(group, '$path/optionGroups'),
    ],
    slug: wire.string('slug'),
    translations: [
      for (final translation in wire.objects('translations'))
        _productTranslationFromWire(translation, '$path/translations'),
    ],
    updatedAt: wire.dateTime('updatedAt'),
    variantList: ProductVariantList.fromTrusted(
      items: [
        for (final variant in variantList.objects('items'))
          _productVariantFromWire(variant, '$path/variantList/items'),
      ],
      totalItems: variantList.integer('totalItems'),
    ),
    variants: [
      for (final variant in wire.objects('variants'))
        _productVariantFromWire(variant, '$path/variants'),
    ],
  );
}

/// Maps a `getFacet` `Facet` selection onto a full [Facet]. Every field the
/// `facetFragment` selects is mapped field-for-field; the partial `facet`
/// object inside each [FacetValue] carries its selected fields and no
/// values/translations/valueList.
Facet facetDetailFromWire(Map<String, Object?> raw, {required String path}) {
  final wire = _Wire(raw, path);
  final valueList = wire.optionalObject('valueList');
  return Facet.fromTrusted(
    code: wire.string('code'),
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    translations: [
      for (final translation in wire.objects('translations'))
        _facetTranslationFromWire(translation, '$path/translations'),
    ],
    updatedAt: wire.dateTime('updatedAt'),
    values: [
      for (final facetValue in wire.objects('values'))
        _facetValueFromWire(facetValue, '$path/values'),
    ],
    valueList: valueList == null
        ? null
        : FacetValueList.fromTrusted(
            items: [
              for (final facetValue in _Wire(
                valueList,
                '$path/valueList/items',
              ).objects('items'))
                _facetValueFromWire(facetValue, '$path/valueList/items'),
            ],
            totalItems: _Wire(
              valueList,
              '$path/valueList',
            ).integer('totalItems'),
          ),
  );
}

/// A ProductVariant as the `productVariantFragment` selects it. `product`
/// arrives as a bare `{ id }` and `taxRateApplied` is not selected at all, so
/// both become shells.
ProductVariant _productVariantFromWire(Map<String, Object?> raw, String path) {
  final wire = _Wire(raw, path);
  final productWire = _Wire(wire.object('product'), '$path/product');
  return ProductVariant.fromTrusted(
    assets: [
      for (final asset in wire.objects('assets'))
        _assetFromWire(asset, '$path/assets'),
    ],
    createdAt: wire.dateTime('createdAt'),
    currencyCode: _currencyCode(
      wire.string('currencyCode'),
      '$path/currencyCode',
    ),
    facetValues: [
      for (final facetValue in wire.objects('facetValues'))
        _facetValueFromWire(facetValue, '$path/facetValues'),
    ],
    featuredAsset: _optionalAsset(wire, 'featuredAsset', path),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    options: [
      for (final option in wire.objects('options'))
        _productOptionFromWire(option, '$path/options'),
    ],
    price: wire.number('price'),
    priceWithTax: wire.number('priceWithTax'),
    product: _productShell(productWire.string('id')),
    productId: wire.string('productId'),
    sku: wire.string('sku'),
    stockLevel: wire.string('stockLevel'),
    taxCategory: _taxCategoryFromWire(
      wire.object('taxCategory'),
      '$path/taxCategory',
    ),
    taxRateApplied: _taxRateShell(),
    translations: [
      for (final translation in wire.objects('translations'))
        _productVariantTranslationFromWire(translation, '$path/translations'),
    ],
    updatedAt: wire.dateTime('updatedAt'),
  );
}

/// A ProductOption as the `productOptionFragment` selects it. `group` arrives
/// as a bare `{ id name code }` and becomes an empty shell.
ProductOption _productOptionFromWire(Map<String, Object?> raw, String path) {
  final wire = _Wire(raw, path);
  final groupWire = _Wire(wire.object('group'), '$path/group');
  return ProductOption.fromTrusted(
    code: wire.string('code'),
    createdAt: wire.dateTime('createdAt'),
    groupId: wire.string('groupId'),
    group: _productOptionGroupShell(
      groupWire.string('id'),
      groupWire.string('name'),
      groupWire.string('code'),
    ),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    translations: [
      for (final translation in wire.objects('translations'))
        _productOptionTranslationFromWire(translation, '$path/translations'),
    ],
    updatedAt: wire.dateTime('updatedAt'),
  );
}

/// A ProductOptionGroup as the `productOptionGroupFragment` selects it.
ProductOptionGroup _productOptionGroupFromWire(
  Map<String, Object?> raw,
  String path,
) {
  final wire = _Wire(raw, path);
  return ProductOptionGroup.fromTrusted(
    code: wire.string('code'),
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    options: [
      for (final option in wire.objects('options'))
        _productOptionFromWire(option, '$path/options'),
    ],
    translations: [
      for (final translation in wire.objects('translations'))
        _productOptionGroupTranslationFromWire(
          translation,
          '$path/translations',
        ),
    ],
    updatedAt: wire.dateTime('updatedAt'),
  );
}

/// A ProductOptionGroup shell for the partial `group` object a
/// ProductOption carries: the selected `id`/`name`/`code` with no options or
/// translations and epoch timestamps.
ProductOptionGroup _productOptionGroupShell(
  String id,
  String name,
  String code,
) => ProductOptionGroup.fromTrusted(
  code: code,
  createdAt: _epoch,
  id: id,
  languageCode: LanguageCode.en,
  name: name,
  options: const <ProductOption>[],
  translations: const <ProductOptionGroupTranslation>[],
  updatedAt: _epoch,
);

/// A TaxCategory as the `taxCategoryFragment` selects it (its full selection).
TaxCategory _taxCategoryFromWire(Map<String, Object?> raw, String path) {
  final wire = _Wire(raw, path);
  return TaxCategory.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    isDefault: wire.boolean('isDefault'),
    name: wire.string('name'),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

/// The TaxRate shell for `ProductVariant.taxRateApplied`, which no catalog
/// fragment selects: zero value, disabled, with empty category/zone shells.
TaxRate _taxRateShell() => TaxRate.fromTrusted(
  category: _taxCategoryShell(),
  createdAt: _epoch,
  enabled: false,
  id: '',
  name: '',
  updatedAt: _epoch,
  value: 0,
  zone: _zoneShell(),
);

TaxCategory _taxCategoryShell() => TaxCategory.fromTrusted(
  createdAt: _epoch,
  id: '',
  isDefault: false,
  name: '',
  updatedAt: _epoch,
);

Zone _zoneShell() => Zone.fromTrusted(
  createdAt: _epoch,
  id: '',
  members: const [],
  name: '',
  updatedAt: _epoch,
);

/// The Product shell for `ProductVariant.product` (fragment selects `{ id }`):
/// the selected id with zero values and empty relations.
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

/// A FacetValue as the `facetValueFragment` selects it. Its `facet` arrives as
/// a bare `{ id createdAt updatedAt languageCode code name }` and becomes a
/// Facet with no values/translations/valueList.
FacetValue _facetValueFromWire(Map<String, Object?> raw, String path) {
  final wire = _Wire(raw, path);
  final facetWire = _Wire(wire.object('facet'), '$path/facet');
  return FacetValue.fromTrusted(
    code: wire.string('code'),
    createdAt: wire.dateTime('createdAt'),
    facet: _facetFromPartial(
      id: facetWire.string('id'),
      createdAt: facetWire.dateTime('createdAt'),
      updatedAt: facetWire.dateTime('updatedAt'),
      languageCode: facetWire.languageCode('languageCode'),
      name: facetWire.string('name'),
    ),
    facetId: wire.string('facetId'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    translations: [
      for (final translation in wire.objects('translations'))
        _facetValueTranslationFromWire(translation, '$path/translations'),
    ],
    updatedAt: wire.dateTime('updatedAt'),
  );
}

/// A Facet carrying only the fields the `facetValueFragment` selects from its
/// nested `facet`, with no values/translations/valueList.
Facet _facetFromPartial({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required LanguageCode languageCode,
  required String name,
}) => Facet.fromTrusted(
  code: '',
  createdAt: createdAt,
  id: id,
  languageCode: languageCode,
  name: name,
  translations: const <FacetTranslation>[],
  updatedAt: updatedAt,
  valueList: null,
  values: const [],
);

/// An Asset as the `assetFragment` selects it.
Asset _assetFromWire(Map<String, Object?> raw, String path) {
  final wire = _Wire(raw, path);
  final focalPointWire = wire.optionalObject('focalPoint');
  return Asset.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    fileSize: wire.integer('fileSize'),
    focalPoint: focalPointWire == null
        ? null
        : _coordinateFromWire(focalPointWire, '$path/focalPoint'),
    height: wire.integer('height'),
    id: wire.string('id'),
    mimeType: wire.string('mimeType'),
    name: wire.string('name'),
    preview: wire.string('preview'),
    source: wire.string('source'),
    tags: [
      for (final tag in wire.objects('tags')) _tagFromWire(tag, '$path/tags'),
    ],
    type: _assetType(wire.string('type'), '$path/type'),
    updatedAt: wire.dateTime('updatedAt'),
    width: wire.integer('width'),
  );
}

/// A Coordinate from a `focalPoint { x y }` object.
Coordinate _coordinateFromWire(Map<String, Object?> raw, String path) {
  final wire = _Wire(raw, path);
  return Coordinate.fromTrusted(x: wire.number('x'), y: wire.number('y'));
}

Tag _tagFromWire(Map<String, Object?> raw, String path) {
  final wire = _Wire(raw, path);
  return Tag.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    updatedAt: wire.dateTime('updatedAt'),
    value: wire.string('value'),
  );
}

AssetType _assetType(String raw, String path) {
  try {
    return AssetType.fromWire(raw);
  } on ArgumentError {
    throw _boundary(path, 'AssetType', raw);
  }
}

CurrencyCode _currencyCode(String raw, String path) {
  try {
    return CurrencyCode.fromWire(raw);
  } on ArgumentError {
    throw _boundary(path, 'CurrencyCode', raw);
  }
}

ProductTranslation _productTranslationFromWire(
  Map<String, Object?> raw,
  String path,
) {
  final wire = _Wire(raw, path);
  return ProductTranslation.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    description: wire.string('description'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    slug: wire.string('slug'),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

FacetTranslation _facetTranslationFromWire(
  Map<String, Object?> raw,
  String path,
) {
  final wire = _Wire(raw, path);
  return FacetTranslation.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

ProductVariantTranslation _productVariantTranslationFromWire(
  Map<String, Object?> raw,
  String path,
) {
  final wire = _Wire(raw, path);
  return ProductVariantTranslation.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

ProductOptionTranslation _productOptionTranslationFromWire(
  Map<String, Object?> raw,
  String path,
) {
  final wire = _Wire(raw, path);
  return ProductOptionTranslation.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

ProductOptionGroupTranslation _productOptionGroupTranslationFromWire(
  Map<String, Object?> raw,
  String path,
) {
  final wire = _Wire(raw, path);
  return ProductOptionGroupTranslation.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

FacetValueTranslation _facetValueTranslationFromWire(
  Map<String, Object?> raw,
  String path,
) {
  final wire = _Wire(raw, path);
  return FacetValueTranslation.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

Asset? _optionalAsset(_Wire wire, String key, String path) {
  final object = wire.optionalObject(key);
  return object == null ? null : _assetFromWire(object, '$path/$key');
}

/// A JSON object under a selection, with typed field readers that raise a
/// boundary [AppFailure] naming the JSON pointer instead of a cast error.
final class _Wire {
  _Wire(this.map, this.path);

  final Map<String, Object?> map;
  final String path;

  String string(String key) {
    final value = map[key];
    if (value is String) return value;
    throw _violation(key, 'String', value);
  }

  double number(String key) {
    final value = map[key];
    if (value is num) return value.toDouble();
    throw _violation(key, 'double', value);
  }

  int integer(String key) {
    final value = map[key];
    if (value is int) return value;
    if (value is num && value == value.truncateToDouble()) return value.toInt();
    throw _violation(key, 'int', value);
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

  LanguageCode languageCode(String key) =>
      _languageCode(string(key), '$path/$key');

  Never _violation(String key, String expected, Object? actual) =>
      throw _boundary('$path/$key', expected, actual);
}

Never _boundary(String path, String expected, Object? actual) =>
    throw AppFailure.unexpected(
      message:
          'Boundary decode failed at $path: expected $expected, '
          'got ${actual.runtimeType}',
      code: 'vendure.boundary',
    );

LanguageCode _languageCode(String raw, String path) {
  try {
    return LanguageCode.fromWire(raw);
  } on ArgumentError {
    throw _boundary(path, 'LanguageCode', raw);
  }
}
