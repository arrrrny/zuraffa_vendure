import 'package:zorphy_annotation/zorphy_annotation.dart';

import './current_user.dart';
import './native_auth_strategy_error.dart';
import './not_verified_error.dart';
import './password_reset_token_expired_error.dart';
import './password_reset_token_invalid_error.dart';
import './password_validation_error.dart';
part 'reset_password_result.zorphy.dart';

@ZorphyUnion()
abstract class $ResetPasswordResult {}

@ZorphyValue()
abstract class $ResetPasswordResult$CurrentUser
    implements $ResetPasswordResult {
  $CurrentUser get currentUser;
}

@ZorphyValue()
abstract class $ResetPasswordResult$NativeAuthStrategyError
    implements $ResetPasswordResult {
  $NativeAuthStrategyError get nativeAuthStrategyError;
}

@ZorphyValue()
abstract class $ResetPasswordResult$NotVerifiedError
    implements $ResetPasswordResult {
  $NotVerifiedError get notVerifiedError;
}

@ZorphyValue()
abstract class $ResetPasswordResult$PasswordResetTokenExpiredError
    implements $ResetPasswordResult {
  $PasswordResetTokenExpiredError get passwordResetTokenExpiredError;
}

@ZorphyValue()
abstract class $ResetPasswordResult$PasswordResetTokenInvalidError
    implements $ResetPasswordResult {
  $PasswordResetTokenInvalidError get passwordResetTokenInvalidError;
}

@ZorphyValue()
abstract class $ResetPasswordResult$PasswordValidationError
    implements $ResetPasswordResult {
  $PasswordValidationError get passwordValidationError;
}

ZorphyBoundaryResult<ResetPasswordResult>
decodeResetPasswordResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'CurrentUser':
      return CurrentUser.fromWire(wire).fold(
        (value) => BoundaryOk<ResetPasswordResult>(
          ResetPasswordResultCurrentUser.fromTrusted(currentUser: value),
        ),
        (error) => BoundaryErr<ResetPasswordResult>(
          targetType: 'ResetPasswordResult',
          violations: error.violations,
        ),
      );
    case 'NativeAuthStrategyError':
      return NativeAuthStrategyError.fromWire(wire).fold(
        (value) => BoundaryOk<ResetPasswordResult>(
          ResetPasswordResultNativeAuthStrategyError.fromTrusted(
            nativeAuthStrategyError: value,
          ),
        ),
        (error) => BoundaryErr<ResetPasswordResult>(
          targetType: 'ResetPasswordResult',
          violations: error.violations,
        ),
      );
    case 'NotVerifiedError':
      return NotVerifiedError.fromWire(wire).fold(
        (value) => BoundaryOk<ResetPasswordResult>(
          ResetPasswordResultNotVerifiedError.fromTrusted(
            notVerifiedError: value,
          ),
        ),
        (error) => BoundaryErr<ResetPasswordResult>(
          targetType: 'ResetPasswordResult',
          violations: error.violations,
        ),
      );
    case 'PasswordResetTokenExpiredError':
      return PasswordResetTokenExpiredError.fromWire(wire).fold(
        (value) => BoundaryOk<ResetPasswordResult>(
          ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted(
            passwordResetTokenExpiredError: value,
          ),
        ),
        (error) => BoundaryErr<ResetPasswordResult>(
          targetType: 'ResetPasswordResult',
          violations: error.violations,
        ),
      );
    case 'PasswordResetTokenInvalidError':
      return PasswordResetTokenInvalidError.fromWire(wire).fold(
        (value) => BoundaryOk<ResetPasswordResult>(
          ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted(
            passwordResetTokenInvalidError: value,
          ),
        ),
        (error) => BoundaryErr<ResetPasswordResult>(
          targetType: 'ResetPasswordResult',
          violations: error.violations,
        ),
      );
    case 'PasswordValidationError':
      return PasswordValidationError.fromWire(wire).fold(
        (value) => BoundaryOk<ResetPasswordResult>(
          ResetPasswordResultPasswordValidationError.fromTrusted(
            passwordValidationError: value,
          ),
        ),
        (error) => BoundaryErr<ResetPasswordResult>(
          targetType: 'ResetPasswordResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<ResetPasswordResult>(
        targetType: 'ResetPasswordResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of ResetPasswordResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
