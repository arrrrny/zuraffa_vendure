import 'package:zorphy_annotation/zorphy_annotation.dart';

import './current_user.dart';
import './missing_password_error.dart';
import './native_auth_strategy_error.dart';
import './password_already_set_error.dart';
import './password_validation_error.dart';
import './verification_token_expired_error.dart';
import './verification_token_invalid_error.dart';
part 'verify_customer_account_result.zorphy.dart';

@ZorphyUnion()
abstract class $VerifyCustomerAccountResult {}

@ZorphyValue()
abstract class $VerifyCustomerAccountResult$CurrentUser
    implements $VerifyCustomerAccountResult {
  $CurrentUser get currentUser;
}

@ZorphyValue()
abstract class $VerifyCustomerAccountResult$MissingPasswordError
    implements $VerifyCustomerAccountResult {
  $MissingPasswordError get missingPasswordError;
}

@ZorphyValue()
abstract class $VerifyCustomerAccountResult$NativeAuthStrategyError
    implements $VerifyCustomerAccountResult {
  $NativeAuthStrategyError get nativeAuthStrategyError;
}

@ZorphyValue()
abstract class $VerifyCustomerAccountResult$PasswordAlreadySetError
    implements $VerifyCustomerAccountResult {
  $PasswordAlreadySetError get passwordAlreadySetError;
}

@ZorphyValue()
abstract class $VerifyCustomerAccountResult$PasswordValidationError
    implements $VerifyCustomerAccountResult {
  $PasswordValidationError get passwordValidationError;
}

@ZorphyValue()
abstract class $VerifyCustomerAccountResult$VerificationTokenExpiredError
    implements $VerifyCustomerAccountResult {
  $VerificationTokenExpiredError get verificationTokenExpiredError;
}

@ZorphyValue()
abstract class $VerifyCustomerAccountResult$VerificationTokenInvalidError
    implements $VerifyCustomerAccountResult {
  $VerificationTokenInvalidError get verificationTokenInvalidError;
}

ZorphyBoundaryResult<VerifyCustomerAccountResult>
decodeVerifyCustomerAccountResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'CurrentUser':
      return CurrentUser.fromWire(wire).fold(
        (value) => BoundaryOk<VerifyCustomerAccountResult>(
          VerifyCustomerAccountResultCurrentUser.fromTrusted(
            currentUser: value,
          ),
        ),
        (error) => BoundaryErr<VerifyCustomerAccountResult>(
          targetType: 'VerifyCustomerAccountResult',
          violations: error.violations,
        ),
      );
    case 'MissingPasswordError':
      return MissingPasswordError.fromWire(wire).fold(
        (value) => BoundaryOk<VerifyCustomerAccountResult>(
          VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
            missingPasswordError: value,
          ),
        ),
        (error) => BoundaryErr<VerifyCustomerAccountResult>(
          targetType: 'VerifyCustomerAccountResult',
          violations: error.violations,
        ),
      );
    case 'NativeAuthStrategyError':
      return NativeAuthStrategyError.fromWire(wire).fold(
        (value) => BoundaryOk<VerifyCustomerAccountResult>(
          VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
            nativeAuthStrategyError: value,
          ),
        ),
        (error) => BoundaryErr<VerifyCustomerAccountResult>(
          targetType: 'VerifyCustomerAccountResult',
          violations: error.violations,
        ),
      );
    case 'PasswordAlreadySetError':
      return PasswordAlreadySetError.fromWire(wire).fold(
        (value) => BoundaryOk<VerifyCustomerAccountResult>(
          VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
            passwordAlreadySetError: value,
          ),
        ),
        (error) => BoundaryErr<VerifyCustomerAccountResult>(
          targetType: 'VerifyCustomerAccountResult',
          violations: error.violations,
        ),
      );
    case 'PasswordValidationError':
      return PasswordValidationError.fromWire(wire).fold(
        (value) => BoundaryOk<VerifyCustomerAccountResult>(
          VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
            passwordValidationError: value,
          ),
        ),
        (error) => BoundaryErr<VerifyCustomerAccountResult>(
          targetType: 'VerifyCustomerAccountResult',
          violations: error.violations,
        ),
      );
    case 'VerificationTokenExpiredError':
      return VerificationTokenExpiredError.fromWire(wire).fold(
        (value) => BoundaryOk<VerifyCustomerAccountResult>(
          VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
            verificationTokenExpiredError: value,
          ),
        ),
        (error) => BoundaryErr<VerifyCustomerAccountResult>(
          targetType: 'VerifyCustomerAccountResult',
          violations: error.violations,
        ),
      );
    case 'VerificationTokenInvalidError':
      return VerificationTokenInvalidError.fromWire(wire).fold(
        (value) => BoundaryOk<VerifyCustomerAccountResult>(
          VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
            verificationTokenInvalidError: value,
          ),
        ),
        (error) => BoundaryErr<VerifyCustomerAccountResult>(
          targetType: 'VerifyCustomerAccountResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<VerifyCustomerAccountResult>(
        targetType: 'VerifyCustomerAccountResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of VerifyCustomerAccountResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
