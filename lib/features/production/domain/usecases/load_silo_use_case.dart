import '../../../../core/errors/api_result.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class LoadSiloUseCase {
  final ProductionSiloRepository _repository;

  LoadSiloUseCase(this._repository);

  Future<ApiResult<ProductionSilo>> call(int id) {
    return _repository.fetchSilo(id);
  }
}
