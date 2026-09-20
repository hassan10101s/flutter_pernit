import '../../../../core/errors/api_result.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class LoadSiloStockLayersUseCase {
  final ProductionSiloRepository _repository;

  LoadSiloStockLayersUseCase(this._repository);

  Future<ApiResult<List<SiloStockLayer>>> call(int siloId, {int page = 1}) {
    return _repository.fetchStockLayers(siloId, page: page);
  }
}
