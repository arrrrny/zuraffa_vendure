import '../entities/exports.dart';
import '../../vendure/token_manager.dart';
import '../repositories/auth_repository.dart';
import '../usecases/auth/authenticate_firebase_usecase.dart';
import '../usecases/auth/authenticate_usecase.dart';
import '../usecases/auth/get_token_firebase_usecase.dart';
import '../usecases/auth/get_token_usecase.dart';
import '../usecases/auth/login_usecase.dart';
import '../usecases/auth/logout_usecase.dart';
import '../usecases/auth/refresh_customer_verification_usecase.dart';
import '../usecases/auth/register_customer_account_usecase.dart';
import '../usecases/auth/request_password_reset_usecase.dart';
import '../usecases/auth/request_update_customer_email_address_usecase.dart';
import '../usecases/auth/reset_password_usecase.dart';
import '../usecases/auth/update_customer_email_address_usecase.dart';
import '../usecases/auth/update_customer_password_usecase.dart';
import '../usecases/auth/verify_customer_account_usecase.dart';

/// Authentication operations backed by the clean-architecture stack —
/// [AuthRepository] + the auth use cases (spec 001: the source SDK's
/// `AuthOperations` re-shape; the old group built the stack itself from a
/// bare GraphQLClient, the facade now wires it once).
///
/// Each method delegates to one auth use case; a failure propagates as the
/// datasource's own error (one error path, the datasource's).
class AuthOperations {
  AuthOperations(this._repository);

  final AuthRepository _repository;

  Future<AuthenticationResult> authenticate({
    required String username,
    required String password,
  }) async {
    return AuthenticateUseCase(_repository)
        .execute(AuthenticateParams(username: username, password: password));
  }

  Future<AuthenticationResult> authenticateFirebase({
    required String uid,
    required String jwt,
  }) async {
    return AuthenticateFirebaseUseCase(_repository)
        .execute(AuthenticateFirebaseParams(uid: uid, jwt: jwt));
  }

  Future<String?> getToken({
    required String username,
    required String password,
    String tokenName = 'vendure-auth-token',
  }) async {
    return GetTokenUseCase(_repository).execute(
      GetTokenParams(
        username: username,
        password: password,
        tokenName: tokenName,
      ),
    );
  }

  Future<String?> getTokenFirebase({
    required String uid,
    required String jwt,
    String tokenName = 'vendure-auth-token',
  }) async {
    return GetTokenFirebaseUseCase(
      _repository,
    ).execute(GetTokenFirebaseParams(uid: uid, jwt: jwt, tokenName: tokenName));
  }

  TokenFetcher get getTokenFetcher => (params) {
    return getToken(
      username: params['username'] as String,
      password: params['password'] as String,
      tokenName: params['tokenName'] as String? ?? 'vendure-auth-token',
    );
  };

  TokenFetcher get getTokenFirebaseFetcher => (params) {
    return getTokenFirebase(
      uid: params['uid'] as String,
      jwt: params['jwt'] as String,
      tokenName: params['tokenName'] as String? ?? 'vendure-auth-token',
    );
  };

  Future<NativeAuthenticationResult> login({
    required String username,
    required String password,
    bool? rememberMe,
  }) async {
    return LoginUseCase(_repository).execute(
      LoginParams(
        username: username,
        password: password,
        rememberMe: rememberMe,
      ),
    );
  }

  Future<Success> logout() async {
    return LogoutUseCase(_repository).execute();
  }

  Future<RegisterCustomerAccountResult> registerCustomerAccount({
    required RegisterCustomerInput input,
  }) async {
    return RegisterCustomerAccountUseCase(_repository)
        .execute(RegisterCustomerAccountParams(input: input));
  }

  Future<RefreshCustomerVerificationResult> refreshCustomerVerification({
    required String emailAddress,
  }) async {
    return RefreshCustomerVerificationUseCase(_repository)
        .execute(RefreshCustomerVerificationParams(emailAddress: emailAddress));
  }

  Future<VerifyCustomerAccountResult> verifyCustomerAccount({
    required String token,
    String? password,
  }) async {
    return VerifyCustomerAccountUseCase(_repository)
        .execute(VerifyCustomerAccountParams(token: token, password: password));
  }

  Future<UpdateCustomerPasswordResult> updateCustomerPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return UpdateCustomerPasswordUseCase(_repository).execute(
      UpdateCustomerPasswordParams(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );
  }

  Future<RequestUpdateCustomerEmailAddressResult>
  requestUpdateCustomerEmailAddress({
    required String password,
    required String newEmailAddress,
  }) async {
    return RequestUpdateCustomerEmailAddressUseCase(_repository).execute(
      RequestUpdateCustomerEmailAddressParams(
        password: password,
        newEmailAddress: newEmailAddress,
      ),
    );
  }

  Future<UpdateCustomerEmailAddressResult> updateCustomerEmailAddress({
    required String token,
  }) async {
    return UpdateCustomerEmailAddressUseCase(_repository)
        .execute(UpdateCustomerEmailAddressParams(token: token));
  }

  Future<RequestPasswordResetResult> requestPasswordReset({
    required String emailAddress,
  }) async {
    return RequestPasswordResetUseCase(_repository)
        .execute(RequestPasswordResetParams(emailAddress: emailAddress));
  }

  Future<ResetPasswordResult> resetPassword({
    required String token,
    required String password,
  }) async {
    return ResetPasswordUseCase(_repository)
        .execute(ResetPasswordParams(token: token, password: password));
  }
}
