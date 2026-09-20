import '../../../../core/errors/api_result.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class LoadSiloMovementsUseCase {
  final ProductionSiloRepository _repository;

  LoadSiloMovementsUseCase(this._repository);

  Future<ApiResult<List<SiloMovement>>> call(int siloId, {int page = 1}) {
    return _repository.fetchMovements(siloId, page: page);
  }
}
