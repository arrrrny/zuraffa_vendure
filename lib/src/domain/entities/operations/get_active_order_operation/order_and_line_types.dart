part of '../get_active_order_operation.dart';

@ZorphyValue()
abstract class $GetActiveOrderData {
  $GetActiveOrderDataActiveOrder? get activeOrder;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrder {
  String get id;
  OrderType get type;
  DateTime? get orderPlacedAt;
  String get code;
  String get state;
  bool get active;
  DateTime get createdAt;
  DateTime get updatedAt;
  $GetActiveOrderDataActiveOrderShippingAddress? get shippingAddress;
  $GetActiveOrderDataActiveOrderBillingAddress? get billingAddress;
  List<$GetActiveOrderDataActiveOrderLines> get lines;
  List<$GetActiveOrderDataActiveOrderSurcharges> get surcharges;
  List<$GetActiveOrderDataActiveOrderDiscounts> get discounts;
  List<String> get couponCodes;
  List<$GetActiveOrderDataActiveOrderPromotions> get promotions;
  List<$GetActiveOrderDataActiveOrderPayments>? get payments;
  List<$GetActiveOrderDataActiveOrderFulfillments>? get fulfillments;
  $GetActiveOrderDataActiveOrderHistory get history;
  int get totalQuantity;
  double get subTotal;
  double get subTotalWithTax;
  CurrencyCode get currencyCode;
  List<$GetActiveOrderDataActiveOrderShippingLines> get shippingLines;
  double get shipping;
  double get shippingWithTax;
  double get total;
  double get totalWithTax;
  List<$GetActiveOrderDataActiveOrderTaxSummary> get taxSummary;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderShippingAddress {
  String? get fullName;
  String? get company;
  String? get streetLine1;
  String? get streetLine2;
  String? get city;
  String? get province;
  String? get postalCode;
  String? get country;
  String? get countryCode;
  String? get phoneNumber;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderBillingAddress {
  String? get fullName;
  String? get company;
  String? get streetLine1;
  String? get streetLine2;
  String? get city;
  String? get province;
  String? get postalCode;
  String? get country;
  String? get countryCode;
  String? get phoneNumber;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLines {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  $GetActiveOrderDataActiveOrderLinesProductVariant get productVariant;
  $GetActiveOrderDataActiveOrderLinesFeaturedAsset? get featuredAsset;
  double get unitPrice;
  double get unitPriceWithTax;
  double get unitPriceChangeSinceAdded;
  double get unitPriceWithTaxChangeSinceAdded;
  double get discountedUnitPrice;
  double get discountedUnitPriceWithTax;
  double get proratedUnitPrice;
  double get proratedUnitPriceWithTax;
  int get quantity;
  int get orderPlacedQuantity;
  double get taxRate;
  double get linePrice;
  double get linePriceWithTax;
  double get discountedLinePrice;
  double get discountedLinePriceWithTax;
  double get proratedLinePrice;
  double get proratedLinePriceWithTax;
  double get lineTax;
  List<$GetActiveOrderDataActiveOrderLinesDiscounts> get discounts;
  List<$GetActiveOrderDataActiveOrderLinesTaxLines> get taxLines;
  List<$GetActiveOrderDataActiveOrderLinesFulfillmentLines>?
  get fulfillmentLines;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariant {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  $GetActiveOrderDataActiveOrderLinesProductVariantProduct get product;
  $GetActiveOrderDataActiveOrderLinesProductVariantFeaturedAsset?
  get featuredAsset;
  List<$GetActiveOrderDataActiveOrderLinesProductVariantAssets> get assets;
  List<$GetActiveOrderDataActiveOrderLinesProductVariantFacetValues>
  get facetValues;
  List<$GetActiveOrderDataActiveOrderLinesProductVariantOptions> get options;
  String get productId;
  LanguageCode get languageCode;
  String get sku;
  String get name;
  double get price;
  CurrencyCode get currencyCode;
  double get priceWithTax;
  String get stockLevel;
  $GetActiveOrderDataActiveOrderLinesProductVariantTaxRateApplied
  get taxRateApplied;
  $GetActiveOrderDataActiveOrderLinesProductVariantTaxCategory get taxCategory;
  List<$GetActiveOrderDataActiveOrderLinesProductVariantTranslations>
  get translations;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantProduct {
  String get id;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantFeaturedAsset {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  String get name;
  AssetType get type;
  int get fileSize;
  String get mimeType;
  int get width;
  int get height;
  String get source;
  String get preview;
  $GetActiveOrderDataActiveOrderLinesProductVariantFeaturedAssetFocalPoint?
  get focalPoint;
  List<$GetActiveOrderDataActiveOrderLinesProductVariantFeaturedAssetTags>
  get tags;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantFeaturedAssetFocalPoint {
  double get x;
  double get y;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantFeaturedAssetTags {
  String get id;
  String get value;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantAssets {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  String get name;
  AssetType get type;
  int get fileSize;
  String get mimeType;
  int get width;
  int get height;
  String get source;
  String get preview;
  $GetActiveOrderDataActiveOrderLinesProductVariantAssetsFocalPoint?
  get focalPoint;
  List<$GetActiveOrderDataActiveOrderLinesProductVariantAssetsTags> get tags;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantAssetsFocalPoint {
  double get x;
  double get y;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantAssetsTags {
  String get id;
  String get value;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantFacetValues {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  LanguageCode get languageCode;
  $GetActiveOrderDataActiveOrderLinesProductVariantFacetValuesFacet get facet;
  String get facetId;
  String get name;
  String get code;
  List<$GetActiveOrderDataActiveOrderLinesProductVariantFacetValuesTranslations>
  get translations;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantFacetValuesFacet {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  LanguageCode get languageCode;
  String get code;
  String get name;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantFacetValuesTranslations {
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantOptions {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  LanguageCode get languageCode;
  String get code;
  String get name;
  String get groupId;
  $GetActiveOrderDataActiveOrderLinesProductVariantOptionsGroup get group;
  List<$GetActiveOrderDataActiveOrderLinesProductVariantOptionsTranslations>
  get translations;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantOptionsGroup {
  String get id;
  String get name;
  String get code;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantOptionsTranslations {
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantTaxRateApplied {
  String get id;
  String get name;
  bool get enabled;
  double get value;
  $GetActiveOrderDataActiveOrderLinesProductVariantTaxRateAppliedCategory
  get category;
  $GetActiveOrderDataActiveOrderLinesProductVariantTaxRateAppliedZone get zone;
  $GetActiveOrderDataActiveOrderLinesProductVariantTaxRateAppliedCustomerGroup?
  get customerGroup;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantTaxRateAppliedCategory {
  String get id;
  String get name;
  bool get isDefault;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantTaxRateAppliedZone {
  String get id;
  String get name;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantTaxRateAppliedCustomerGroup {
  String get id;
  String get name;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantTaxCategory {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  String get name;
  bool get isDefault;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesProductVariantTranslations {
  DateTime get createdAt;
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesFeaturedAsset {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  String get name;
  AssetType get type;
  int get fileSize;
  String get mimeType;
  int get width;
  int get height;
  String get source;
  String get preview;
  $GetActiveOrderDataActiveOrderLinesFeaturedAssetFocalPoint? get focalPoint;
  List<$GetActiveOrderDataActiveOrderLinesFeaturedAssetTags> get tags;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesFeaturedAssetFocalPoint {
  double get x;
  double get y;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesFeaturedAssetTags {
  String get id;
  String get value;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesDiscounts {
  String get adjustmentSource;
  AdjustmentType get type;
  String get description;
  double get amount;
  double get amountWithTax;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesTaxLines {
  String get description;
  double get taxRate;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesFulfillmentLines {
  String get orderLineId;
  int get quantity;
  String get fulfillmentId;
  $GetActiveOrderDataActiveOrderLinesFulfillmentLinesFulfillment
  get fulfillment;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderLinesFulfillmentLinesFulfillment {
  String get state;
  String get method;
  String? get trackingCode;
}
