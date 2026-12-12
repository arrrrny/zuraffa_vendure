import '../../../domain/repositories/auth_repository.dart';

import '../../entities/exports.dart';

class AuthenticateParams {
  final String username;
  final String password;

  const AuthenticateParams({required this.username, required this.password});
}

class AuthenticateUseCase {
  final AuthRepository _repository;

  AuthenticateUseCase(this._repository);

  Future<AuthenticationResult> execute(AuthenticateParams params) {
    return _repository.authenticate(
      username: params.username,
      password: params.password,
    );
  }
}
