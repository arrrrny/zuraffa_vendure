// Scaffolded by zfa — Vendure-specific params (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/order_repository.dart';

class GetActiveOrderUseCase {
  final OrderRepository _repository;
  GetActiveOrderUseCase(this._repository);

  Future<Order?> execute() {
    return _repository.getActiveOrder();
  }
}
