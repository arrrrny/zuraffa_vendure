part of '../get_order_by_code_operation.dart';

@ZorphyValue()
abstract class $GetOrderByCodeVariables {
  String get code;
}

@ZorphyValue()
abstract class $GetOrderByCodeData {
  $GetOrderByCodeDataOrderByCode? get orderByCode;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCode {
  String get id;
  OrderType get type;
  DateTime? get orderPlacedAt;
  String get code;
  String get state;
  bool get active;
  DateTime get createdAt;
  DateTime get updatedAt;
  $GetOrderByCodeDataOrderByCodeShippingAddress? get shippingAddress;
  $GetOrderByCodeDataOrderByCodeBillingAddress? get billingAddress;
  List<$GetOrderByCodeDataOrderByCodeLines> get lines;
  List<$GetOrderByCodeDataOrderByCodeSurcharges> get surcharges;
  List<$GetOrderByCodeDataOrderByCodeDiscounts> get discounts;
  List<String> get couponCodes;
  List<$GetOrderByCodeDataOrderByCodePromotions> get promotions;
  List<$GetOrderByCodeDataOrderByCodePayments>? get payments;
  List<$GetOrderByCodeDataOrderByCodeFulfillments>? get fulfillments;
  $GetOrderByCodeDataOrderByCodeHistory get history;
  int get totalQuantity;
  double get subTotal;
  double get subTotalWithTax;
  CurrencyCode get currencyCode;
  List<$GetOrderByCodeDataOrderByCodeShippingLines> get shippingLines;
  double get shipping;
  double get shippingWithTax;
  double get total;
  double get totalWithTax;
  List<$GetOrderByCodeDataOrderByCodeTaxSummary> get taxSummary;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeShippingAddress {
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
abstract class $GetOrderByCodeDataOrderByCodeBillingAddress {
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
abstract class $GetOrderByCodeDataOrderByCodeSurcharges {
  String get id;
  String get description;
  String? get sku;
  List<$GetOrderByCodeDataOrderByCodeSurchargesTaxLines> get taxLines;
  double get price;
  double get priceWithTax;
  double get taxRate;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeSurchargesTaxLines {
  String get description;
  double get taxRate;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeDiscounts {
  String get adjustmentSource;
  AdjustmentType get type;
  String get description;
  double get amount;
  double get amountWithTax;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodePromotions {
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
  List<$GetOrderByCodeDataOrderByCodePromotionsConditions> get conditions;
  List<$GetOrderByCodeDataOrderByCodePromotionsActions> get actions;
  List<$GetOrderByCodeDataOrderByCodePromotionsTranslations> get translations;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodePromotionsConditions {
  String get code;
  List<$GetOrderByCodeDataOrderByCodePromotionsConditionsArgs> get args;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodePromotionsConditionsArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodePromotionsActions {
  String get code;
  List<$GetOrderByCodeDataOrderByCodePromotionsActionsArgs> get args;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodePromotionsActionsArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodePromotionsTranslations {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  LanguageCode get languageCode;
  String get name;
  String get description;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodePayments {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  String get method;
  double get amount;
  String get state;
  String? get transactionId;
  String? get errorMessage;
  Object? get metadata;
  List<$GetOrderByCodeDataOrderByCodePaymentsRefunds> get refunds;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodePaymentsRefunds {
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
  List<$GetOrderByCodeDataOrderByCodePaymentsRefundsLines> get lines;
  String get paymentId;
  Object? get metadata;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodePaymentsRefundsLines {
  String get orderLineId;
  int get quantity;
  String get refundId;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeFulfillments {
  String get id;
  List<$GetOrderByCodeDataOrderByCodeFulfillmentsLines> get lines;
  String get state;
  String get method;
  String? get trackingCode;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeFulfillmentsLines {
  String get fulfillmentId;
  String get orderLineId;
  int get quantity;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeHistory {
  List<$GetOrderByCodeDataOrderByCodeHistoryItems> get items;
  int get totalItems;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeHistoryItems {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  HistoryEntryType get type;
  Object get data;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeShippingLines {
  String get id;
  double get price;
  double get priceWithTax;
  double get discountedPrice;
  double get discountedPriceWithTax;
  List<$GetOrderByCodeDataOrderByCodeShippingLinesDiscounts> get discounts;
  $GetOrderByCodeDataOrderByCodeShippingLinesShippingMethod get shippingMethod;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeShippingLinesDiscounts {
  String get adjustmentSource;
  AdjustmentType get type;
  String get description;
  double get amount;
  double get amountWithTax;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeShippingLinesShippingMethod {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  LanguageCode get languageCode;
  String get code;
  String get name;
  String get description;
  String get fulfillmentHandlerCode;
  $GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodChecker get checker;
  $GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodCalculator
  get calculator;
  List<$GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodTranslations>
  get translations;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodChecker {
  String get code;
  List<$GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodCheckerArgs>
  get args;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodCheckerArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodCalculator {
  String get code;
  List<$GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodCalculatorArgs>
  get args;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodCalculatorArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeShippingLinesShippingMethodTranslations {
  String get id;
  LanguageCode get languageCode;
  String get name;
  String get description;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetOrderByCodeDataOrderByCodeTaxSummary {
  String get description;
  double get taxRate;
  double get taxBase;
  double get taxTotal;
}
