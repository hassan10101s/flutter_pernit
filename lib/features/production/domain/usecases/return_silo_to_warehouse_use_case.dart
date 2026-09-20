import '../../../../core/errors/api_result.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class ReturnSiloToWarehouseUseCase {
  final ProductionSiloRepository _repository;

  ReturnSiloToWarehouseUseCase(this._repository);

  Future<ApiResult<SiloMovement>> call(int id, SiloWarehouseReturnDraft draft) {
    return _repository.returnToWarehouse(id, draft);
  }
}
