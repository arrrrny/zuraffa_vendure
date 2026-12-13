// Hand-written Vendure-specific params class (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/customer_repository.dart';

class UpdateCustomerParams {
  final UpdateCustomerInput input;
  const UpdateCustomerParams({required this.input});
}

class UpdateCustomerUseCase {
  final CustomerRepository _repository;
  UpdateCustomerUseCase(this._repository);

  Future<Customer> execute(UpdateCustomerParams params) {
    return _repository.updateCustomer(input: params.input);
  }
}
