// Part of remove_coupon_code_operation.dart (zuraffa_codegen output).
// Extracted into this sibling part to meet the 600-LOC ceiling; do not edit directly.
part of '../remove_coupon_code_operation.dart';

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesFeaturedAsset {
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
  $RemoveCouponCodeDataRemoveCouponCodeLinesFeaturedAssetFocalPoint?
  get focalPoint;
  List<$RemoveCouponCodeDataRemoveCouponCodeLinesFeaturedAssetTags> get tags;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesFeaturedAssetFocalPoint {
  double get x;
  double get y;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesFeaturedAssetTags {
  String get id;
  String get value;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesDiscounts {
  String get adjustmentSource;
  AdjustmentType get type;
  String get description;
  double get amount;
  double get amountWithTax;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesTaxLines {
  String get description;
  double get taxRate;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesFulfillmentLines {
  String get orderLineId;
  int get quantity;
  String get fulfillmentId;
  $RemoveCouponCodeDataRemoveCouponCodeLinesFulfillmentLinesFulfillment
  get fulfillment;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeLinesFulfillmentLinesFulfillment {
  String get state;
  String get method;
  String? get trackingCode;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeSurcharges {
  String get id;
  String get description;
  String? get sku;
  List<$RemoveCouponCodeDataRemoveCouponCodeSurchargesTaxLines> get taxLines;
  double get price;
  double get priceWithTax;
  double get taxRate;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeSurchargesTaxLines {
  String get description;
  double get taxRate;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeDiscounts {
  String get adjustmentSource;
  AdjustmentType get type;
  String get description;
  double get amount;
  double get amountWithTax;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodePromotions {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  DateTime? get startsAt;
  DateTime? get endsAt;
  String? get couponCode;
  int? get perCustomerUsageLimit;
  int? get usageLimit;
  String get name;
  String get description;
  bool get enabled;
  List<$RemoveCouponCodeDataRemoveCouponCodePromotionsConditions>
  get conditions;
  List<$RemoveCouponCodeDataRemoveCouponCodePromotionsActions> get actions;
  List<$RemoveCouponCodeDataRemoveCouponCodePromotionsTranslations>
  get translations;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodePromotionsConditions {
  String get code;
  List<$RemoveCouponCodeDataRemoveCouponCodePromotionsConditionsArgs> get args;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodePromotionsConditionsArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodePromotionsActions {
  String get code;
  List<$RemoveCouponCodeDataRemoveCouponCodePromotionsActionsArgs> get args;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodePromotionsActionsArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodePromotionsTranslations {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  LanguageCode get languageCode;
  String get name;
  String get description;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodePayments {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  String get method;
  double get amount;
  String get state;
  String? get transactionId;
  String? get errorMessage;
  Object? get metadata;
  List<$RemoveCouponCodeDataRemoveCouponCodePaymentsRefunds> get refunds;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodePaymentsRefunds {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  double get items;
  double get shipping;
  double get adjustment;
  double get total;
  String? get method;
  String get state;
  String? get transactionId;
  String? get reason;
  List<$RemoveCouponCodeDataRemoveCouponCodePaymentsRefundsLines> get lines;
  String get paymentId;
  Object? get metadata;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodePaymentsRefundsLines {
  String get orderLineId;
  int get quantity;
  String get refundId;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeFulfillments {
  String get id;
  List<$RemoveCouponCodeDataRemoveCouponCodeFulfillmentsLines> get lines;
  String get state;
  String get method;
  String? get trackingCode;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeFulfillmentsLines {
  String get fulfillmentId;
  String get orderLineId;
  int get quantity;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeHistory {
  List<$RemoveCouponCodeDataRemoveCouponCodeHistoryItems> get items;
  int get totalItems;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeHistoryItems {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  HistoryEntryType get type;
  Object get data;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeShippingLines {
  String get id;
  double get price;
  double get priceWithTax;
  double get discountedPrice;
  double get discountedPriceWithTax;
  List<$RemoveCouponCodeDataRemoveCouponCodeShippingLinesDiscounts>
  get discounts;
  $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethod
  get shippingMethod;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeShippingLinesDiscounts {
  String get adjustmentSource;
  AdjustmentType get type;
  String get description;
  double get amount;
  double get amountWithTax;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethod {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  LanguageCode get languageCode;
  String get code;
  String get name;
  String get description;
  String get fulfillmentHandlerCode;
  $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodChecker
  get checker;
  $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodCalculator
  get calculator;
  List<
    $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodTranslations
  >
  get translations;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodChecker {
  String get code;
  List<
    $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodCheckerArgs
  >
  get args;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodCheckerArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodCalculator {
  String get code;
  List<
    $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodCalculatorArgs
  >
  get args;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodCalculatorArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeShippingLinesShippingMethodTranslations {
  String get id;
  LanguageCode get languageCode;
  String get name;
  String get description;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $RemoveCouponCodeDataRemoveCouponCodeTaxSummary {
  String get description;
  double get taxRate;
  double get taxBase;
  double get taxTotal;
}
