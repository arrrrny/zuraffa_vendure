import '../../../domain/repositories/auth_repository.dart';

import '../../entities/exports.dart';

class RefreshCustomerVerificationParams {
  final String emailAddress;

  const RefreshCustomerVerificationParams({required this.emailAddress});
}

class RefreshCustomerVerificationUseCase {
  final AuthRepository _repository;

  RefreshCustomerVerificationUseCase(this._repository);

  Future<RefreshCustomerVerificationResult> execute(
    RefreshCustomerVerificationParams params,
  ) {
    return _repository.refreshCustomerVerification(
      emailAddress: params.emailAddress,
    );
  }
}
