import 'package:zorphy_annotation/zorphy_annotation.dart';

import './current_user.dart';
import './invalid_credentials_error.dart';
import './not_verified_error.dart';
part 'authentication_result.zorphy.dart';

@ZorphyUnion()
abstract class $AuthenticationResult {}

@ZorphyValue()
abstract class $AuthenticationResult$CurrentUser
    implements $AuthenticationResult {
  $CurrentUser get currentUser;
}

@ZorphyValue()
abstract class $AuthenticationResult$InvalidCredentialsError
    implements $AuthenticationResult {
  $InvalidCredentialsError get invalidCredentialsError;
}

@ZorphyValue()
abstract class $AuthenticationResult$NotVerifiedError
    implements $AuthenticationResult {
  $NotVerifiedError get notVerifiedError;
}

ZorphyBoundaryResult<AuthenticationResult>
decodeAuthenticationResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'CurrentUser':
      return CurrentUser.fromWire(wire).fold(
        (value) => BoundaryOk<AuthenticationResult>(
          AuthenticationResultCurrentUser.fromTrusted(currentUser: value),
        ),
        (error) => BoundaryErr<AuthenticationResult>(
          targetType: 'AuthenticationResult',
          violations: error.violations,
        ),
      );
    case 'InvalidCredentialsError':
      return InvalidCredentialsError.fromWire(wire).fold(
        (value) => BoundaryOk<AuthenticationResult>(
          AuthenticationResultInvalidCredentialsError.fromTrusted(
            invalidCredentialsError: value,
          ),
        ),
        (error) => BoundaryErr<AuthenticationResult>(
          targetType: 'AuthenticationResult',
          violations: error.violations,
        ),
      );
    case 'NotVerifiedError':
      return NotVerifiedError.fromWire(wire).fold(
        (value) => BoundaryOk<AuthenticationResult>(
          AuthenticationResultNotVerifiedError.fromTrusted(
            notVerifiedError: value,
          ),
        ),
        (error) => BoundaryErr<AuthenticationResult>(
          targetType: 'AuthenticationResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<AuthenticationResult>(
        targetType: 'AuthenticationResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of AuthenticationResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
