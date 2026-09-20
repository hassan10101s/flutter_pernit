import '../../../../core/errors/api_result.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class TransferSiloUseCase {
  final ProductionSiloRepository _repository;

  TransferSiloUseCase(this._repository);

  Future<ApiResult<ProductionSilo>> call(int id, SiloTransferDraft draft) {
    return _repository.transferSilo(id, draft);
  }
}
