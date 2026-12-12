import '../../../../core/errors/api_result.dart';
import '../../../../core/pagination/paginated_page.dart';
import '../entities/production_silo.dart';
import '../repos/production_silo_repository.dart';

class LoadSilosUseCase {
  final ProductionSiloRepository _repository;

  LoadSilosUseCase(this._repository);

  Future<ApiResult<PaginatedPage<ProductionSilo>>> call({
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
