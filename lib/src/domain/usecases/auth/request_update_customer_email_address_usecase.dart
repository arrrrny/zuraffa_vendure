import '../../../domain/repositories/auth_repository.dart';

import '../../entities/exports.dart';

class RequestUpdateCustomerEmailAddressParams {
  final String password;
  final String newEmailAddress;

  const RequestUpdateCustomerEmailAddressParams({
    required this.password,
    required this.newEmailAddress,
  });
}

class RequestUpdateCustomerEmailAddressUseCase {
  final AuthRepository _repository;

  RequestUpdateCustomerEmailAddressUseCase(this._repository);

  Future<RequestUpdateCustomerEmailAddressResult> execute(
    RequestUpdateCustomerEmailAddressParams params,
  ) {
    return _repository.requestUpdateCustomerEmailAddress(
      password: params.password,
      newEmailAddress: params.newEmailAddress,
    );
  }
}
