part of '../get_order_by_code_operation.dart';

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLines {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  $GetOrderByCodeDataOrderByCodeLinesProductVariant get productVariant;
  $GetOrderByCodeDataOrderByCodeLinesFeaturedAsset? get featuredAsset;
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
  List<$GetOrderByCodeDataOrderByCodeLinesDiscounts> get discounts;
  List<$GetOrderByCodeDataOrderByCodeLinesTaxLines> get taxLines;
  List<$GetOrderByCodeDataOrderByCodeLinesFulfillmentLines>?
  get fulfillmentLines;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariant {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  $GetOrderByCodeDataOrderByCodeLinesProductVariantProduct get product;
  $GetOrderByCodeDataOrderByCodeLinesProductVariantFeaturedAsset?
  get featuredAsset;
  List<$GetOrderByCodeDataOrderByCodeLinesProductVariantAssets> get assets;
  List<$GetOrderByCodeDataOrderByCodeLinesProductVariantFacetValues>
  get facetValues;
  List<$GetOrderByCodeDataOrderByCodeLinesProductVariantOptions> get options;
  String get productId;
  LanguageCode get languageCode;
  String get sku;
  String get name;
  double get price;
  CurrencyCode get currencyCode;
  double get priceWithTax;
  String get stockLevel;
  $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxRateApplied
  get taxRateApplied;
  $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxCategory get taxCategory;
  List<$GetOrderByCodeDataOrderByCodeLinesProductVariantTranslations>
  get translations;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantProduct {
  String get id;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantFeaturedAsset {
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
  $GetOrderByCodeDataOrderByCodeLinesProductVariantFeaturedAssetFocalPoint?
  get focalPoint;
  List<$GetOrderByCodeDataOrderByCodeLinesProductVariantFeaturedAssetTags>
  get tags;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantFeaturedAssetFocalPoint {
  double get x;
  double get y;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantFeaturedAssetTags {
  String get id;
  String get value;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantAssets {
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
  $GetOrderByCodeDataOrderByCodeLinesProductVariantAssetsFocalPoint?
  get focalPoint;
  List<$GetOrderByCodeDataOrderByCodeLinesProductVariantAssetsTags> get tags;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantAssetsFocalPoint {
  double get x;
  double get y;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantAssetsTags {
  String get id;
  String get value;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantFacetValues {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  LanguageCode get languageCode;
  $GetOrderByCodeDataOrderByCodeLinesProductVariantFacetValuesFacet get facet;
  String get facetId;
  String get name;
  String get code;
  List<$GetOrderByCodeDataOrderByCodeLinesProductVariantFacetValuesTranslations>
  get translations;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantFacetValuesFacet {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  LanguageCode get languageCode;
  String get code;
  String get name;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantFacetValuesTranslations {
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantOptions {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  LanguageCode get languageCode;
  String get code;
  String get name;
  String get groupId;
  $GetOrderByCodeDataOrderByCodeLinesProductVariantOptionsGroup get group;
  List<$GetOrderByCodeDataOrderByCodeLinesProductVariantOptionsTranslations>
  get translations;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantOptionsGroup {
  String get id;
  String get name;
  String get code;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantOptionsTranslations {
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxRateApplied {
  String get id;
  String get name;
  bool get enabled;
  double get value;
  $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxRateAppliedCategory
  get category;
  $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxRateAppliedZone get zone;
  $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxRateAppliedCustomerGroup?
  get customerGroup;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxRateAppliedCategory {
  String get id;
  String get name;
  bool get isDefault;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxRateAppliedZone {
  String get id;
  String get name;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxRateAppliedCustomerGroup {
  String get id;
  String get name;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantTaxCategory {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  String get name;
  bool get isDefault;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesProductVariantTranslations {
  DateTime get createdAt;
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesFeaturedAsset {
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
  $GetOrderByCodeDataOrderByCodeLinesFeaturedAssetFocalPoint? get focalPoint;
  List<$GetOrderByCodeDataOrderByCodeLinesFeaturedAssetTags> get tags;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesFeaturedAssetFocalPoint {
  double get x;
  double get y;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesFeaturedAssetTags {
  String get id;
  String get value;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesDiscounts {
  String get adjustmentSource;
  AdjustmentType get type;
  String get description;
  double get amount;
  double get amountWithTax;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesTaxLines {
  String get description;
  double get taxRate;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesFulfillmentLines {
  String get orderLineId;
  int get quantity;
  String get fulfillmentId;
  $GetOrderByCodeDataOrderByCodeLinesFulfillmentLinesFulfillment
  get fulfillment;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeLinesFulfillmentLinesFulfillment {
  String get state;
  String get method;
  String? get trackingCode;
}
