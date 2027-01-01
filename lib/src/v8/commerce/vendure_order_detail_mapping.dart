import 'package:zuraffa_core/runtime.dart';

import '../../domain/entities/types/adjustment_type.dart';
import '../../domain/entities/types/asset.dart';
import '../../domain/entities/types/asset_type.dart';
import '../../domain/entities/types/config_arg.dart';
import '../../domain/entities/types/configurable_operation.dart';
import '../../domain/entities/types/coordinate.dart';
import '../../domain/entities/types/currency_code.dart';
import '../../domain/entities/types/customer_group.dart';
import '../../domain/entities/types/customer_list.dart';
import '../../domain/entities/types/discount.dart';
import '../../domain/entities/types/facet.dart';
import '../../domain/entities/types/facet_value.dart';
import '../../domain/entities/types/facet_value_translation.dart';
import '../../domain/entities/types/fulfillment.dart';
import '../../domain/entities/types/fulfillment_line.dart';
import '../../domain/entities/types/history_entry.dart';
import '../../domain/entities/types/history_entry_list.dart';
import '../../domain/entities/types/history_entry_type.dart';
import '../../domain/entities/types/language_code.dart';
import '../../domain/entities/types/order.dart';
import '../../domain/entities/types/order_address.dart';
import '../../domain/entities/types/order_line.dart';
import '../../domain/entities/types/order_tax_summary.dart';
import '../../domain/entities/types/order_type.dart';
import '../../domain/entities/types/payment.dart';
import '../../domain/entities/types/product.dart';
import '../../domain/entities/types/product_option.dart';
import '../../domain/entities/types/product_option_group.dart';
import '../../domain/entities/types/product_option_translation.dart';
import '../../domain/entities/types/product_variant.dart';
import '../../domain/entities/types/product_variant_list.dart';
import '../../domain/entities/types/product_variant_translation.dart';
import '../../domain/entities/types/promotion.dart';
import '../../domain/entities/types/promotion_translation.dart';
import '../../domain/entities/types/refund.dart';
import '../../domain/entities/types/refund_line.dart';
import '../../domain/entities/types/shipping_line.dart';
import '../../domain/entities/types/shipping_method.dart';
import '../../domain/entities/types/shipping_method_translation.dart';
import '../../domain/entities/types/surcharge.dart';
import '../../domain/entities/types/tag.dart';
import '../../domain/entities/types/tax_category.dart';
import '../../domain/entities/types/tax_line.dart';
import '../../domain/entities/types/tax_rate.dart';
import '../../domain/entities/types/zone.dart';

part 'vendure_order_detail_mapping.elements.dart';
part 'vendure_order_detail_mapping.support.dart';

/// Maps the bounded `orderFragment` document (`vendure_commerce_documents.dart`)
/// onto the full-schema domain [Order].
///
/// The document selects a subset of the deep relations and recurses through
/// `OrderLine.order`, which the full `Order.fromWire` cannot decode (the
/// relation re-enters the order through `lines`). So this mapper reads the
/// selection field-for-field and fills every unselected non-nullable relation
/// with the repo's "not selected" convention: an empty value or a shell that
/// carries the principal key, never a recursive re-parse. A wire value of the
/// wrong type raises a boundary [AppFailure] naming the JSON pointer instead of
/// a cast error.
Order orderDetailFromWire(Map<String, Object?> raw, {required String path}) {
  final wire = _Wire(raw, path);
  final id = wire.string('id');
  // The order shell every back-reference (`OrderLine.order`) carries: the same
  // principal id, zero values, so the graph stays acyclic and identifiable.
  final orderShell = _orderShell(id);
  return Order.fromTrusted(
    active: wire.boolean('active'),
    billingAddress: _optionalAddress(wire, 'billingAddress'),
    code: wire.string('code'),
    couponCodes: wire.strings('couponCodes'),
    createdAt: wire.dateTime('createdAt'),
    currencyCode: wire.currencyCode('currencyCode'),
    customFields: null,
    customer: null,
    discounts: <Discount>[
      for (final rawDiscount in wire.objects('discounts'))
        _discountFromWire(
          _Wire(rawDiscount, '$path/discounts'),
          '$path/discounts',
        ),
    ],
    fulfillments: wire.optionalObjects(
      'fulfillments',
      (raw, childPath) =>
          _fulfillmentFromWire(_Wire(raw, childPath), childPath),
    ),
    history: _historyFromWire(
      _Wire(wire.object('history'), '$path/history'),
      '$path/history',
    ),
    id: id,
    lines: <OrderLine>[
      for (final rawLine in wire.objects('lines'))
        _orderLineFromWire(
          _Wire(rawLine, '$path/lines'),
          orderShell,
          '$path/lines',
        ),
    ],
    orderPlacedAt: wire.optionalDateTime('orderPlacedAt'),
    payments: wire.optionalObjects(
      'payments',
      (raw, childPath) => _paymentFromWire(_Wire(raw, childPath), childPath),
    ),
    promotions: <Promotion>[
      for (final rawPromotion in wire.objects('promotions'))
        _promotionFromWire(
          _Wire(rawPromotion, '$path/promotions'),
          '$path/promotions',
        ),
    ],
    shipping: wire.number('shipping'),
    shippingAddress: _optionalAddress(wire, 'shippingAddress'),
    shippingLines: <ShippingLine>[
      for (final rawLine in wire.objects('shippingLines'))
        _shippingLineFromWire(
          _Wire(rawLine, '$path/shippingLines'),
          '$path/shippingLines',
        ),
    ],
    shippingWithTax: wire.number('shippingWithTax'),
    state: wire.string('state'),
    subTotal: wire.number('subTotal'),
    subTotalWithTax: wire.number('subTotalWithTax'),
    surcharges: <Surcharge>[
      for (final rawSurcharge in wire.objects('surcharges'))
        _surchargeFromWire(
          _Wire(rawSurcharge, '$path/surcharges'),
          '$path/surcharges',
        ),
    ],
    taxSummary: <OrderTaxSummary>[
      for (final rawSummary in wire.objects('taxSummary'))
        _orderTaxSummaryFromWire(
          _Wire(rawSummary, '$path/taxSummary'),
          '$path/taxSummary',
        ),
    ],
    total: wire.number('total'),
    totalQuantity: wire.integer('totalQuantity'),
    totalWithTax: wire.number('totalWithTax'),
    type: OrderType.fromWire(wire.string('type')),
    updatedAt: wire.dateTime('updatedAt'),
  );
}

/// One `OrderLine` of the document. `order` is the shell carrying the same id
/// (the fragment never re-enters the order through `lines`, so no recursion).
OrderLine _orderLineFromWire(_Wire wire, Order order, String path) =>
    OrderLine.fromTrusted(
      createdAt: wire.dateTime('createdAt'),
      discountedLinePrice: wire.number('discountedLinePrice'),
      discountedLinePriceWithTax: wire.number('discountedLinePriceWithTax'),
      discountedUnitPrice: wire.number('discountedUnitPrice'),
      discountedUnitPriceWithTax: wire.number('discountedUnitPriceWithTax'),
      discounts: <Discount>[
        for (final rawDiscount in wire.objects('discounts'))
          _discountFromWire(
            _Wire(rawDiscount, '$path/discounts'),
            '$path/discounts',
          ),
      ],
      featuredAsset: _optionalAsset(wire, 'featuredAsset'),
      fulfillmentLines: wire.optionalObjects(
        'fulfillmentLines',
        (raw, childPath) =>
            _fulfillmentLineFromOrderLine(_Wire(raw, childPath), childPath),
      ),
      id: wire.string('id'),
      linePrice: wire.number('linePrice'),
      linePriceWithTax: wire.number('linePriceWithTax'),
      lineTax: wire.number('lineTax'),
      order: order,
      orderPlacedQuantity: wire.integer('orderPlacedQuantity'),
      productVariant: _productVariantFromWire(
        _Wire(wire.object('productVariant'), '$path/productVariant'),
        '$path/productVariant',
      ),
      proratedLinePrice: wire.number('proratedLinePrice'),
      proratedLinePriceWithTax: wire.number('proratedLinePriceWithTax'),
      proratedUnitPrice: wire.number('proratedUnitPrice'),
      proratedUnitPriceWithTax: wire.number('proratedUnitPriceWithTax'),
      quantity: wire.integer('quantity'),
      taxLines: <TaxLine>[
        for (final rawTaxLine in wire.objects('taxLines'))
          _taxLineFromWire(
            _Wire(rawTaxLine, '$path/taxLines'),
            '$path/taxLines',
          ),
      ],
      taxRate: wire.number('taxRate'),
      unitPrice: wire.number('unitPrice'),
      unitPriceChangeSinceAdded: wire.number('unitPriceChangeSinceAdded'),
      unitPriceWithTax: wire.number('unitPriceWithTax'),
      unitPriceWithTaxChangeSinceAdded: wire.number(
        'unitPriceWithTaxChangeSinceAdded',
      ),
      updatedAt: wire.dateTime('updatedAt'),
    );

/// A `FulfillmentLine` on an `OrderLine`: the parent `Fulfillment` is a shell
/// carrying only the selected `state`/`method`/`trackingCode` (plus zero
/// values), and the `orderLine` is a shell carrying the line id.
FulfillmentLine _fulfillmentLineFromOrderLine(_Wire wire, String path) {
  final fulfillment = _Wire(wire.object('fulfillment'), '$path/fulfillment');
  return FulfillmentLine.fromTrusted(
    fulfillment: _fulfillmentShell(
      id: '',
      state: fulfillment.string('state'),
      method: fulfillment.string('method'),
      trackingCode: fulfillment.optionalString('trackingCode'),
      lines: const [],
      createdAt: _epoch,
      updatedAt: _epoch,
    ),
    fulfillmentId: wire.string('fulfillmentId'),
    orderLine: _orderLineShell(wire.string('orderLineId')),
    orderLineId: wire.string('orderLineId'),
    quantity: wire.integer('quantity'),
  );
}

/// A `FulfillmentLine` inside a `Fulfillment.lines` selection (only
/// `fulfillmentId`/`orderLineId`/`quantity`): the parent fulfillment is the
/// shell being built and the order line is a shell carrying its id.
FulfillmentLine _fulfillmentLineInFulfillment(
  _Wire wire,
  Fulfillment parent,
  String path,
) => FulfillmentLine.fromTrusted(
  fulfillment: parent,
  fulfillmentId: wire.string('fulfillmentId'),
  orderLine: _orderLineShell(wire.string('orderLineId')),
  orderLineId: wire.string('orderLineId'),
  quantity: wire.integer('quantity'),
);

/// One `Fulfillment` of the document. `createdAt`/`updatedAt` are not selected
/// by the fragment, so they take the epoch "not selected" value. The lines'
/// back-reference points at a shell carrying the same identity (the issue's
/// "parent Fulfillment shell/instance"), keeping the graph acyclic.
Fulfillment _fulfillmentFromWire(_Wire wire, String path) {
  final id = wire.string('id');
  final state = wire.string('state');
  final method = wire.string('method');
  final trackingCode = wire.optionalString('trackingCode');
  final parent = _fulfillmentShell(
    id: id,
    state: state,
    method: method,
    trackingCode: trackingCode,
    lines: const [],
    createdAt: _epoch,
    updatedAt: _epoch,
  );
  return Fulfillment.fromTrusted(
    createdAt: _epoch,
    id: id,
    lines: <FulfillmentLine>[
      for (final rawLine in wire.objects('lines'))
        _fulfillmentLineInFulfillment(
          _Wire(rawLine, '$path/lines'),
          parent,
          '$path/lines',
        ),
    ],
    method: method,
    state: state,
    trackingCode: trackingCode,
    updatedAt: _epoch,
  );
}

/// A [Fulfillment] shell carrying the selected `state`/`method`/`trackingCode`
/// (and an optional id); every other field is a zero value.
Fulfillment _fulfillmentShell({
  required String id,
  required String state,
  required String method,
  required String? trackingCode,
  required List<FulfillmentLine> lines,
  required DateTime createdAt,
  required DateTime updatedAt,
}) => Fulfillment.fromTrusted(
  createdAt: createdAt,
  id: id,
  lines: lines,
  method: method,
  state: state,
  trackingCode: trackingCode,
  updatedAt: updatedAt,
);

/// A minimal `OrderLine` shell carrying [id]; every other field is zero and
/// its `order` back-reference is an empty-order shell, so the shell never
/// recurses.
OrderLine _orderLineShell(String id) => OrderLine.fromTrusted(
  createdAt: _epoch,
  discountedLinePrice: 0,
  discountedLinePriceWithTax: 0,
  discountedUnitPrice: 0,
  discountedUnitPriceWithTax: 0,
  discounts: const [],
  featuredAsset: null,
  fulfillmentLines: null,
  id: id,
  linePrice: 0,
  linePriceWithTax: 0,
  lineTax: 0,
  order: _orderShell(''),
  orderPlacedQuantity: 0,
  productVariant: _productVariantShell(''),
  proratedLinePrice: 0,
  proratedLinePriceWithTax: 0,
  proratedUnitPrice: 0,
  proratedUnitPriceWithTax: 0,
  quantity: 0,
  taxLines: const [],
  taxRate: 0,
  unitPrice: 0,
  unitPriceChangeSinceAdded: 0,
  unitPriceWithTax: 0,
  unitPriceWithTaxChangeSinceAdded: 0,
  updatedAt: _epoch,
);

/// One `Refund` of the document. Its lines reference the refund through a shell
/// carrying the same id, so the `RefundLine.refund` back-reference does not
/// recurse.
Refund _refundFromWire(_Wire wire, String path) {
  final id = wire.string('id');
  final createdAt = wire.dateTime('createdAt');
  final updatedAt = wire.dateTime('updatedAt');
  final parent = _refundShell(
    id: id,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
  return Refund.fromTrusted(
    adjustment: wire.number('adjustment'),
    createdAt: createdAt,
    id: id,
    items: wire.number('items'),
    lines: <RefundLine>[
      for (final rawLine in wire.objects('lines'))
        _refundLineInRefund(
          _Wire(rawLine, '$path/lines'),
          parent,
          '$path/lines',
        ),
    ],
    metadata: wire.optionalJson('metadata'),
    method: wire.optionalString('method'),
    paymentId: wire.string('paymentId'),
    reason: wire.optionalString('reason'),
    shipping: wire.number('shipping'),
    state: wire.string('state'),
    total: wire.number('total'),
    transactionId: wire.optionalString('transactionId'),
    updatedAt: updatedAt,
  );
}

/// A [Refund] shell carrying the id and dates a back-reference needs.
Refund _refundShell({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
}) => Refund.fromTrusted(
  adjustment: 0,
  createdAt: createdAt,
  id: id,
  items: 0,
  lines: const [],
  metadata: null,
  method: null,
  paymentId: '',
  reason: null,
  shipping: 0,
  state: '',
  total: 0,
  transactionId: null,
  updatedAt: updatedAt,
);

/// A `RefundLine` inside a `Refund.lines` selection (`orderLineId`/`quantity`/
/// `refundId` only): the order line is a shell carrying its id and the refund
/// is the parent shell.
RefundLine _refundLineInRefund(_Wire wire, Refund parent, String path) =>
    RefundLine.fromTrusted(
      orderLine: _orderLineShell(wire.string('orderLineId')),
      orderLineId: wire.string('orderLineId'),
      quantity: wire.integer('quantity'),
      refund: parent,
      refundId: wire.string('refundId'),
    );

/// One `Payment` of the document.
Payment _paymentFromWire(_Wire wire, String path) => Payment.fromTrusted(
  amount: wire.number('amount'),
  createdAt: wire.dateTime('createdAt'),
  errorMessage: wire.optionalString('errorMessage'),
  id: wire.string('id'),
  metadata: wire.optionalJson('metadata'),
  method: wire.string('method'),
  refunds: <Refund>[
    for (final rawRefund in wire.objects('refunds'))
      _refundFromWire(_Wire(rawRefund, '$path/refunds'), '$path/refunds'),
  ],
  state: wire.string('state'),
  transactionId: wire.optionalString('transactionId'),
  updatedAt: wire.dateTime('updatedAt'),
);

/// One `Surcharge` of the document. `createdAt`/`updatedAt` are not selected
/// by the fragment, so they take the epoch "not selected" value.
Surcharge _surchargeFromWire(_Wire wire, String path) => Surcharge.fromTrusted(
  createdAt: _epoch,
  description: wire.string('description'),
  id: wire.string('id'),
  price: wire.number('price'),
  priceWithTax: wire.number('priceWithTax'),
  sku: wire.optionalString('sku'),
  taxLines: <TaxLine>[
    for (final rawTaxLine in wire.objects('taxLines'))
      _taxLineFromWire(_Wire(rawTaxLine, '$path/taxLines'), '$path/taxLines'),
  ],
  taxRate: wire.number('taxRate'),
  updatedAt: _epoch,
);

/// One `Discount` of the document (the fragment selects the full scalar shape).
Discount _discountFromWire(_Wire wire, String path) => Discount.fromTrusted(
  adjustmentSource: wire.string('adjustmentSource'),
  amount: wire.number('amount'),
  amountWithTax: wire.number('amountWithTax'),
  description: wire.string('description'),
  type: AdjustmentType.fromWire(wire.string('type')),
);

/// One `ShippingLine` of the document.
ShippingLine _shippingLineFromWire(_Wire wire, String path) =>
    ShippingLine.fromTrusted(
      discountedPrice: wire.number('discountedPrice'),
      discountedPriceWithTax: wire.number('discountedPriceWithTax'),
      discounts: <Discount>[
        for (final rawDiscount in wire.objects('discounts'))
          _discountFromWire(
            _Wire(rawDiscount, '$path/discounts'),
            '$path/discounts',
          ),
      ],
      id: wire.string('id'),
      price: wire.number('price'),
      priceWithTax: wire.number('priceWithTax'),
      shippingMethod: _shippingMethodFromWire(
        _Wire(wire.object('shippingMethod'), '$path/shippingMethod'),
        '$path/shippingMethod',
      ),
    );

/// One `ShippingMethod` of the document; `checker`/`calculator` are
/// `ConfigurableOperation`s selected as `{code, args{name, value}}`.
ShippingMethod _shippingMethodFromWire(_Wire wire, String path) =>
    ShippingMethod.fromTrusted(
      calculator: _configurableOperationFromWire(
        _Wire(wire.object('calculator'), '$path/calculator'),
        '$path/calculator',
      ),
      checker: _configurableOperationFromWire(
        _Wire(wire.object('checker'), '$path/checker'),
        '$path/checker',
      ),
      code: wire.string('code'),
      createdAt: wire.dateTime('createdAt'),
      description: wire.string('description'),
      fulfillmentHandlerCode: wire.string('fulfillmentHandlerCode'),
      id: wire.string('id'),
      languageCode: LanguageCode.fromWire(wire.string('languageCode')),
      name: wire.string('name'),
      translations: <ShippingMethodTranslation>[
        for (final rawTranslation in wire.objects('translations'))
          _shippingMethodTranslationFromWire(
            _Wire(rawTranslation, '$path/translations'),
            '$path/translations',
          ),
      ],
      updatedAt: wire.dateTime('updatedAt'),
    );

ShippingMethodTranslation _shippingMethodTranslationFromWire(
  _Wire wire,
  String path,
) => ShippingMethodTranslation.fromTrusted(
  createdAt: wire.dateTime('createdAt'),
  description: wire.string('description'),
  id: wire.string('id'),
  languageCode: LanguageCode.fromWire(wire.string('languageCode')),
  name: wire.string('name'),
  updatedAt: wire.dateTime('updatedAt'),
);

/// One `Promotion` of the document; `conditions`/`actions` are
/// `ConfigurableOperation`s selected as `{code, args{name, value}}`.
Promotion _promotionFromWire(_Wire wire, String path) => Promotion.fromTrusted(
  actions: <ConfigurableOperation>[
    for (final rawAction in wire.objects('actions'))
      _configurableOperationFromWire(
        _Wire(rawAction, '$path/actions'),
        '$path/actions',
      ),
  ],
  conditions: <ConfigurableOperation>[
    for (final rawCondition in wire.objects('conditions'))
      _configurableOperationFromWire(
        _Wire(rawCondition, '$path/conditions'),
        '$path/conditions',
      ),
  ],
  couponCode: wire.optionalString('couponCode'),
  createdAt: wire.dateTime('createdAt'),
  description: wire.string('description'),
  enabled: wire.boolean('enabled'),
  endsAt: wire.optionalDateTime('endsAt'),
  id: wire.string('id'),
  name: wire.string('name'),
  perCustomerUsageLimit: wire.optionalInteger('perCustomerUsageLimit'),
  startsAt: wire.optionalDateTime('startsAt'),
  translations: <PromotionTranslation>[
    for (final rawTranslation in wire.objects('translations'))
      _promotionTranslationFromWire(
        _Wire(rawTranslation, '$path/translations'),
        '$path/translations',
      ),
  ],
  updatedAt: wire.dateTime('updatedAt'),
  usageLimit: wire.optionalInteger('usageLimit'),
);

PromotionTranslation _promotionTranslationFromWire(_Wire wire, String path) =>
    PromotionTranslation.fromTrusted(
      createdAt: wire.dateTime('createdAt'),
      description: wire.string('description'),
      id: wire.string('id'),
      languageCode: LanguageCode.fromWire(wire.string('languageCode')),
      name: wire.string('name'),
      updatedAt: wire.dateTime('updatedAt'),
    );

ConfigurableOperation _configurableOperationFromWire(_Wire wire, String path) =>
    ConfigurableOperation.fromTrusted(
      args: <ConfigArg>[
        for (final rawArg in wire.objects('args'))
          ConfigArg.fromTrusted(
            name: _Wire(rawArg, '$path/args').string('name'),
            value: _Wire(rawArg, '$path/args').string('value'),
          ),
      ],
      code: wire.string('code'),
    );

/// One `HistoryEntryList` of the document.
HistoryEntryList _historyFromWire(_Wire wire, String path) =>
    HistoryEntryList.fromTrusted(
      items: <HistoryEntry>[
        for (final rawEntry in wire.objects('items'))
          _historyEntryFromWire(_Wire(rawEntry, '$path/items'), '$path/items'),
      ],
      totalItems: wire.integer('totalItems'),
    );

HistoryEntry _historyEntryFromWire(_Wire wire, String path) =>
    HistoryEntry.fromTrusted(
      createdAt: wire.dateTime('createdAt'),
      data: wire.requiredJson('data'),
      id: wire.string('id'),
      type: HistoryEntryType.fromWire(wire.string('type')),
      updatedAt: wire.dateTime('updatedAt'),
    );

OrderTaxSummary _orderTaxSummaryFromWire(_Wire wire, String path) =>
    OrderTaxSummary.fromTrusted(
      description: wire.string('description'),
      taxBase: wire.number('taxBase'),
      taxRate: wire.number('taxRate'),
      taxTotal: wire.number('taxTotal'),
    );

TaxLine _taxLineFromWire(_Wire wire, String path) => TaxLine.fromTrusted(
  description: wire.string('description'),
  taxRate: wire.number('taxRate'),
);

/// An `Order` shell carrying [id] plus zero values (the back-reference target;
/// mirrors `vendure_order_mapping.dart`'s `_orderShell` with a parametric id).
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
