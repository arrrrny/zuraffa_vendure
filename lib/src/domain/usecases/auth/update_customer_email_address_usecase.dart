import '../../../domain/repositories/auth_repository.dart';

import '../../entities/exports.dart';

class UpdateCustomerEmailAddressParams {
  final String token;

  const UpdateCustomerEmailAddressParams({required this.token});
}

class UpdateCustomerEmailAddressUseCase {
  final AuthRepository _repository;

  UpdateCustomerEmailAddressUseCase(this._repository);

  Future<UpdateCustomerEmailAddressResult> execute(
    UpdateCustomerEmailAddressParams params,
  ) {
    return _repository.updateCustomerEmailAddress(token: params.token);
  }
}
