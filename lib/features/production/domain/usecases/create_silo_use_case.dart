import '../../../../core/errors/api_result.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class CreateSiloUseCase {
  final ProductionSiloRepository _repository;

  CreateSiloUseCase(this._repository);

  Future<ApiResult<ProductionSilo>> call(ProductionSiloDraft draft) {
    return _repository.createSilo(draft);
  }
}
