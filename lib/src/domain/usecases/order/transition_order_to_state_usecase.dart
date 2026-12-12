// Hand-written Vendure-specific params class (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/order_repository.dart';

class TransitionOrderToStateParams {
  final String state;
  const TransitionOrderToStateParams({required this.state});
}

class TransitionOrderToStateUseCase {
  final OrderRepository _repository;
  TransitionOrderToStateUseCase(this._repository);

  Future<TransitionOrderToStateResult> execute(
    TransitionOrderToStateParams params,
  ) {
    return _repository.transitionOrderToState(state: params.state);
  }
}
