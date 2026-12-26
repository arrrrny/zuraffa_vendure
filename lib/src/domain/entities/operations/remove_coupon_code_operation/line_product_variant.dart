// Part of remove_coupon_code_operation.dart (zuraffa_codegen output).
// Extracted into this sibling part to meet the 600-LOC ceiling; do not edit directly.
part of '../remove_coupon_code_operation.dart';

@ZorphyValue()
abstract class $RemoveCouponCodeVariables {
  String get couponCode;
}

@ZorphyValue()
abstract class $RemoveCouponCodeData {
  $RemoveCouponCodeDataRemoveCouponCode? get removeCouponCode;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCode {
  String get id;
  OrderType get type;
  DateTime? get orderPlacedAt;
  String get code;
  String get state;
  bool get active;
  DateTime get createdAt;
  DateTime get updatedAt;
  $RemoveCouponCodeDataRemoveCouponCodeShippingAddress? get shippingAddress;
  $RemoveCouponCodeDataRemoveCouponCodeBillingAddress? get billingAddress;
  List<$RemoveCouponCodeDataRemoveCouponCodeLines> get lines;
  List<$RemoveCouponCodeDataRemoveCouponCodeSurcharges> get surcharges;
  List<$RemoveCouponCodeDataRemoveCouponCodeDiscounts> get discounts;
  List<String> get couponCodes;
  List<$RemoveCouponCodeDataRemoveCouponCodePromotions> get promotions;
  List<$RemoveCouponCodeDataRemoveCouponCodePayments>? get payments;
  List<$RemoveCouponCodeDataRemoveCouponCodeFulfillments>? get fulfillments;
  $RemoveCouponCodeDataRemoveCouponCodeHistory get history;
  int get totalQuantity;
  double get subTotal;
  double get subTotalWithTax;
  CurrencyCode get currencyCode;
  List<$RemoveCouponCodeDataRemoveCouponCodeShippingLines> get shippingLines;
  double get shipping;
  double get shippingWithTax;
  double get total;
  double get totalWithTax;
  List<$RemoveCouponCodeDataRemoveCouponCodeTaxSummary> get taxSummary;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeShippingAddress {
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
abstract class $RemoveCouponCodeDataRemoveCouponCodeBillingAddress {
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
abstract class $RemoveCouponCodeDataRemoveCouponCodeLines {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariant get productVariant;
  $RemoveCouponCodeDataRemoveCouponCodeLinesFeaturedAsset? get featuredAsset;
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
  List<$RemoveCouponCodeDataRemoveCouponCodeLinesDiscounts> get discounts;
  List<$RemoveCouponCodeDataRemoveCouponCodeLinesTaxLines> get taxLines;
  List<$RemoveCouponCodeDataRemoveCouponCodeLinesFulfillmentLines>?
  get fulfillmentLines;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariant {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantProduct get product;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFeaturedAsset?
  get featuredAsset;
  List<$RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantAssets>
  get assets;
  List<$RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFacetValues>
  get facetValues;
  List<$RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantOptions>
  get options;
  String get productId;
  LanguageCode get languageCode;
  String get sku;
  String get name;
  double get price;
  CurrencyCode get currencyCode;
  double get priceWithTax;
  String get stockLevel;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxRateApplied
  get taxRateApplied;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxCategory
  get taxCategory;
  List<$RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTranslations>
  get translations;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantProduct {
  String get id;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFeaturedAsset {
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
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFeaturedAssetFocalPoint?
  get focalPoint;
  List<
    $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFeaturedAssetTags
  >
  get tags;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFeaturedAssetFocalPoint {
  double get x;
  double get y;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFeaturedAssetTags {
  String get id;
  String get value;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantAssets {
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
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantAssetsFocalPoint?
  get focalPoint;
  List<$RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantAssetsTags>
  get tags;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantAssetsFocalPoint {
  double get x;
  double get y;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantAssetsTags {
  String get id;
  String get value;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFacetValues {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  LanguageCode get languageCode;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFacetValuesFacet
  get facet;
  String get facetId;
  String get name;
  String get code;
  List<
    $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFacetValuesTranslations
  >
  get translations;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFacetValuesFacet {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  LanguageCode get languageCode;
  String get code;
  String get name;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantFacetValuesTranslations {
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantOptions {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  LanguageCode get languageCode;
  String get code;
  String get name;
  String get groupId;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantOptionsGroup
  get group;
  List<
    $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantOptionsTranslations
  >
  get translations;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantOptionsGroup {
  String get id;
  String get name;
  String get code;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantOptionsTranslations {
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxRateApplied {
  String get id;
  String get name;
  bool get enabled;
  double get value;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxRateAppliedCategory
  get category;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxRateAppliedZone
  get zone;
  $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxRateAppliedCustomerGroup?
  get customerGroup;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxRateAppliedCategory {
  String get id;
  String get name;
  bool get isDefault;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxRateAppliedZone {
  String get id;
  String get name;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxRateAppliedCustomerGroup {
  String get id;
  String get name;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTaxCategory {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  String get name;
  bool get isDefault;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesProductVariantTranslations {
  DateTime get createdAt;
  String get id;
  LanguageCode get languageCode;
  String get name;
  DateTime get updatedAt;
}
