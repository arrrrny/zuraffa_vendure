import '../current_user_channel/current_user_channel.dart';
import '../enums/error_code.dart';
import '../enum_wire.dart';
part 'reset_password_result.json.dart';

sealed class ResetPasswordResult {
  const ResetPasswordResult._();

  factory ResetPasswordResult.fromJson(Map<String, dynamic> json) {
    final runtimeType = json['runtimeType'] as String?;
    switch (runtimeType) {
      case 'currentUser':
        // TODO(trust-boundary): handle BoundaryErr
        return CurrentUser.fromJson(json);
      case 'nativeAuthStrategyError':
        // TODO(trust-boundary): handle BoundaryErr
        return NativeAuthStrategyError.fromJson(json);
      case 'notVerifiedError':
        // TODO(trust-boundary): handle BoundaryErr
        return NotVerifiedError.fromJson(json);
      case 'passwordResetTokenExpiredError':
        // TODO(trust-boundary): handle BoundaryErr
        return PasswordResetTokenExpiredError.fromJson(json);
      case 'passwordResetTokenInvalidError':
        // TODO(trust-boundary): handle BoundaryErr
        return PasswordResetTokenInvalidError.fromJson(json);
      case 'passwordValidationError':
        // TODO(trust-boundary): handle BoundaryErr
        return PasswordValidationError.fromJson(json);
      default:
        throw ArgumentError(
          'Unknown ResetPasswordResult variant: $runtimeType',
        );
    }
  }

  Map<String, dynamic> toJson();
}

class CurrentUser extends ResetPasswordResult {
  List<CurrentUserChannel>? channels;
  String? id;
  String? identifier;

  CurrentUser({this.channels, this.id, this.identifier}) : super._();

  factory CurrentUser.fromJson(Map<String, dynamic> json) =>
      _$CurrentUserFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$CurrentUserToJson(this);
}

class NativeAuthStrategyError extends ResetPasswordResult {
  ErrorCode? errorCode;
  String? message;

  NativeAuthStrategyError({this.errorCode, this.message}) : super._();

  factory NativeAuthStrategyError.fromJson(Map<String, dynamic> json) =>
      _$NativeAuthStrategyErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$NativeAuthStrategyErrorToJson(this);
}

class NotVerifiedError extends ResetPasswordResult {
  ErrorCode? errorCode;
  String? message;

  NotVerifiedError({this.errorCode, this.message}) : super._();

  factory NotVerifiedError.fromJson(Map<String, dynamic> json) =>
      _$NotVerifiedErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$NotVerifiedErrorToJson(this);
}

class PasswordResetTokenExpiredError extends ResetPasswordResult {
  ErrorCode? errorCode;
  String? message;

  PasswordResetTokenExpiredError({this.errorCode, this.message}) : super._();

  factory PasswordResetTokenExpiredError.fromJson(Map<String, dynamic> json) =>
      _$PasswordResetTokenExpiredErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$PasswordResetTokenExpiredErrorToJson(this);
}

class PasswordResetTokenInvalidError extends ResetPasswordResult {
  ErrorCode? errorCode;
  String? message;

  PasswordResetTokenInvalidError({this.errorCode, this.message}) : super._();

  factory PasswordResetTokenInvalidError.fromJson(Map<String, dynamic> json) =>
      _$PasswordResetTokenInvalidErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$PasswordResetTokenInvalidErrorToJson(this);
}

class PasswordValidationError extends ResetPasswordResult {
  ErrorCode? errorCode;
  String? message;
  String? validationErrorMessage;

  PasswordValidationError({
    this.errorCode,
    this.message,
    this.validationErrorMessage,
  }) : super._();

  factory PasswordValidationError.fromJson(Map<String, dynamic> json) =>
      _$PasswordValidationErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$PasswordValidationErrorToJson(this);
}
