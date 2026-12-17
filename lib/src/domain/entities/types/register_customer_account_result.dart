import 'package:zorphy_annotation/zorphy_annotation.dart';

import './missing_password_error.dart';
import './native_auth_strategy_error.dart';
import './password_validation_error.dart';
import './success.dart';
part 'register_customer_account_result.zorphy.dart';

@ZorphyUnion()
abstract class $RegisterCustomerAccountResult {}

@ZorphyValue()
abstract class $RegisterCustomerAccountResult$MissingPasswordError
    implements $RegisterCustomerAccountResult {
  $MissingPasswordError get missingPasswordError;
}

@ZorphyValue()
abstract class $RegisterCustomerAccountResult$NativeAuthStrategyError
    implements $RegisterCustomerAccountResult {
  $NativeAuthStrategyError get nativeAuthStrategyError;
}

@ZorphyValue()
abstract class $RegisterCustomerAccountResult$PasswordValidationError
    implements $RegisterCustomerAccountResult {
  $PasswordValidationError get passwordValidationError;
}

@ZorphyValue()
abstract class $RegisterCustomerAccountResult$Success
    implements $RegisterCustomerAccountResult {
  $Success get success;
}

ZorphyBoundaryResult<RegisterCustomerAccountResult>
decodeRegisterCustomerAccountResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'MissingPasswordError':
      return MissingPasswordError.fromWire(wire).fold(
        (value) => BoundaryOk<RegisterCustomerAccountResult>(
          RegisterCustomerAccountResultMissingPasswordError.fromTrusted(
            missingPasswordError: value,
          ),
        ),
        (error) => BoundaryErr<RegisterCustomerAccountResult>(
          targetType: 'RegisterCustomerAccountResult',
          violations: error.violations,
        ),
      );
    case 'NativeAuthStrategyError':
      return NativeAuthStrategyError.fromWire(wire).fold(
        (value) => BoundaryOk<RegisterCustomerAccountResult>(
          RegisterCustomerAccountResultNativeAuthStrategyError.fromTrusted(
            nativeAuthStrategyError: value,
          ),
        ),
        (error) => BoundaryErr<RegisterCustomerAccountResult>(
          targetType: 'RegisterCustomerAccountResult',
          violations: error.violations,
        ),
      );
    case 'PasswordValidationError':
      return PasswordValidationError.fromWire(wire).fold(
        (value) => BoundaryOk<RegisterCustomerAccountResult>(
          RegisterCustomerAccountResultPasswordValidationError.fromTrusted(
            passwordValidationError: value,
          ),
        ),
        (error) => BoundaryErr<RegisterCustomerAccountResult>(
          targetType: 'RegisterCustomerAccountResult',
          violations: error.violations,
        ),
      );
    case 'Success':
      return Success.fromWire(wire).fold(
        (value) => BoundaryOk<RegisterCustomerAccountResult>(
          RegisterCustomerAccountResultSuccess.fromTrusted(success: value),
        ),
        (error) => BoundaryErr<RegisterCustomerAccountResult>(
          targetType: 'RegisterCustomerAccountResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<RegisterCustomerAccountResult>(
        targetType: 'RegisterCustomerAccountResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of RegisterCustomerAccountResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
