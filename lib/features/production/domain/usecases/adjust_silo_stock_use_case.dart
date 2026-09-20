import '../../../../core/errors/api_result.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class AdjustSiloStockUseCase {
  final ProductionSiloRepository _repository;

  AdjustSiloStockUseCase(this._repository);

  Future<ApiResult<SiloMovement>> call(int id, SiloAdjustmentDraft draft) {
    return _repository.adjustStock(id, draft);
  }
}
