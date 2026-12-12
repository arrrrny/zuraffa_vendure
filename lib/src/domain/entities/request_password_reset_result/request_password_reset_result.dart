import '../enums/error_code.dart';
import '../enum_wire.dart';
part 'request_password_reset_result.json.dart';

sealed class RequestPasswordResetResult {
  const RequestPasswordResetResult._();

  factory RequestPasswordResetResult.fromJson(Map<String, dynamic> json) {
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
          'Unknown RequestPasswordResetResult variant: $runtimeType',
        );
    }
  }

  Map<String, dynamic> toJson();
}

class NativeAuthStrategyError extends RequestPasswordResetResult {
  ErrorCode? errorCode;
  String? message;

  NativeAuthStrategyError({this.errorCode, this.message}) : super._();

  factory NativeAuthStrategyError.fromJson(Map<String, dynamic> json) =>
      _$NativeAuthStrategyErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$NativeAuthStrategyErrorToJson(this);
}

class Success extends RequestPasswordResetResult {
  bool? success;

  Success({this.success}) : super._();

  factory Success.fromJson(Map<String, dynamic> json) =>
      _$SuccessFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$SuccessToJson(this);
}
