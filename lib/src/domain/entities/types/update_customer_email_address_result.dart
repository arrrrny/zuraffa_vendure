import 'package:zorphy_annotation/zorphy_annotation.dart';

import './identifier_change_token_expired_error.dart';
import './identifier_change_token_invalid_error.dart';
import './native_auth_strategy_error.dart';
import './success.dart';
part 'update_customer_email_address_result.zorphy.dart';

@ZorphyUnion()
abstract class $UpdateCustomerEmailAddressResult {}

@ZorphyValue()
abstract class $UpdateCustomerEmailAddressResult$IdentifierChangeTokenExpiredError
    implements $UpdateCustomerEmailAddressResult {
  $IdentifierChangeTokenExpiredError get identifierChangeTokenExpiredError;
}

@ZorphyValue()
abstract class $UpdateCustomerEmailAddressResult$IdentifierChangeTokenInvalidError
    implements $UpdateCustomerEmailAddressResult {
  $IdentifierChangeTokenInvalidError get identifierChangeTokenInvalidError;
}

@ZorphyValue()
abstract class $UpdateCustomerEmailAddressResult$NativeAuthStrategyError
    implements $UpdateCustomerEmailAddressResult {
  $NativeAuthStrategyError get nativeAuthStrategyError;
}

@ZorphyValue()
abstract class $UpdateCustomerEmailAddressResult$Success
    implements $UpdateCustomerEmailAddressResult {
  $Success get success;
}

ZorphyBoundaryResult<UpdateCustomerEmailAddressResult>
decodeUpdateCustomerEmailAddressResultFromGraphqlWire(
  Map<String, Object?> wire,
) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'IdentifierChangeTokenExpiredError':
      return IdentifierChangeTokenExpiredError.fromWire(wire).fold(
        (value) => BoundaryOk<UpdateCustomerEmailAddressResult>(
          UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromTrusted(
            identifierChangeTokenExpiredError: value,
          ),
        ),
        (error) => BoundaryErr<UpdateCustomerEmailAddressResult>(
          targetType: 'UpdateCustomerEmailAddressResult',
          violations: error.violations,
        ),
      );
    case 'IdentifierChangeTokenInvalidError':
      return IdentifierChangeTokenInvalidError.fromWire(wire).fold(
        (value) => BoundaryOk<UpdateCustomerEmailAddressResult>(
          UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromTrusted(
            identifierChangeTokenInvalidError: value,
          ),
        ),
        (error) => BoundaryErr<UpdateCustomerEmailAddressResult>(
          targetType: 'UpdateCustomerEmailAddressResult',
          violations: error.violations,
        ),
      );
    case 'NativeAuthStrategyError':
      return NativeAuthStrategyError.fromWire(wire).fold(
        (value) => BoundaryOk<UpdateCustomerEmailAddressResult>(
          UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
            nativeAuthStrategyError: value,
          ),
        ),
        (error) => BoundaryErr<UpdateCustomerEmailAddressResult>(
          targetType: 'UpdateCustomerEmailAddressResult',
          violations: error.violations,
        ),
      );
    case 'Success':
      return Success.fromWire(wire).fold(
        (value) => BoundaryOk<UpdateCustomerEmailAddressResult>(
          UpdateCustomerEmailAddressResultSuccess.fromTrusted(success: value),
        ),
        (error) => BoundaryErr<UpdateCustomerEmailAddressResult>(
          targetType: 'UpdateCustomerEmailAddressResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<UpdateCustomerEmailAddressResult>(
        targetType: 'UpdateCustomerEmailAddressResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of UpdateCustomerEmailAddressResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
