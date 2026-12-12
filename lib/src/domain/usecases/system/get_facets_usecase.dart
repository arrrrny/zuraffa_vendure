// Hand-written Vendure-specific params class (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/system_repository.dart';

class GetFacetsParams {
  final FacetListOptions? options;
  const GetFacetsParams({this.options});
}

class GetFacetsUseCase {
  final SystemRepository _repository;
  GetFacetsUseCase(this._repository);

  Future<FacetList> execute(GetFacetsParams params) {
    return _repository.getFacets(options: params.options);
  }
}
