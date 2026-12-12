// Hand-written Vendure-specific params class (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/catalog_repository.dart';

class SearchCatalogParams {
  final SearchInput input;
  const SearchCatalogParams({required this.input});
}

class SearchCatalogUseCase {
  final CatalogRepository _repository;
  SearchCatalogUseCase(this._repository);

  Future<SearchResponse> execute(SearchCatalogParams params) {
    return _repository.searchCatalog(input: params.input);
  }
}
