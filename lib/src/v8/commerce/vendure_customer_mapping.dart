import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/types/address.dart';
import '../../domain/entities/types/country.dart';
import '../../domain/entities/types/customer.dart';
import '../../domain/entities/types/language_code.dart';
import '../../domain/entities/types/order_list.dart';
import '../../domain/entities/types/region.dart';
import '../../domain/entities/types/region_translation.dart';

/// Maps the lean document selections in `vendure_commerce_documents.dart`
/// onto the full-schema domain entities.
///
/// The customer documents (`customerFragment`, `updateCustomerMutation`,
/// `createCustomerAddressMutation`, `updateCustomerAddressMutation`,
/// `countryFragment`) select only what a customer screen renders, so a
/// non-nullable relation the document does not select is mapped to its empty
/// value: that says "not selected", never "does not exist". The detail
/// operations keep the deep fragments and decode with the entity's own
/// `fromWire`; the list/reference operations here decode through these mappers.

DateTime get _epoch => DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

/// One Customer selection (`customerFragment` / `updateCustomerMutation`) as a
/// domain [Customer]. The fragment selects the identity scalars and leaves
/// `orders`, `addresses`, `user` and `customFields` out, so each is filled with
/// the repo's "not selected" shell: an empty [OrderList] for `orders`, null
/// relations otherwise. A wire value of the wrong type raises a boundary
/// [AppFailure] naming the JSON pointer instead of a cast error.
Customer customerFromWire(Map<String, Object?> raw, {required String path}) {
  final wire = _Wire(raw, path);
  return Customer.fromTrusted(
    createdAt: wire.dateTime('createdAt'),
    emailAddress: wire.string('emailAddress'),
    firstName: wire.string('firstName'),
    id: wire.string('id'),
    lastName: wire.string('lastName'),
    orders: OrderList.fromTrusted(items: const [], totalItems: 0),
    updatedAt: wire.dateTime('updatedAt'),
    addresses: null,
    customFields: null,
    phoneNumber: wire.optionalString('phoneNumber'),
    title: wire.optionalString('title'),
    user: null,
  );
}

/// One Country selection (`countryFragment`) as a domain [Country]. The
/// fragment selects `parent { id code }` only, so `parent` maps into a minimal
/// [Region] shell carrying the principal keys, and `translations` maps its
/// documented fields. A wire value of the wrong type raises a boundary
/// [AppFailure] naming the JSON pointer instead of a cast error.
Country countryFromWire(Map<String, Object?> raw, {required String path}) {
  final wire = _Wire(raw, path);
  final parentWire = wire.optionalObject('parent');
  final parentPath = '$path/parent';
  return Country.fromTrusted(
    code: wire.string('code'),
    createdAt: wire.dateTime('createdAt'),
    customFields: null,
    enabled: wire.boolean('enabled'),
    id: wire.string('id'),
    languageCode: wire.languageCode('languageCode'),
    name: wire.string('name'),
    parent: parentWire == null
        ? null
        : Region.fromTrusted(
            code: _Wire(parentWire, parentPath).string('code'),
            createdAt: _epoch,
            enabled: false,
            id: _Wire(parentWire, parentPath).string('id'),
            languageCode: LanguageCode.en,
            name: '',
            translations: const [],
            type: '',
            updatedAt: _epoch,
          ),
    parentId: wire.optionalString('parentId'),
    translations: <RegionTranslation>[
      for (final translationWire in wire.objects('translations'))
        _Wire(translationWire, '$path/translations').read(
          (translation) => RegionTranslation.fromTrusted(
            createdAt: translation.dateTime('createdAt'),
            id: translation.string('id'),
            languageCode: translation.languageCode('languageCode'),
            name: translation.string('name'),
            updatedAt: translation.dateTime('updatedAt'),
          ),
        ),
    ],
    type: wire.string('type'),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

/// One Address selection (`addressFragment`) as a domain [Address]. The
/// fragment embeds the full [countryFragment] under `country`, so the country
/// maps through [countryFromWire] with a nested pointer. A wire value of the
/// wrong type raises a boundary [AppFailure] naming the JSON pointer instead of
/// a cast error.
Address addressFromWire(Map<String, Object?> raw, {required String path}) {
  final wire = _Wire(raw, path);
  return Address.fromTrusted(
    city: wire.optionalString('city'),
    company: wire.optionalString('company'),
    country: countryFromWire(wire.object('country'), path: '$path/country'),
    createdAt: wire.dateTime('createdAt'),
    customFields: null,
    defaultBillingAddress: wire.optionalBoolean('defaultBillingAddress'),
    defaultShippingAddress: wire.optionalBoolean('defaultShippingAddress'),
    fullName: wire.optionalString('fullName'),
    id: wire.string('id'),
    phoneNumber: wire.optionalString('phoneNumber'),
    postalCode: wire.optionalString('postalCode'),
    province: wire.optionalString('province'),
    streetLine1: wire.string('streetLine1'),
    streetLine2: wire.optionalString('streetLine2'),
    updatedAt: wire.dateTime('updatedAt'),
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

  bool? optionalBoolean(String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is bool) return value;
    throw _violation(key, 'bool?', value);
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
