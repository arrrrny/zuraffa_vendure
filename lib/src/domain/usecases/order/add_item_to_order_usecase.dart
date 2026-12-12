// Hand-written Vendure-specific params class (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/order_repository.dart';

class AddItemToOrderParams {
  final String productVariantId;
  final int quantity;
  const AddItemToOrderParams({
    required this.productVariantId,
    required this.quantity,
  });
}

class AddItemToOrderUseCase {
  final OrderRepository _repository;
  AddItemToOrderUseCase(this._repository);

  Future<UpdateOrderItemsResult> execute(AddItemToOrderParams params) {
    return _repository.addItemToOrder(
      productVariantId: params.productVariantId,
      quantity: params.quantity,
    );
  }
}
