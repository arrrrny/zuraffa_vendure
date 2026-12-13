// Scaffolded by zfa — Vendure-specific params (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/customer_repository.dart';

class GetActiveCustomerUseCase {
  final CustomerRepository _repository;
  GetActiveCustomerUseCase(this._repository);

  Future<Customer?> execute() {
    return _repository.getActiveCustomer();
  }
}
