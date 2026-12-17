import 'package:zorphy_annotation/zorphy_annotation.dart';

import './coupon_code_expired_error.dart';
import './coupon_code_invalid_error.dart';
import './coupon_code_limit_error.dart';
import './order.dart';
part 'apply_coupon_code_result.zorphy.dart';

@ZorphyUnion()
abstract class $ApplyCouponCodeResult {}

@ZorphyValue()
abstract class $ApplyCouponCodeResult$CouponCodeExpiredError
    implements $ApplyCouponCodeResult {
  $CouponCodeExpiredError get couponCodeExpiredError;
}

@ZorphyValue()
abstract class $ApplyCouponCodeResult$CouponCodeInvalidError
    implements $ApplyCouponCodeResult {
  $CouponCodeInvalidError get couponCodeInvalidError;
}

@ZorphyValue()
abstract class $ApplyCouponCodeResult$CouponCodeLimitError
    implements $ApplyCouponCodeResult {
  $CouponCodeLimitError get couponCodeLimitError;
}

@ZorphyValue()
abstract class $ApplyCouponCodeResult$Order implements $ApplyCouponCodeResult {
  $Order get order;
}

ZorphyBoundaryResult<ApplyCouponCodeResult>
decodeApplyCouponCodeResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'CouponCodeExpiredError':
      return CouponCodeExpiredError.fromWire(wire).fold(
        (value) => BoundaryOk<ApplyCouponCodeResult>(
          ApplyCouponCodeResultCouponCodeExpiredError.fromTrusted(
            couponCodeExpiredError: value,
          ),
        ),
        (error) => BoundaryErr<ApplyCouponCodeResult>(
          targetType: 'ApplyCouponCodeResult',
          violations: error.violations,
        ),
      );
    case 'CouponCodeInvalidError':
      return CouponCodeInvalidError.fromWire(wire).fold(
        (value) => BoundaryOk<ApplyCouponCodeResult>(
          ApplyCouponCodeResultCouponCodeInvalidError.fromTrusted(
            couponCodeInvalidError: value,
          ),
        ),
        (error) => BoundaryErr<ApplyCouponCodeResult>(
          targetType: 'ApplyCouponCodeResult',
          violations: error.violations,
        ),
      );
    case 'CouponCodeLimitError':
      return CouponCodeLimitError.fromWire(wire).fold(
        (value) => BoundaryOk<ApplyCouponCodeResult>(
          ApplyCouponCodeResultCouponCodeLimitError.fromTrusted(
            couponCodeLimitError: value,
          ),
        ),
        (error) => BoundaryErr<ApplyCouponCodeResult>(
          targetType: 'ApplyCouponCodeResult',
          violations: error.violations,
        ),
      );
    case 'Order':
      return Order.fromWire(wire).fold(
        (value) => BoundaryOk<ApplyCouponCodeResult>(
          ApplyCouponCodeResultOrder.fromTrusted(order: value),
        ),
        (error) => BoundaryErr<ApplyCouponCodeResult>(
          targetType: 'ApplyCouponCodeResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<ApplyCouponCodeResult>(
        targetType: 'ApplyCouponCodeResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of ApplyCouponCodeResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
