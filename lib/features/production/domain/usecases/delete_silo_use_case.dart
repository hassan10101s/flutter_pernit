import '../../../../core/errors/api_result.dart';
import '../repos/production_silo_repository.dart';

class DeleteSiloUseCase {
  final ProductionSiloRepository _repository;

  DeleteSiloUseCase(this._repository);

  Future<ApiResult<void>> call(int id) {
    return _repository.deleteSilo(id);
  }
}
