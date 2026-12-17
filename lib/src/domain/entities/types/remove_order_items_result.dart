import 'package:zorphy_annotation/zorphy_annotation.dart';

import './order.dart';
import './order_modification_error.dart';
part 'remove_order_items_result.zorphy.dart';

@ZorphyUnion()
abstract class $RemoveOrderItemsResult {}

@ZorphyValue()
abstract class $RemoveOrderItemsResult$Order
    implements $RemoveOrderItemsResult {
  $Order get order;
}

@ZorphyValue()
abstract class $RemoveOrderItemsResult$OrderModificationError
    implements $RemoveOrderItemsResult {
  $OrderModificationError get orderModificationError;
}

ZorphyBoundaryResult<RemoveOrderItemsResult>
decodeRemoveOrderItemsResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'Order':
      return Order.fromWire(wire).fold(
        (value) => BoundaryOk<RemoveOrderItemsResult>(
          RemoveOrderItemsResultOrder.fromTrusted(order: value),
        ),
        (error) => BoundaryErr<RemoveOrderItemsResult>(
          targetType: 'RemoveOrderItemsResult',
          violations: error.violations,
        ),
      );
    case 'OrderModificationError':
      return OrderModificationError.fromWire(wire).fold(
        (value) => BoundaryOk<RemoveOrderItemsResult>(
          RemoveOrderItemsResultOrderModificationError.fromTrusted(
            orderModificationError: value,
          ),
        ),
        (error) => BoundaryErr<RemoveOrderItemsResult>(
          targetType: 'RemoveOrderItemsResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<RemoveOrderItemsResult>(
        targetType: 'RemoveOrderItemsResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of RemoveOrderItemsResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
