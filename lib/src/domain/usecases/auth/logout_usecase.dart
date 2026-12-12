import '../../../domain/repositories/auth_repository.dart';
import '../../entities/exports.dart';

class LogoutUseCase {
  final AuthRepository _repository;

  LogoutUseCase(this._repository);

  Future<Success> execute() {
    return _repository.logout();
  }
}
