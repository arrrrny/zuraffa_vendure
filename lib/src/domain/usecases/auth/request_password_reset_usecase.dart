import '../../../domain/repositories/auth_repository.dart';

import '../../entities/exports.dart';

class RequestPasswordResetParams {
  final String emailAddress;

  const RequestPasswordResetParams({required this.emailAddress});
}

class RequestPasswordResetUseCase {
  final AuthRepository _repository;

  RequestPasswordResetUseCase(this._repository);

  Future<RequestPasswordResetResult> execute(
    RequestPasswordResetParams params,
  ) {
    return _repository.requestPasswordReset(emailAddress: params.emailAddress);
  }
}
