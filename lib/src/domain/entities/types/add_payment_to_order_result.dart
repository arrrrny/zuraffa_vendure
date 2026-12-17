import 'package:zorphy_annotation/zorphy_annotation.dart';

import './ineligible_payment_method_error.dart';
import './no_active_order_error.dart';
import './order.dart';
import './order_payment_state_error.dart';
import './order_state_transition_error.dart';
import './payment_declined_error.dart';
import './payment_failed_error.dart';
part 'add_payment_to_order_result.zorphy.dart';

@ZorphyUnion()
abstract class $AddPaymentToOrderResult {}

@ZorphyValue()
abstract class $AddPaymentToOrderResult$IneligiblePaymentMethodError
    implements $AddPaymentToOrderResult {
  $IneligiblePaymentMethodError get ineligiblePaymentMethodError;
}

@ZorphyValue()
abstract class $AddPaymentToOrderResult$NoActiveOrderError
    implements $AddPaymentToOrderResult {
  $NoActiveOrderError get noActiveOrderError;
}

@ZorphyValue()
abstract class $AddPaymentToOrderResult$Order
    implements $AddPaymentToOrderResult {
  $Order get order;
}

@ZorphyValue()
abstract class $AddPaymentToOrderResult$OrderPaymentStateError
    implements $AddPaymentToOrderResult {
  $OrderPaymentStateError get orderPaymentStateError;
}

@ZorphyValue()
abstract class $AddPaymentToOrderResult$OrderStateTransitionError
    implements $AddPaymentToOrderResult {
  $OrderStateTransitionError get orderStateTransitionError;
}

@ZorphyValue()
abstract class $AddPaymentToOrderResult$PaymentDeclinedError
    implements $AddPaymentToOrderResult {
  $PaymentDeclinedError get paymentDeclinedError;
}

@ZorphyValue()
abstract class $AddPaymentToOrderResult$PaymentFailedError
    implements $AddPaymentToOrderResult {
  $PaymentFailedError get paymentFailedError;
}

ZorphyBoundaryResult<AddPaymentToOrderResult>
decodeAddPaymentToOrderResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'IneligiblePaymentMethodError':
      return IneligiblePaymentMethodError.fromWire(wire).fold(
        (value) => BoundaryOk<AddPaymentToOrderResult>(
          AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
            ineligiblePaymentMethodError: value,
          ),
        ),
        (error) => BoundaryErr<AddPaymentToOrderResult>(
          targetType: 'AddPaymentToOrderResult',
          violations: error.violations,
        ),
      );
    case 'NoActiveOrderError':
      return NoActiveOrderError.fromWire(wire).fold(
        (value) => BoundaryOk<AddPaymentToOrderResult>(
          AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
            noActiveOrderError: value,
          ),
        ),
        (error) => BoundaryErr<AddPaymentToOrderResult>(
          targetType: 'AddPaymentToOrderResult',
          violations: error.violations,
        ),
      );
    case 'Order':
      return Order.fromWire(wire).fold(
        (value) => BoundaryOk<AddPaymentToOrderResult>(
          AddPaymentToOrderResultOrder.fromTrusted(order: value),
        ),
        (error) => BoundaryErr<AddPaymentToOrderResult>(
          targetType: 'AddPaymentToOrderResult',
          violations: error.violations,
        ),
      );
    case 'OrderPaymentStateError':
      return OrderPaymentStateError.fromWire(wire).fold(
        (value) => BoundaryOk<AddPaymentToOrderResult>(
          AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
            orderPaymentStateError: value,
          ),
        ),
        (error) => BoundaryErr<AddPaymentToOrderResult>(
          targetType: 'AddPaymentToOrderResult',
          violations: error.violations,
        ),
      );
    case 'OrderStateTransitionError':
      return OrderStateTransitionError.fromWire(wire).fold(
        (value) => BoundaryOk<AddPaymentToOrderResult>(
          AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
            orderStateTransitionError: value,
          ),
        ),
        (error) => BoundaryErr<AddPaymentToOrderResult>(
          targetType: 'AddPaymentToOrderResult',
          violations: error.violations,
        ),
      );
    case 'PaymentDeclinedError':
      return PaymentDeclinedError.fromWire(wire).fold(
        (value) => BoundaryOk<AddPaymentToOrderResult>(
          AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
            paymentDeclinedError: value,
          ),
        ),
        (error) => BoundaryErr<AddPaymentToOrderResult>(
          targetType: 'AddPaymentToOrderResult',
          violations: error.violations,
        ),
      );
    case 'PaymentFailedError':
      return PaymentFailedError.fromWire(wire).fold(
        (value) => BoundaryOk<AddPaymentToOrderResult>(
          AddPaymentToOrderResultPaymentFailedError.fromTrusted(
            paymentFailedError: value,
          ),
        ),
        (error) => BoundaryErr<AddPaymentToOrderResult>(
          targetType: 'AddPaymentToOrderResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<AddPaymentToOrderResult>(
        targetType: 'AddPaymentToOrderResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of AddPaymentToOrderResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
