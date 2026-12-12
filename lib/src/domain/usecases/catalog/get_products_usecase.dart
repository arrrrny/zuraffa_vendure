// Scaffolded by zfa — Vendure-specific params (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/catalog_repository.dart';

class GetProductsParams {
  final ProductListOptions? options;
  const GetProductsParams({this.options});
}

class GetProductsUseCase {
  final CatalogRepository _repository;
  GetProductsUseCase(this._repository);

  Future<ProductList> execute(GetProductsParams params) {
    return _repository.getProducts(options: params.options);
  }
}
