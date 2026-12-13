// Scaffolded by zfa — Vendure-specific params (T036)
import '../../entities/exports.dart';
import '../../../domain/repositories/system_repository.dart';

class GetAvailableCountriesUseCase {
  final SystemRepository _repository;
  GetAvailableCountriesUseCase(this._repository);

  Future<List<Country>> execute() {
    return _repository.getAvailableCountries();
  }
}
