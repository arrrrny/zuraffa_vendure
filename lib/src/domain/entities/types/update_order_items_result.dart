import 'package:zorphy_annotation/zorphy_annotation.dart';

import './insufficient_stock_error.dart';
import './negative_quantity_error.dart';
import './order.dart';
import './order_limit_error.dart';
import './order_modification_error.dart';
part 'update_order_items_result.zorphy.dart';

@ZorphyUnion()
abstract class $UpdateOrderItemsResult {}

@ZorphyValue()
abstract class $UpdateOrderItemsResult$InsufficientStockError
    implements $UpdateOrderItemsResult {
  $InsufficientStockError get insufficientStockError;
}

@ZorphyValue()
abstract class $UpdateOrderItemsResult$NegativeQuantityError
    implements $UpdateOrderItemsResult {
  $NegativeQuantityError get negativeQuantityError;
}

@ZorphyValue()
abstract class $UpdateOrderItemsResult$Order
    implements $UpdateOrderItemsResult {
  $Order get order;
}

@ZorphyValue()
abstract class $UpdateOrderItemsResult$OrderLimitError
    implements $UpdateOrderItemsResult {
  $OrderLimitError get orderLimitError;
}

@ZorphyValue()
abstract class $UpdateOrderItemsResult$OrderModificationError
    implements $UpdateOrderItemsResult {
  $OrderModificationError get orderModificationError;
}

ZorphyBoundaryResult<UpdateOrderItemsResult>
decodeUpdateOrderItemsResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'InsufficientStockError':
      return InsufficientStockError.fromWire(wire).fold(
        (value) => BoundaryOk<UpdateOrderItemsResult>(
          UpdateOrderItemsResultInsufficientStockError.fromTrusted(
            insufficientStockError: value,
          ),
        ),
        (error) => BoundaryErr<UpdateOrderItemsResult>(
          targetType: 'UpdateOrderItemsResult',
          violations: error.violations,
        ),
      );
    case 'NegativeQuantityError':
      return NegativeQuantityError.fromWire(wire).fold(
        (value) => BoundaryOk<UpdateOrderItemsResult>(
          UpdateOrderItemsResultNegativeQuantityError.fromTrusted(
            negativeQuantityError: value,
          ),
        ),
        (error) => BoundaryErr<UpdateOrderItemsResult>(
          targetType: 'UpdateOrderItemsResult',
          violations: error.violations,
        ),
      );
    case 'Order':
      return Order.fromWire(wire).fold(
        (value) => BoundaryOk<UpdateOrderItemsResult>(
          UpdateOrderItemsResultOrder.fromTrusted(order: value),
        ),
        (error) => BoundaryErr<UpdateOrderItemsResult>(
          targetType: 'UpdateOrderItemsResult',
          violations: error.violations,
        ),
      );
    case 'OrderLimitError':
      return OrderLimitError.fromWire(wire).fold(
        (value) => BoundaryOk<UpdateOrderItemsResult>(
          UpdateOrderItemsResultOrderLimitError.fromTrusted(
            orderLimitError: value,
          ),
        ),
        (error) => BoundaryErr<UpdateOrderItemsResult>(
          targetType: 'UpdateOrderItemsResult',
          violations: error.violations,
        ),
      );
    case 'OrderModificationError':
      return OrderModificationError.fromWire(wire).fold(
        (value) => BoundaryOk<UpdateOrderItemsResult>(
          UpdateOrderItemsResultOrderModificationError.fromTrusted(
            orderModificationError: value,
          ),
        ),
        (error) => BoundaryErr<UpdateOrderItemsResult>(
          targetType: 'UpdateOrderItemsResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<UpdateOrderItemsResult>(
        targetType: 'UpdateOrderItemsResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of UpdateOrderItemsResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
