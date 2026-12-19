import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/types/collection.dart';
import '../../domain/entities/types/collection_breadcrumb.dart';
import '../../domain/entities/types/collection_translation.dart';
import '../../domain/entities/types/facet.dart';
import '../../domain/entities/types/facet_translation.dart';
import '../../domain/entities/types/language_code.dart';
import '../../domain/entities/types/product.dart';
import '../../domain/entities/types/product_variant_list.dart';

/// Maps the lean list selections in `vendure_commerce_documents.dart` onto the
/// full-schema domain entities.
///
/// A list document selects only what a list renders, so every relation it
/// does not select is mapped to its empty value: that says "not asked", never
/// "does not exist". The detail operations (`productById`, `productBySlug`,
/// `facet`, `activeOrder`, `orderByCode`) keep the deep fragments and decode
/// with the entity's own `fromWire`.

/// One ProductSummary selection as a domain [Product].
Product productSummaryFromWire(
  Map<String, Object?> raw, {
  required String path,
}) {
  final wire = _Wire(raw, path);
  final variantList = _Wire(
    wire.object('variantList'),
    '${wire.path}/variantList',
  );
  return Product.fromTrusted(
    assets: const [],
    collections: const [],
    createdAt: wire.dateTime('createdAt'),
    description: wire.string('description'),
    enabled: wire.boolean('enabled'),
    facetValues: const [],
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    optionGroups: const [],
    slug: wire.string('slug'),
    translations: const [],
    updatedAt: wire.dateTime('updatedAt'),
    variantList: ProductVariantList.fromTrusted(
      items: const [],
      totalItems: variantList.integer('totalItems'),
    ),
    variants: const [],
  );
}

/// One CollectionSummary selection as a domain [Collection].
Collection collectionSummaryFromWire(
  Map<String, Object?> raw, {
  required String path,
}) {
  final wire = _Wire(raw, path);
  return Collection.fromTrusted(
    assets: const [],
    breadcrumbs: <CollectionBreadcrumb>[
      for (final breadcrumb in wire.objects('breadcrumbs'))
        _Wire(breadcrumb, '${wire.path}/breadcrumbs').read(
          (breadcrumbWire) => CollectionBreadcrumb.fromTrusted(
            id: breadcrumbWire.string('id'),
            name: breadcrumbWire.string('name'),
            slug: breadcrumbWire.string('slug'),
          ),
        ),
    ],
    createdAt: wire.dateTime('createdAt'),
    description: wire.string('description'),
    filters: const [],
    id: wire.string('id'),
    languageCode: wire.optionalLanguageCode('languageCode'),
    name: wire.string('name'),
    parentId: wire.string('parentId'),
    position: wire.integer('position'),
    productVariants: ProductVariantList.fromTrusted(
      items: const [],
      totalItems: 0,
    ),
    slug: wire.string('slug'),
    translations: <CollectionTranslation>[
      for (final translation in wire.objects('translations'))
        _Wire(translation, '${wire.path}/translations').read(
          (translationWire) => CollectionTranslation.fromTrusted(
            createdAt: translationWire.dateTime('createdAt'),
            description: translationWire.string('description'),
            id: translationWire.string('id'),
            languageCode: translationWire.languageCode('languageCode'),
            name: translationWire.string('name'),
            slug: translationWire.string('slug'),
            updatedAt: translationWire.dateTime('updatedAt'),
          ),
        ),
    ],
    updatedAt: wire.dateTime('updatedAt'),
  );
}

/// One FacetSummary selection as a domain [Facet].
Facet facetSummaryFromWire(Map<String, Object?> raw, {required String path}) {
  final wire = _Wire(raw, path);
  return Facet.fromTrusted(
    code: wire.string('code'),
    createdAt: wire.dateTime('createdAt'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    translations: <FacetTranslation>[
      for (final translation in wire.objects('translations'))
        _Wire(translation, '${wire.path}/translations').read(
          (translationWire) => FacetTranslation.fromTrusted(
            createdAt: translationWire.dateTime('createdAt'),
            id: translationWire.string('id'),
            languageCode: translationWire.languageCode('languageCode'),
            name: translationWire.string('name'),
            updatedAt: translationWire.dateTime('updatedAt'),
          ),
        ),
    ],
    updatedAt: wire.dateTime('updatedAt'),
    values: const [],
  );
}

/// A JSON object under a list item, with typed field readers that raise a
/// boundary [AppFailure] naming the JSON pointer instead of a cast error.
final class _Wire {
  _Wire(this.map, this.path);

  final Map<String, Object?> map;
  final String path;

  T read<T>(T Function(_Wire wire) decode) => decode(this);

  Object? operator [](String key) => map[key];

  String string(String key) {
    final value = map[key];
    if (value is String) return value;
    throw _violation(key, 'String', value);
  }

  String? optionalString(String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is String) return value;
    throw _violation(key, 'String?', value);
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

  LanguageCode? optionalLanguageCode(String key) {
    final value = optionalString(key);
    return value == null ? null : _languageCode(value, '$path/$key');
  }

  Never _violation(String key, String expected, Object? actual) =>
      throw AppFailure.unexpected(
        message:
            'Boundary decode failed at $path/$key: expected $expected, '
            'got ${actual.runtimeType}',
        code: 'vendure.boundary',
      );

  static Never _languageCodeViolation(String raw, String path) =>
      throw AppFailure.unexpected(
        message: 'Boundary decode failed at $path: unknown LanguageCode "$raw"',
        code: 'vendure.boundary',
      );
}

LanguageCode _languageCode(String raw, String path) {
  try {
    return LanguageCode.fromWire(raw);
  } on ArgumentError {
    _Wire._languageCodeViolation(raw, path);
  }
}
