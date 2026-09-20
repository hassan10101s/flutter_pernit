import '../../../../core/errors/api_result.dart';
import '../entities/production_line.dart';
import '../repos/production_line_repository.dart';

class UpdateLineUseCase {
  final ProductionLineRepository _repository;

  UpdateLineUseCase(this._repository);

  Future<ApiResult<ProductionLine>> call(int id, ProductionLineDraft draft) {
    return _repository.updateLine(id, draft);
  }
}
