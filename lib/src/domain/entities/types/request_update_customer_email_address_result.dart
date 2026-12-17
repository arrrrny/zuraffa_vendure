import 'package:zorphy_annotation/zorphy_annotation.dart';

import './email_address_conflict_error.dart';
import './invalid_credentials_error.dart';
import './native_auth_strategy_error.dart';
import './success.dart';
part 'request_update_customer_email_address_result.zorphy.dart';

@ZorphyUnion()
abstract class $RequestUpdateCustomerEmailAddressResult {}

@ZorphyValue()
abstract class $RequestUpdateCustomerEmailAddressResult$EmailAddressConflictError
    implements $RequestUpdateCustomerEmailAddressResult {
  $EmailAddressConflictError get emailAddressConflictError;
}

@ZorphyValue()
abstract class $RequestUpdateCustomerEmailAddressResult$InvalidCredentialsError
    implements $RequestUpdateCustomerEmailAddressResult {
  $InvalidCredentialsError get invalidCredentialsError;
}

@ZorphyValue()
abstract class $RequestUpdateCustomerEmailAddressResult$NativeAuthStrategyError
    implements $RequestUpdateCustomerEmailAddressResult {
  $NativeAuthStrategyError get nativeAuthStrategyError;
}

@ZorphyValue()
abstract class $RequestUpdateCustomerEmailAddressResult$Success
    implements $RequestUpdateCustomerEmailAddressResult {
  $Success get success;
}

ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResult>
decodeRequestUpdateCustomerEmailAddressResultFromGraphqlWire(
  Map<String, Object?> wire,
) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'EmailAddressConflictError':
      return EmailAddressConflictError.fromWire(wire).fold(
        (value) => BoundaryOk<RequestUpdateCustomerEmailAddressResult>(
          RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromTrusted(
            emailAddressConflictError: value,
          ),
        ),
        (error) => BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
          targetType: 'RequestUpdateCustomerEmailAddressResult',
          violations: error.violations,
        ),
      );
    case 'InvalidCredentialsError':
      return InvalidCredentialsError.fromWire(wire).fold(
        (value) => BoundaryOk<RequestUpdateCustomerEmailAddressResult>(
          RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromTrusted(
            invalidCredentialsError: value,
          ),
        ),
        (error) => BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
          targetType: 'RequestUpdateCustomerEmailAddressResult',
          violations: error.violations,
        ),
      );
    case 'NativeAuthStrategyError':
      return NativeAuthStrategyError.fromWire(wire).fold(
        (value) => BoundaryOk<RequestUpdateCustomerEmailAddressResult>(
          RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
            nativeAuthStrategyError: value,
          ),
        ),
        (error) => BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
          targetType: 'RequestUpdateCustomerEmailAddressResult',
          violations: error.violations,
        ),
      );
    case 'Success':
      return Success.fromWire(wire).fold(
        (value) => BoundaryOk<RequestUpdateCustomerEmailAddressResult>(
          RequestUpdateCustomerEmailAddressResultSuccess.fromTrusted(
            success: value,
          ),
        ),
        (error) => BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
          targetType: 'RequestUpdateCustomerEmailAddressResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
        targetType: 'RequestUpdateCustomerEmailAddressResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected:
                'a known member of RequestUpdateCustomerEmailAddressResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
