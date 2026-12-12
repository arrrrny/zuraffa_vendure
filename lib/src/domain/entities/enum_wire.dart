import 'enums/adjustment_type.dart';
import 'enums/asset_type.dart';
import 'enums/currency_code.dart';
import 'enums/deletion_result.dart';
import 'enums/error_code.dart';
import 'enums/history_entry_type.dart';
import 'enums/language_code.dart';
import 'enums/logical_operator.dart';
import 'enums/order_type.dart';
import 'enums/permission.dart';
import 'enums/sort_order.dart';

/// Decodes an enum from either its Vendure GraphQL wire value (`@JsonValue`,
/// e.g. `USD`) or its Dart name (`usd`).
///
/// zorphy 3 encodes enums by [Enum.name], while the Vendure schema and the
/// hand-written union codecs use the SCREAMING_SNAKE wire values. Accepting
/// both keeps a payload readable on either side of that mismatch until the
/// enum wire is unified (arrrrny/zorphy#1021).
E? lenientEnumDecodeNullable<E extends Enum>(
  Map<E, String> wireValues,
  Object? value,
) {
  if (value == null) return null;
  for (final entry in wireValues.entries) {
    if (entry.value == value || entry.key.name == value) return entry.key;
  }
  throw ArgumentError.value(
    value,
    'value',
    'not one of ${wireValues.values.join(', ')} or an enum name',
  );
}

/// Every enum a Vendure JSON field name can carry, gathered from the
/// generated zorphy boundary codecs (`ZorphyPatchWire.enumByName<T>`).
///
/// A field name alone is not a type: `type` is an `AdjustmentType`, an
/// `AssetType`, a `HistoryEntryType` or an `OrderType` depending on the
/// entity, so a field lists every enum any entity declares it with. The
/// normalizer never converts on the field name alone — the raw value must
/// also spell one of the listed enum's members, which is what keeps a plain
/// `String type` (`country`, `text`, …) or a free-form map untouched.
///
/// Kept in step with the generated codecs by
/// `test/entity_enum_wire_test.dart`, which fails when a generated enum field
/// is missing here.
final Map<String, List<Enum>> enumValuesByJsonKey = <String, List<Enum>>{
  'availableCurrencyCodes': CurrencyCode.values,
  'availableLanguageCodes': LanguageCode.values,
  'code': SortOrder.values,
  'createdAt': SortOrder.values,
  'currencyCode': CurrencyCode.values,
  'defaultCurrencyCode': CurrencyCode.values,
  'defaultLanguageCode': LanguageCode.values,
  'description': SortOrder.values,
  'emailAddress': SortOrder.values,
  'errorCode': ErrorCode.values,
  'facetId': SortOrder.values,
  'filterOperator': LogicalOperator.values,
  'firstName': SortOrder.values,
  'id': SortOrder.values,
  'languageCode': LanguageCode.values,
  'lastName': SortOrder.values,
  'name': SortOrder.values,
  'orderPlacedAt': SortOrder.values,
  'parentId': SortOrder.values,
  'permissions': Permission.values,
  'phoneNumber': SortOrder.values,
  'position': SortOrder.values,
  'price': SortOrder.values,
  'priceWithTax': SortOrder.values,
  'productId': SortOrder.values,
  'requiresPermission': Permission.values,
  'result': DeletionResult.values,
  'shipping': SortOrder.values,
  'shippingWithTax': SortOrder.values,
  'sku': SortOrder.values,
  'slug': SortOrder.values,
  'state': SortOrder.values,
  'stockLevel': SortOrder.values,
  'subTotal': SortOrder.values,
  'subTotalWithTax': SortOrder.values,
  'title': SortOrder.values,
  'total': SortOrder.values,
  'totalQuantity': SortOrder.values,
  'totalWithTax': SortOrder.values,
  'type': <Enum>[
    ...AdjustmentType.values,
    ...AssetType.values,
    ...HistoryEntryType.values,
    ...OrderType.values,
  ],
  'updatedAt': SortOrder.values,
};

/// JSON object keys whose children are arbitrary user data, not entity
/// fields: custom-field names, payment metadata, custom-field UI hints and
/// the adjustment payload. The walker never rewrites inside them.
const Set<String> _opaqueJsonKeys = {'customFields', 'metadata', 'ui', 'data'};

/// Rewrites Vendure enum wire values (`USD`, `Aggregate`, `CUSTOMER_REGISTERED`)
/// to their Dart enum names (`usd`, `aggregate`, `customerRegistered`) so the
/// zorphy entity decoders, which match [Enum.name] only, accept a live payload.
///
/// Only strings under a known enum field ([enumValuesByJsonKey]) whose value
/// spells a member of one of that field's enums are converted; every other
/// value is left exactly as it arrived. Values already in Dart form are
/// unchanged (the conversion is idempotent), and an ambiguous value matching
/// two different member names in different enums is left alone rather than
/// guessed. Free-form maps ([_opaqueJsonKeys]) are not traversed.
Object? normalizeEnumWireValues(Object? data) {
  if (data is Map) {
    final normalized = <String, dynamic>{};
    for (final entry in data.entries) {
      final key = '${entry.key}';
      normalized[key] = _opaqueJsonKeys.contains(key)
          ? entry.value
          : _normalizeField(key, entry.value);
    }
    return normalized;
  }
  if (data is List) {
    return data.map(normalizeEnumWireValues).toList();
  }
  return data;
}

Object? _normalizeField(String key, Object? value) {
  final candidates = enumValuesByJsonKey[key];
  if (candidates == null) return normalizeEnumWireValues(value);
  if (value is String) return _dartEnumName(candidates, value) ?? value;
  if (value is List) {
    return value
        .map(
          (element) => element is String
              ? _dartEnumName(candidates, element) ?? element
              : normalizeEnumWireValues(element),
        )
        .toList();
  }
  return normalizeEnumWireValues(value);
}

/// The Dart member name [value] spells in [candidates], or `null` when it
/// spells none or more than one distinct name.
String? _dartEnumName(List<Enum> candidates, String value) {
  final wanted = _enumKey(value);
  final matches = <String>{
    for (final candidate in candidates)
      if (_enumKey(candidate.name) == wanted) candidate.name,
  };
  return matches.length == 1 ? matches.single : null;
}

/// Case/separator-insensitive spelling of an enum value: `USD`, `usd` and
/// `de_AT`/`deAt` collapse onto the same key, as do `as` and the Dart name
/// `as_` (a trailing underscore is only how a keyword is escaped).
String _enumKey(String value) {
  final snake = value
      .replaceAllMapped(
        RegExp(r'([a-z0-9])([A-Z])'),
        (match) => '${match.group(1)}_${match.group(2)}',
      )
      .replaceAll(RegExp('[^A-Za-z0-9]+'), '_')
      .toUpperCase();
  return snake.replaceAll(RegExp(r'^_+|_+$'), '');
}
