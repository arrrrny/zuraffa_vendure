import '../../../domain/repositories/auth_repository.dart';

import '../../entities/exports.dart';

class RegisterCustomerAccountParams {
  final RegisterCustomerInput input;

  const RegisterCustomerAccountParams({required this.input});
}

class RegisterCustomerAccountUseCase {
  final AuthRepository _repository;

  RegisterCustomerAccountUseCase(this._repository);

  Future<RegisterCustomerAccountResult> execute(
    RegisterCustomerAccountParams params,
  ) {
    return _repository.registerCustomerAccount(input: params.input);
  }
}
