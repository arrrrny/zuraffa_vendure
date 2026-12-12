// Hand-written Vendure-specific params class (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/catalog_repository.dart';

class GetProductBySlugParams {
  final String slug;
  const GetProductBySlugParams({required this.slug});
}

class GetProductBySlugUseCase {
  final CatalogRepository _repository;
  GetProductBySlugUseCase(this._repository);

  Future<Product> execute(GetProductBySlugParams params) {
    return _repository.getProductBySlug(slug: params.slug);
  }
}
