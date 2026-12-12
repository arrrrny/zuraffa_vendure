import '../enums/error_code.dart';
import '../enum_wire.dart';
part 'update_customer_email_address_result.json.dart';

sealed class UpdateCustomerEmailAddressResult {
  const UpdateCustomerEmailAddressResult._();

  factory UpdateCustomerEmailAddressResult.fromJson(Map<String, dynamic> json) {
    final runtimeType = json['runtimeType'] as String?;
    switch (runtimeType) {
      case 'identifierChangeTokenExpiredError':
        // TODO(trust-boundary): handle BoundaryErr
        return IdentifierChangeTokenExpiredError.fromJson(json);
      case 'identifierChangeTokenInvalidError':
        // TODO(trust-boundary): handle BoundaryErr
        return IdentifierChangeTokenInvalidError.fromJson(json);
      case 'nativeAuthStrategyError':
        // TODO(trust-boundary): handle BoundaryErr
        return NativeAuthStrategyError.fromJson(json);
      case 'success':
        // TODO(trust-boundary): handle BoundaryErr
        return Success.fromJson(json);
      default:
        throw ArgumentError(
          'Unknown UpdateCustomerEmailAddressResult variant: $runtimeType',
        );
    }
  }

  Map<String, dynamic> toJson();
}

class IdentifierChangeTokenExpiredError
    extends UpdateCustomerEmailAddressResult {
  ErrorCode? errorCode;
  String? message;

  IdentifierChangeTokenExpiredError({this.errorCode, this.message}) : super._();

  factory IdentifierChangeTokenExpiredError.fromJson(
    Map<String, dynamic> json,
  ) => _$IdentifierChangeTokenExpiredErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() =>
      _$IdentifierChangeTokenExpiredErrorToJson(this);
}

class IdentifierChangeTokenInvalidError
    extends UpdateCustomerEmailAddressResult {
  ErrorCode? errorCode;
  String? message;

  IdentifierChangeTokenInvalidError({this.errorCode, this.message}) : super._();

  factory IdentifierChangeTokenInvalidError.fromJson(
    Map<String, dynamic> json,
  ) => _$IdentifierChangeTokenInvalidErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() =>
      _$IdentifierChangeTokenInvalidErrorToJson(this);
}

class NativeAuthStrategyError extends UpdateCustomerEmailAddressResult {
  ErrorCode? errorCode;
  String? message;

  NativeAuthStrategyError({this.errorCode, this.message}) : super._();

  factory NativeAuthStrategyError.fromJson(Map<String, dynamic> json) =>
      _$NativeAuthStrategyErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$NativeAuthStrategyErrorToJson(this);
}

class Success extends UpdateCustomerEmailAddressResult {
  bool? success;

  Success({this.success}) : super._();

  factory Success.fromJson(Map<String, dynamic> json) =>
      _$SuccessFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$SuccessToJson(this);
}
