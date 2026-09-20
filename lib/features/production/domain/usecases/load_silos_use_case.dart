import '../../../../core/errors/api_result.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class LoadSilosUseCase {
  final ProductionSiloRepository _repository;

  LoadSilosUseCase(this._repository);

  Future<ApiResult<List<ProductionSilo>>> call({
    int page = 1,
    String? search,
    int? productionLine,
  }) {
    return _repository.fetchSilos(
      page: page,
      search: search,
      productionLine: productionLine,
    );
  }
}
