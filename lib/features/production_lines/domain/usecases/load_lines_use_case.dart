import '../../../../core/errors/api_result.dart';
import '../entities/production_line.dart';
import '../repos/production_line_repository.dart';

class LoadLinesUseCase {
  final ProductionLineRepository _repository;

  LoadLinesUseCase(this._repository);

  Future<ApiResult<List<ProductionLine>>> call({int page = 1, String? search}) {
    return _repository.fetchLines(page: page, search: search);
  }
}
