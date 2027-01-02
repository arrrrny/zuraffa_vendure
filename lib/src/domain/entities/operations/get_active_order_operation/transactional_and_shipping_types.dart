part of '../get_active_order_operation.dart';

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderSurcharges {
  String get id;
  String get description;
  String? get sku;
  List<$GetActiveOrderDataActiveOrderSurchargesTaxLines> get taxLines;
  double get price;
  double get priceWithTax;
  double get taxRate;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderSurchargesTaxLines {
  String get description;
  double get taxRate;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderDiscounts {
  String get adjustmentSource;
  AdjustmentType get type;
  String get description;
  double get amount;
  double get amountWithTax;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderPromotions {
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
  List<$GetActiveOrderDataActiveOrderPromotionsConditions> get conditions;
  List<$GetActiveOrderDataActiveOrderPromotionsActions> get actions;
  List<$GetActiveOrderDataActiveOrderPromotionsTranslations> get translations;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderPromotionsConditions {
  String get code;
  List<$GetActiveOrderDataActiveOrderPromotionsConditionsArgs> get args;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderPromotionsConditionsArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderPromotionsActions {
  String get code;
  List<$GetActiveOrderDataActiveOrderPromotionsActionsArgs> get args;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderPromotionsActionsArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderPromotionsTranslations {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  LanguageCode get languageCode;
  String get name;
  String get description;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderPayments {
  DateTime get createdAt;
  DateTime get updatedAt;
  String get id;
  String get method;
  double get amount;
  String get state;
  String? get transactionId;
  String? get errorMessage;
  Object? get metadata;
  List<$GetActiveOrderDataActiveOrderPaymentsRefunds> get refunds;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderPaymentsRefunds {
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
  List<$GetActiveOrderDataActiveOrderPaymentsRefundsLines> get lines;
  String get paymentId;
  Object? get metadata;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderPaymentsRefundsLines {
  String get orderLineId;
  int get quantity;
  String get refundId;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderFulfillments {
  String get id;
  List<$GetActiveOrderDataActiveOrderFulfillmentsLines> get lines;
  String get state;
  String get method;
  String? get trackingCode;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderFulfillmentsLines {
  String get fulfillmentId;
  String get orderLineId;
  int get quantity;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderHistory {
  List<$GetActiveOrderDataActiveOrderHistoryItems> get items;
  int get totalItems;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderHistoryItems {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  HistoryEntryType get type;
  Object get data;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderShippingLines {
  String get id;
  double get price;
  double get priceWithTax;
  double get discountedPrice;
  double get discountedPriceWithTax;
  List<$GetActiveOrderDataActiveOrderShippingLinesDiscounts> get discounts;
  $GetActiveOrderDataActiveOrderShippingLinesShippingMethod get shippingMethod;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderShippingLinesDiscounts {
  String get adjustmentSource;
  AdjustmentType get type;
  String get description;
  double get amount;
  double get amountWithTax;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderShippingLinesShippingMethod {
  String get id;
  DateTime get createdAt;
  DateTime get updatedAt;
  LanguageCode get languageCode;
  String get code;
  String get name;
  String get description;
  String get fulfillmentHandlerCode;
  $GetActiveOrderDataActiveOrderShippingLinesShippingMethodChecker get checker;
  $GetActiveOrderDataActiveOrderShippingLinesShippingMethodCalculator
  get calculator;
  List<$GetActiveOrderDataActiveOrderShippingLinesShippingMethodTranslations>
  get translations;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderShippingLinesShippingMethodChecker {
  String get code;
  List<$GetActiveOrderDataActiveOrderShippingLinesShippingMethodCheckerArgs>
  get args;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderShippingLinesShippingMethodCheckerArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderShippingLinesShippingMethodCalculator {
  String get code;
  List<$GetActiveOrderDataActiveOrderShippingLinesShippingMethodCalculatorArgs>
  get args;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderShippingLinesShippingMethodCalculatorArgs {
  String get name;
  String get value;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderShippingLinesShippingMethodTranslations {
  String get id;
  LanguageCode get languageCode;
  String get name;
  String get description;
  DateTime get createdAt;
  DateTime get updatedAt;
}

@ZorphyValue()
abstract class $GetActiveOrderDataActiveOrderTaxSummary {
  String get description;
  double get taxRate;
  double get taxBase;
  double get taxTotal;
}
