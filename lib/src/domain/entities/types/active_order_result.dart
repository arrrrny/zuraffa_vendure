import 'package:zorphy_annotation/zorphy_annotation.dart';

import './no_active_order_error.dart';
import './order.dart';
part 'active_order_result.zorphy.dart';

@ZorphyUnion()
abstract class $ActiveOrderResult {}

@ZorphyValue()
abstract class $ActiveOrderResult$NoActiveOrderError
    implements $ActiveOrderResult {
  $NoActiveOrderError get noActiveOrderError;
}

@ZorphyValue()
abstract class $ActiveOrderResult$Order implements $ActiveOrderResult {
  $Order get order;
}

ZorphyBoundaryResult<ActiveOrderResult> decodeActiveOrderResultFromGraphqlWire(
  Map<String, Object?> wire,
) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'NoActiveOrderError':
      return NoActiveOrderError.fromWire(wire).fold(
        (value) => BoundaryOk<ActiveOrderResult>(
          ActiveOrderResultNoActiveOrderError.fromTrusted(
            noActiveOrderError: value,
          ),
        ),
        (error) => BoundaryErr<ActiveOrderResult>(
          targetType: 'ActiveOrderResult',
          violations: error.violations,
        ),
      );
    case 'Order':
      return Order.fromWire(wire).fold(
        (value) => BoundaryOk<ActiveOrderResult>(
          ActiveOrderResultOrder.fromTrusted(order: value),
        ),
        (error) => BoundaryErr<ActiveOrderResult>(
          targetType: 'ActiveOrderResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<ActiveOrderResult>(
        targetType: 'ActiveOrderResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of ActiveOrderResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
