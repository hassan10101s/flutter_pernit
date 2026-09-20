import '../../../../core/errors/api_result.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class UpdateSiloUseCase {
  final ProductionSiloRepository _repository;

  UpdateSiloUseCase(this._repository);

  Future<ApiResult<ProductionSilo>> call(int id, ProductionSiloDraft draft) {
    return _repository.updateSilo(id, draft);
  }
}
