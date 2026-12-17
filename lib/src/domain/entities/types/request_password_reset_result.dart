import 'package:zorphy_annotation/zorphy_annotation.dart';

import './native_auth_strategy_error.dart';
import './success.dart';
part 'request_password_reset_result.zorphy.dart';

@ZorphyUnion()
abstract class $RequestPasswordResetResult {}

@ZorphyValue()
abstract class $RequestPasswordResetResult$NativeAuthStrategyError
    implements $RequestPasswordResetResult {
  $NativeAuthStrategyError get nativeAuthStrategyError;
}

@ZorphyValue()
abstract class $RequestPasswordResetResult$Success
    implements $RequestPasswordResetResult {
  $Success get success;
}

ZorphyBoundaryResult<RequestPasswordResetResult>
decodeRequestPasswordResetResultFromGraphqlWire(Map<String, Object?> wire) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'NativeAuthStrategyError':
      return NativeAuthStrategyError.fromWire(wire).fold(
        (value) => BoundaryOk<RequestPasswordResetResult>(
          RequestPasswordResetResultNativeAuthStrategyError.fromTrusted(
            nativeAuthStrategyError: value,
          ),
        ),
        (error) => BoundaryErr<RequestPasswordResetResult>(
          targetType: 'RequestPasswordResetResult',
          violations: error.violations,
        ),
      );
    case 'Success':
      return Success.fromWire(wire).fold(
        (value) => BoundaryOk<RequestPasswordResetResult>(
          RequestPasswordResetResultSuccess.fromTrusted(success: value),
        ),
        (error) => BoundaryErr<RequestPasswordResetResult>(
          targetType: 'RequestPasswordResetResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<RequestPasswordResetResult>(
        targetType: 'RequestPasswordResetResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of RequestPasswordResetResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
