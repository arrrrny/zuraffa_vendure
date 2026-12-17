import 'package:zorphy_annotation/zorphy_annotation.dart';

import './current_user.dart';
import './invalid_credentials_error.dart';
import './native_auth_strategy_error.dart';
import './not_verified_error.dart';
part 'native_authentication_result.zorphy.dart';

@ZorphyUnion()
abstract class $NativeAuthenticationResult {}

@ZorphyValue()
abstract class $NativeAuthenticationResult$CurrentUser
    implements $NativeAuthenticationResult {
  $CurrentUser get currentUser;
}

@ZorphyValue()
abstract class $NativeAuthenticationResult$InvalidCredentialsError
    implements $NativeAuthenticationResult {
  $InvalidCredentialsError get invalidCredentialsError;
}

@ZorphyValue()
abstract class $NativeAuthenticationResult$NativeAuthStrategyError
    implements $NativeAuthenticationResult {
  $NativeAuthStrategyError get nativeAuthStrategyError;
}

@ZorphyValue()
abstract class $NativeAuthenticationResult$NotVerifiedError
    implements $NativeAuthenticationResult {
  $NotVerifiedError get notVerifiedError;
}

ZorphyBoundaryResult<NativeAuthenticationResult>
decodeNativeAuthenticationResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'CurrentUser':
      return CurrentUser.fromWire(wire).fold(
        (value) => BoundaryOk<NativeAuthenticationResult>(
          NativeAuthenticationResultCurrentUser.fromTrusted(currentUser: value),
        ),
        (error) => BoundaryErr<NativeAuthenticationResult>(
          targetType: 'NativeAuthenticationResult',
          violations: error.violations,
        ),
      );
    case 'InvalidCredentialsError':
      return InvalidCredentialsError.fromWire(wire).fold(
        (value) => BoundaryOk<NativeAuthenticationResult>(
          NativeAuthenticationResultInvalidCredentialsError.fromTrusted(
            invalidCredentialsError: value,
          ),
        ),
        (error) => BoundaryErr<NativeAuthenticationResult>(
          targetType: 'NativeAuthenticationResult',
          violations: error.violations,
        ),
      );
    case 'NativeAuthStrategyError':
      return NativeAuthStrategyError.fromWire(wire).fold(
        (value) => BoundaryOk<NativeAuthenticationResult>(
          NativeAuthenticationResultNativeAuthStrategyError.fromTrusted(
            nativeAuthStrategyError: value,
          ),
        ),
        (error) => BoundaryErr<NativeAuthenticationResult>(
          targetType: 'NativeAuthenticationResult',
          violations: error.violations,
        ),
      );
    case 'NotVerifiedError':
      return NotVerifiedError.fromWire(wire).fold(
        (value) => BoundaryOk<NativeAuthenticationResult>(
          NativeAuthenticationResultNotVerifiedError.fromTrusted(
            notVerifiedError: value,
          ),
        ),
        (error) => BoundaryErr<NativeAuthenticationResult>(
          targetType: 'NativeAuthenticationResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<NativeAuthenticationResult>(
        targetType: 'NativeAuthenticationResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of NativeAuthenticationResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
