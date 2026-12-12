import '../../../domain/repositories/auth_repository.dart';

import '../../entities/exports.dart';

class VerifyCustomerAccountParams {
  final String token;
  final String? password;

  const VerifyCustomerAccountParams({required this.token, this.password});
}

class VerifyCustomerAccountUseCase {
  final AuthRepository _repository;

  VerifyCustomerAccountUseCase(this._repository);

  Future<VerifyCustomerAccountResult> execute(
    VerifyCustomerAccountParams params,
  ) {
    return _repository.verifyCustomerAccount(
      token: params.token,
      password: params.password,
    );
  }
}
