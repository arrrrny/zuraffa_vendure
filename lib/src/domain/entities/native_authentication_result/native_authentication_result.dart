import '../current_user_channel/current_user_channel.dart';
import '../enums/error_code.dart';
import '../enum_wire.dart';
part 'native_authentication_result.json.dart';

sealed class NativeAuthenticationResult {
  const NativeAuthenticationResult._();

  factory NativeAuthenticationResult.fromJson(Map<String, dynamic> json) {
    final runtimeType = json['runtimeType'] as String?;
    switch (runtimeType) {
      case 'currentUser':
        // TODO(trust-boundary): handle BoundaryErr
        return CurrentUser.fromJson(json);
      case 'invalidCredentialsError':
        // TODO(trust-boundary): handle BoundaryErr
        return InvalidCredentialsError.fromJson(json);
      case 'nativeAuthStrategyError':
        // TODO(trust-boundary): handle BoundaryErr
        return NativeAuthStrategyError.fromJson(json);
      case 'notVerifiedError':
        // TODO(trust-boundary): handle BoundaryErr
        return NotVerifiedError.fromJson(json);
      default:
        throw ArgumentError(
          'Unknown NativeAuthenticationResult variant: $runtimeType',
        );
    }
  }

  Map<String, dynamic> toJson();
}

class CurrentUser extends NativeAuthenticationResult {
  List<CurrentUserChannel>? channels;
  String? id;
  String? identifier;

  CurrentUser({this.channels, this.id, this.identifier}) : super._();

  factory CurrentUser.fromJson(Map<String, dynamic> json) =>
      _$CurrentUserFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$CurrentUserToJson(this);
}

class InvalidCredentialsError extends NativeAuthenticationResult {
  String? authenticationError;
  ErrorCode? errorCode;
  String? message;

  InvalidCredentialsError({
    this.authenticationError,
    this.errorCode,
    this.message,
  }) : super._();

  factory InvalidCredentialsError.fromJson(Map<String, dynamic> json) =>
      _$InvalidCredentialsErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$InvalidCredentialsErrorToJson(this);
}

class NativeAuthStrategyError extends NativeAuthenticationResult {
  ErrorCode? errorCode;
  String? message;

  NativeAuthStrategyError({this.errorCode, this.message}) : super._();

  factory NativeAuthStrategyError.fromJson(Map<String, dynamic> json) =>
      _$NativeAuthStrategyErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$NativeAuthStrategyErrorToJson(this);
}

class NotVerifiedError extends NativeAuthenticationResult {
  ErrorCode? errorCode;
  String? message;

  NotVerifiedError({this.errorCode, this.message}) : super._();

  factory NotVerifiedError.fromJson(Map<String, dynamic> json) =>
      _$NotVerifiedErrorFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$NotVerifiedErrorToJson(this);
}
