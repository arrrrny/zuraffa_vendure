import '../customer/customer.dart';
import '../discount/discount.dart';
import '../fulfillment/fulfillment.dart';
import '../history_entry_list/history_entry_list.dart';
import '../order_address/order_address.dart';
import '../order_line/order_line.dart';
import '../order_tax_summary/order_tax_summary.dart';
import '../payment/payment.dart';
import '../promotion/promotion.dart';
import '../shipping_line/shipping_line.dart';
import '../surcharge/surcharge.dart';
import '../enums/currency_code.dart';
import '../enums/error_code.dart';
import '../enums/order_type.dart';
import '../enum_wire.dart';
part 'set_customer_for_order_result.json.dart';

sealed class SetCustomerForOrderResult {
  const SetCustomerForOrderResult._();

  factory SetCustomerForOrderResult.fromJson(Map<String, dynamic> json) {
    final runtimeType = json['runtimeType'] as String?;
    switch (runtimeType) {
      case 'alreadyLoggedInError':
        // TODO(trust-boundary): handle BoundaryErr
        return AlreadyLoggedInError.fromJson(json);
      case 'emailAddressConflictError':
        // TODO(trust-boundary): handle BoundaryErr
        return EmailAddressConflictError.fromJson(json);
      case 'guestCheckoutError':
        // TODO(trust-boundary): handle BoundaryErr
        return GuestCheckoutError.fromJson(json);
      case 'noActiveOrderError':
        // TODO(trust-boundary): handle BoundaryErr
        return NoActiveOrderError.fromJson(json);
      case 'order':
        // TODO(trust-boundary): handle BoundaryErr
        return Order.fromJson(json);
      default:
        throw ArgumentError(
          'Unknown SetCustomerForOrderResult variant: $runtimeType',
        );
    }
  }

  Map<String, dynamic> toJson();
}

class AlreadyLoggedInError extends SetCustomerForOrderResult {
  ErrorCode? errorCode;
  String? message;

  AlreadyLoggedInError({this.errorCode, this.message}) : super._();

  factory AlreadyLoggedInError.fromJson(Map<String, dynamic> json) =>
      _$AlreadyLoggedInErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$AlreadyLoggedInErrorToJson(this);
}

class EmailAddressConflictError extends SetCustomerForOrderResult {
  ErrorCode? errorCode;
  String? message;

  EmailAddressConflictError({this.errorCode, this.message}) : super._();

  factory EmailAddressConflictError.fromJson(Map<String, dynamic> json) =>
      _$EmailAddressConflictErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$EmailAddressConflictErrorToJson(this);
}

class GuestCheckoutError extends SetCustomerForOrderResult {
  ErrorCode? errorCode;
  String? errorDetail;
  String? message;

  GuestCheckoutError({this.errorCode, this.errorDetail, this.message})
    : super._();

  factory GuestCheckoutError.fromJson(Map<String, dynamic> json) =>
      _$GuestCheckoutErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$GuestCheckoutErrorToJson(this);
}

class NoActiveOrderError extends SetCustomerForOrderResult {
  ErrorCode? errorCode;
  String? message;

  NoActiveOrderError({this.errorCode, this.message}) : super._();

  factory NoActiveOrderError.fromJson(Map<String, dynamic> json) =>
      _$NoActiveOrderErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$NoActiveOrderErrorToJson(this);
}

class Order extends SetCustomerForOrderResult {
  bool? active;
  OrderAddress? billingAddress;
  String? code;
  List<String>? couponCodes;
  DateTime? createdAt;
  CurrencyCode? currencyCode;
  Map<String, dynamic>? customFields;
  Customer? customer;
  List<Discount>? discounts;
  List<Fulfillment>? fulfillments;
  HistoryEntryList? history;
  String? id;
  List<OrderLine>? lines;
  DateTime? orderPlacedAt;
  List<Payment>? payments;
  List<Promotion>? promotions;
  double? shipping;
  OrderAddress? shippingAddress;
  List<ShippingLine>? shippingLines;
  double? shippingWithTax;
  String? state;
  double? subTotal;
  double? subTotalWithTax;
  List<Surcharge>? surcharges;
  List<OrderTaxSummary>? taxSummary;
  double? total;
  int? totalQuantity;
  double? totalWithTax;
  OrderType? type;
  DateTime? updatedAt;

  Order({
    this.active,
    this.billingAddress,
    this.code,
    this.couponCodes,
    this.createdAt,
    this.currencyCode,
    this.customFields,
    this.customer,
    this.discounts,
    this.fulfillments,
    this.history,
    this.id,
    this.lines,
    this.orderPlacedAt,
    this.payments,
    this.promotions,
    this.shipping,
    this.shippingAddress,
    this.shippingLines,
    this.shippingWithTax,
    this.state,
    this.subTotal,
    this.subTotalWithTax,
    this.surcharges,
    this.taxSummary,
    this.total,
    this.totalQuantity,
    this.totalWithTax,
    this.type,
    this.updatedAt,
  }) : super._();

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$OrderToJson(this);
}
