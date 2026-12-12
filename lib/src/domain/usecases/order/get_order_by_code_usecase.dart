// Hand-written Vendure-specific params class (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/order_repository.dart';

class GetOrderByCodeParams {
  final String code;
  const GetOrderByCodeParams({required this.code});
}

class GetOrderByCodeUseCase {
  final OrderRepository _repository;
  GetOrderByCodeUseCase(this._repository);

  Future<Order> execute(GetOrderByCodeParams params) {
    return _repository.getOrderByCode(code: params.code);
  }
}
