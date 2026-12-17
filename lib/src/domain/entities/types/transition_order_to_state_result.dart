import 'package:zorphy_annotation/zorphy_annotation.dart';

import './order.dart';
import './order_state_transition_error.dart';
part 'transition_order_to_state_result.zorphy.dart';

@ZorphyUnion()
abstract class $TransitionOrderToStateResult {}

@ZorphyValue()
abstract class $TransitionOrderToStateResult$Order
    implements $TransitionOrderToStateResult {
  $Order get order;
}

@ZorphyValue()
abstract class $TransitionOrderToStateResult$OrderStateTransitionError
    implements $TransitionOrderToStateResult {
  $OrderStateTransitionError get orderStateTransitionError;
}

ZorphyBoundaryResult<TransitionOrderToStateResult>
decodeTransitionOrderToStateResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'Order':
      return Order.fromWire(wire).fold(
        (value) => BoundaryOk<TransitionOrderToStateResult>(
          TransitionOrderToStateResultOrder.fromTrusted(order: value),
        ),
        (error) => BoundaryErr<TransitionOrderToStateResult>(
          targetType: 'TransitionOrderToStateResult',
          violations: error.violations,
        ),
      );
    case 'OrderStateTransitionError':
      return OrderStateTransitionError.fromWire(wire).fold(
        (value) => BoundaryOk<TransitionOrderToStateResult>(
          TransitionOrderToStateResultOrderStateTransitionError.fromTrusted(
            orderStateTransitionError: value,
          ),
        ),
        (error) => BoundaryErr<TransitionOrderToStateResult>(
          targetType: 'TransitionOrderToStateResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<TransitionOrderToStateResult>(
        targetType: 'TransitionOrderToStateResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of TransitionOrderToStateResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
