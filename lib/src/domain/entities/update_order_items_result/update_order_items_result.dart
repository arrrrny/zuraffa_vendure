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
part 'update_order_items_result.json.dart';

sealed class UpdateOrderItemsResult {
  const UpdateOrderItemsResult._();

  factory UpdateOrderItemsResult.fromJson(Map<String, dynamic> json) {
    final runtimeType = json['runtimeType'] as String?;
    switch (runtimeType) {
      case 'insufficientStockError':
        // TODO(trust-boundary): handle BoundaryErr
        return InsufficientStockError.fromJson(json);
      case 'negativeQuantityError':
        // TODO(trust-boundary): handle BoundaryErr
        return NegativeQuantityError.fromJson(json);
      case 'order':
        // TODO(trust-boundary): handle BoundaryErr
        return Order.fromJson(json);
      case 'orderLimitError':
        // TODO(trust-boundary): handle BoundaryErr
        return OrderLimitError.fromJson(json);
      case 'orderModificationError':
        // TODO(trust-boundary): handle BoundaryErr
        return OrderModificationError.fromJson(json);
      default:
        throw ArgumentError(
          'Unknown UpdateOrderItemsResult variant: $runtimeType',
        );
    }
  }

  Map<String, dynamic> toJson();
}

class InsufficientStockError extends UpdateOrderItemsResult {
  ErrorCode? errorCode;
  String? message;
  Order? order;
  int? quantityAvailable;

  InsufficientStockError({
    this.errorCode,
    this.message,
    this.order,
    this.quantityAvailable,
  }) : super._();

  factory InsufficientStockError.fromJson(Map<String, dynamic> json) =>
      _$InsufficientStockErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$InsufficientStockErrorToJson(this);
}

class NegativeQuantityError extends UpdateOrderItemsResult {
  ErrorCode? errorCode;
  String? message;

  NegativeQuantityError({this.errorCode, this.message}) : super._();

  factory NegativeQuantityError.fromJson(Map<String, dynamic> json) =>
      _$NegativeQuantityErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$NegativeQuantityErrorToJson(this);
}

class Order extends UpdateOrderItemsResult {
  bool? active;
  OrderAddress? billingAddress;
  String? code;
  List<String>? couponCodes;
  DateTime? createdAt;
  CurrencyCode? currencyCode;
  Map<String, dynamic>? customFields;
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

class OrderLimitError extends UpdateOrderItemsResult {
  ErrorCode? errorCode;
  int? maxItems;
  String? message;

  OrderLimitError({this.errorCode, this.maxItems, this.message}) : super._();

  factory OrderLimitError.fromJson(Map<String, dynamic> json) =>
      _$OrderLimitErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$OrderLimitErrorToJson(this);
}

class OrderModificationError extends UpdateOrderItemsResult {
  ErrorCode? errorCode;
  String? message;

  OrderModificationError({this.errorCode, this.message}) : super._();

  factory OrderModificationError.fromJson(Map<String, dynamic> json) =>
      _$OrderModificationErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$OrderModificationErrorToJson(this);
}
