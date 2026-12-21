import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/types/adjustment_type.dart';
import '../../domain/entities/types/asset.dart';
import '../../domain/entities/types/asset_type.dart';
import '../../domain/entities/types/config_arg.dart';
import '../../domain/entities/types/configurable_operation.dart';
import '../../domain/entities/types/currency_code.dart';
import '../../domain/entities/types/discount.dart';
import '../../domain/entities/types/history_entry_list.dart';
import '../../domain/entities/types/language_code.dart';
import '../../domain/entities/types/order.dart';
import '../../domain/entities/types/order_line.dart';
import '../../domain/entities/types/order_tax_summary.dart';
import '../../domain/entities/types/order_type.dart';
import '../../domain/entities/types/product.dart';
import '../../domain/entities/types/product_variant.dart';
import '../../domain/entities/types/product_variant_list.dart';
import '../../domain/entities/types/shipping_line.dart';
import '../../domain/entities/types/shipping_method.dart';
import '../../domain/entities/types/tax_category.dart';
import '../../domain/entities/types/tax_line.dart';
import '../../domain/entities/types/tax_rate.dart';
import '../../domain/entities/types/zone.dart';

/// Maps the bounded cart selections in `vendure_commerce_documents.dart` onto
/// the full-schema domain entities.
///
/// A cart mutation selects only what a cart renders, so every relation it
/// does not select is mapped to its empty value: that says "not asked", never
/// "does not exist". The detail operations (`activeOrder`, `orderByCode`,
/// `customerOrderHistory`) keep the deep fragments and decode with the
/// entity's own `fromWire`.

/// One CartOrder selection as a domain [Order].
Order cartOrderFromWire(Map<String, Object?> raw, {required String path}) {
  final wire = _Wire(raw, path);
  final id = wire.string('id');
  final orderShell = _orderShell(id);
  return Order.fromTrusted(
    active: wire.boolean('active'),
    code: wire.string('code'),
    couponCodes: wire.strings('couponCodes'),
    createdAt: wire.dateTime('createdAt'),
    currencyCode: wire.currencyCode('currencyCode'),
    discounts: <Discount>[
      for (final discount in wire.objects('discounts'))
        _discountFromWire(
          _Wire(discount, '${wire.path}/discounts'),
          '${wire.path}/discounts',
        ),
    ],
    history: _emptyHistory,
    id: id,
    lines: <OrderLine>[
      for (final line in wire.objects('lines'))
        _orderLineFromWire(_Wire(line, '${wire.path}/lines'), orderShell),
    ],
    promotions: const [],
    shipping: wire.number('shipping'),
    shippingLines: <ShippingLine>[
      for (final line in wire.objects('shippingLines'))
        _shippingLineFromWire(_Wire(line, '${wire.path}/shippingLines')),
    ],
    shippingWithTax: wire.number('shippingWithTax'),
    state: wire.string('state'),
    subTotal: wire.number('subTotal'),
    subTotalWithTax: wire.number('subTotalWithTax'),
    surcharges: const [],
    taxSummary: <OrderTaxSummary>[
      for (final summary in wire.objects('taxSummary'))
        _taxSummaryFromWire(_Wire(summary, '${wire.path}/taxSummary')),
    ],
    total: wire.number('total'),
    totalQuantity: wire.integer('totalQuantity'),
    totalWithTax: wire.number('totalWithTax'),
    type: OrderType.fromWire(wire.string('type')),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

OrderLine _orderLineFromWire(_Wire wire, Order order) => OrderLine.fromTrusted(
  createdAt: _epoch,
  discountedLinePrice: wire.number('discountedLinePrice'),
  discountedLinePriceWithTax: wire.number('discountedLinePriceWithTax'),
  discountedUnitPrice: wire.number('discountedUnitPrice'),
  discountedUnitPriceWithTax: wire.number('discountedUnitPriceWithTax'),
  discounts: <Discount>[
    for (final discount in wire.objects('discounts'))
      _discountFromWire(
        _Wire(discount, '${wire.path}/discounts'),
        '${wire.path}/discounts',
      ),
  ],
  id: wire.string('id'),
  linePrice: wire.number('linePrice'),
  linePriceWithTax: wire.number('linePriceWithTax'),
  lineTax: wire.number('lineTax'),
  // The cart selection never re-enters the order from a line: the full
  // `OrderLine.order` would recurse through `lines` forever. The shell carries
  // the same principal key so the back-reference still identifies the order.
  order: order,
  orderPlacedQuantity: wire.integer('orderPlacedQuantity'),
  productVariant: _productVariantFromWire(
    _Wire(wire.object('productVariant'), '${wire.path}/productVariant'),
  ),
  proratedLinePrice: wire.number('proratedLinePrice'),
  proratedLinePriceWithTax: wire.number('proratedLinePriceWithTax'),
  proratedUnitPrice: wire.number('proratedUnitPrice'),
  proratedUnitPriceWithTax: wire.number('proratedUnitPriceWithTax'),
  quantity: wire.integer('quantity'),
  taxLines: <TaxLine>[
    for (final line in wire.objects('taxLines'))
      _taxLineFromWire(_Wire(line, '${wire.path}/taxLines')),
  ],
  taxRate: wire.number('taxRate'),
  unitPrice: wire.number('unitPrice'),
  unitPriceChangeSinceAdded: 0,
  unitPriceWithTax: wire.number('unitPriceWithTax'),
  unitPriceWithTaxChangeSinceAdded: 0,
  updatedAt: _epoch,
);

Discount _discountFromWire(_Wire wire, String path) => Discount.fromTrusted(
  adjustmentSource: wire.string('adjustmentSource'),
  amount: wire.number('amount'),
  amountWithTax: wire.number('amountWithTax'),
  description: wire.string('description'),
  type: AdjustmentType.fromWire(wire.string('type')),
);

TaxLine _taxLineFromWire(_Wire wire) => TaxLine.fromTrusted(
  description: wire.string('description'),
  taxRate: wire.number('taxRate'),
);

OrderTaxSummary _taxSummaryFromWire(_Wire wire) => OrderTaxSummary.fromTrusted(
  description: wire.string('description'),
  taxBase: wire.number('taxBase'),
  taxRate: wire.number('taxRate'),
  taxTotal: wire.number('taxTotal'),
);

ShippingLine _shippingLineFromWire(_Wire wire) => ShippingLine.fromTrusted(
  discountedPrice: wire.number('discountedPrice'),
  discountedPriceWithTax: wire.number('discountedPriceWithTax'),
  discounts: <Discount>[
    for (final discount in wire.objects('discounts'))
      _discountFromWire(
        _Wire(discount, '${wire.path}/discounts'),
        '${wire.path}/discounts',
      ),
  ],
  id: wire.string('id'),
  price: wire.number('price'),
  priceWithTax: wire.number('priceWithTax'),
  shippingMethod: _shippingMethodFromWire(
    _Wire(wire.object('shippingMethod'), '${wire.path}/shippingMethod'),
  ),
);

ShippingMethod _shippingMethodFromWire(_Wire wire) =>
    ShippingMethod.fromTrusted(
      calculator: _configurableOperationShell,
      checker: _configurableOperationShell,
      code: wire.string('code'),
      createdAt: _epoch,
      description: '',
      fulfillmentHandlerCode: '',
      id: wire.string('id'),
      languageCode: LanguageCode.en,
      name: wire.string('name'),
      translations: const [],
      updatedAt: _epoch,
    );

ProductVariant _productVariantFromWire(_Wire wire) =>
    ProductVariant.fromTrusted(
      assets: const [],
      createdAt: _epoch,
      currencyCode: wire.currencyCode('currencyCode'),
      facetValues: const [],
      featuredAsset: wire.optionalObject('featuredAsset') == null
          ? null
          : _assetFromWire(
              _Wire(wire.object('featuredAsset'), '${wire.path}/featuredAsset'),
            ),
      id: wire.string('id'),
      languageCode: LanguageCode.en,
      name: wire.string('name'),
      options: const [],
      price: wire.number('price'),
      priceWithTax: wire.number('priceWithTax'),
      product: _productShell,
      productId: '',
      sku: wire.string('sku'),
      stockLevel: '',
      taxCategory: _taxCategoryShell,
      taxRateApplied: _taxRateShell,
      translations: const [],
      updatedAt: _epoch,
    );

Asset _assetFromWire(_Wire wire) => Asset.fromTrusted(
  createdAt: _epoch,
  fileSize: 0,
  height: 0,
  id: wire.string('id'),
  mimeType: 'image/*',
  name: '',
  preview: wire.string('preview'),
  source: '',
  tags: const [],
  type: AssetType.IMAGE,
  updatedAt: _epoch,
  width: 0,
);

Order _orderShell(String id) => Order.fromTrusted(
  active: false,
  code: '',
  couponCodes: const [],
  createdAt: _epoch,
  currencyCode: CurrencyCode.USD,
  discounts: const [],
  history: _emptyHistory,
  id: id,
  lines: const [],
  promotions: const [],
  shipping: 0,
  shippingLines: const [],
  shippingWithTax: 0,
  state: '',
  subTotal: 0,
  subTotalWithTax: 0,
  surcharges: const [],
  taxSummary: const [],
  total: 0,
  totalQuantity: 0,
  totalWithTax: 0,
  type: OrderType.Regular,
  updatedAt: _epoch,
);

final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

final HistoryEntryList _emptyHistory = HistoryEntryList.fromTrusted(
  items: const [],
  totalItems: 0,
);

final ConfigurableOperation _configurableOperationShell =
    ConfigurableOperation.fromTrusted(args: const <ConfigArg>[], code: '');

final TaxCategory _taxCategoryShell = TaxCategory.fromTrusted(
  createdAt: _epoch,
  id: '',
  isDefault: false,
  name: '',
  updatedAt: _epoch,
);

final Zone _zoneShell = Zone.fromTrusted(
  createdAt: _epoch,
  id: '',
  members: const [],
  name: '',
  updatedAt: _epoch,
);

final TaxRate _taxRateShell = TaxRate.fromTrusted(
  category: _taxCategoryShell,
  createdAt: _epoch,
  enabled: false,
  id: '',
  name: '',
  updatedAt: _epoch,
  value: 0,
  zone: _zoneShell,
);

final Product _productShell = Product.fromTrusted(
  assets: const [],
  collections: const [],
  createdAt: _epoch,
  description: '',
  enabled: false,
  facetValues: const [],
  id: '',
  languageCode: LanguageCode.en,
  name: '',
  optionGroups: const [],
  slug: '',
  translations: const [],
  updatedAt: _epoch,
  variantList: ProductVariantList.fromTrusted(items: const [], totalItems: 0),
  variants: const [],
);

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

  int integer(String key) {
    final value = map[key];
    if (value is int) return value;
    if (value is num && value == value.truncateToDouble()) return value.toInt();
    throw _violation(key, 'int', value);
  }

  double number(String key) {
    final value = map[key];
    if (value is num) return value.toDouble();
    throw _violation(key, 'num', value);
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

  CurrencyCode currencyCode(String key) {
    final raw = string(key);
    for (final code in CurrencyCode.values) {
      if (code.wire == raw) return code;
    }
    throw _violation(key, 'CurrencyCode', raw);
  }

  Never _violation(String key, String expected, Object? actual) =>
      throw AppFailure.unexpected(
        message:
            'Boundary decode failed at $path/$key: expected $expected, '
            'got ${actual.runtimeType}',
        code: 'vendure.boundary',
      );
}
