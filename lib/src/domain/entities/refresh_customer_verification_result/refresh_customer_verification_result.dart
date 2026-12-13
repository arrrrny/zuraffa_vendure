import '../enums/error_code.dart';
import '../enum_wire.dart';
part 'refresh_customer_verification_result.json.dart';

sealed class RefreshCustomerVerificationResult {
  const RefreshCustomerVerificationResult._();

  factory RefreshCustomerVerificationResult.fromJson(
    Map<String, dynamic> json,
  ) {
    final runtimeType = json['runtimeType'] as String?;
    switch (runtimeType) {
      case 'nativeAuthStrategyError':
        // TODO(trust-boundary): handle BoundaryErr
        return NativeAuthStrategyError.fromJson(json);
      case 'success':
        // TODO(trust-boundary): handle BoundaryErr
        return Success.fromJson(json);
      default:
        throw ArgumentError(
          'Unknown RefreshCustomerVerificationResult variant: $runtimeType',
        );
    }
  }

  Map<String, dynamic> toJson();
}

class NativeAuthStrategyError extends RefreshCustomerVerificationResult {
  ErrorCode? errorCode;
  String? message;

  NativeAuthStrategyError({this.errorCode, this.message}) : super._();

  factory NativeAuthStrategyError.fromJson(Map<String, dynamic> json) =>
      _$NativeAuthStrategyErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$NativeAuthStrategyErrorToJson(this);
}

class Success extends RefreshCustomerVerificationResult {
  bool? success;

  Success({this.success}) : super._();

  factory Success.fromJson(Map<String, dynamic> json) =>
      _$SuccessFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$SuccessToJson(this);
}
