import 'package:zorphy_annotation/zorphy_annotation.dart';

import './already_logged_in_error.dart';
import './email_address_conflict_error.dart';
import './guest_checkout_error.dart';
import './no_active_order_error.dart';
import './order.dart';
part 'set_customer_for_order_result.zorphy.dart';

@ZorphyUnion()
abstract class $SetCustomerForOrderResult {}

@ZorphyValue()
abstract class $SetCustomerForOrderResult$AlreadyLoggedInError
    implements $SetCustomerForOrderResult {
  $AlreadyLoggedInError get alreadyLoggedInError;
}

@ZorphyValue()
abstract class $SetCustomerForOrderResult$EmailAddressConflictError
    implements $SetCustomerForOrderResult {
  $EmailAddressConflictError get emailAddressConflictError;
}

@ZorphyValue()
abstract class $SetCustomerForOrderResult$GuestCheckoutError
    implements $SetCustomerForOrderResult {
  $GuestCheckoutError get guestCheckoutError;
}

@ZorphyValue()
abstract class $SetCustomerForOrderResult$NoActiveOrderError
    implements $SetCustomerForOrderResult {
  $NoActiveOrderError get noActiveOrderError;
}

@ZorphyValue()
abstract class $SetCustomerForOrderResult$Order
    implements $SetCustomerForOrderResult {
  $Order get order;
}

ZorphyBoundaryResult<SetCustomerForOrderResult>
decodeSetCustomerForOrderResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'AlreadyLoggedInError':
      return AlreadyLoggedInError.fromWire(wire).fold(
        (value) => BoundaryOk<SetCustomerForOrderResult>(
          SetCustomerForOrderResultAlreadyLoggedInError.fromTrusted(
            alreadyLoggedInError: value,
          ),
        ),
        (error) => BoundaryErr<SetCustomerForOrderResult>(
          targetType: 'SetCustomerForOrderResult',
          violations: error.violations,
        ),
      );
    case 'EmailAddressConflictError':
      return EmailAddressConflictError.fromWire(wire).fold(
        (value) => BoundaryOk<SetCustomerForOrderResult>(
          SetCustomerForOrderResultEmailAddressConflictError.fromTrusted(
            emailAddressConflictError: value,
          ),
        ),
        (error) => BoundaryErr<SetCustomerForOrderResult>(
          targetType: 'SetCustomerForOrderResult',
          violations: error.violations,
        ),
      );
    case 'GuestCheckoutError':
      return GuestCheckoutError.fromWire(wire).fold(
        (value) => BoundaryOk<SetCustomerForOrderResult>(
          SetCustomerForOrderResultGuestCheckoutError.fromTrusted(
            guestCheckoutError: value,
          ),
        ),
        (error) => BoundaryErr<SetCustomerForOrderResult>(
          targetType: 'SetCustomerForOrderResult',
          violations: error.violations,
        ),
      );
    case 'NoActiveOrderError':
      return NoActiveOrderError.fromWire(wire).fold(
        (value) => BoundaryOk<SetCustomerForOrderResult>(
          SetCustomerForOrderResultNoActiveOrderError.fromTrusted(
            noActiveOrderError: value,
          ),
        ),
        (error) => BoundaryErr<SetCustomerForOrderResult>(
          targetType: 'SetCustomerForOrderResult',
          violations: error.violations,
        ),
      );
    case 'Order':
      return Order.fromWire(wire).fold(
        (value) => BoundaryOk<SetCustomerForOrderResult>(
          SetCustomerForOrderResultOrder.fromTrusted(order: value),
        ),
        (error) => BoundaryErr<SetCustomerForOrderResult>(
          targetType: 'SetCustomerForOrderResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<SetCustomerForOrderResult>(
        targetType: 'SetCustomerForOrderResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of SetCustomerForOrderResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
