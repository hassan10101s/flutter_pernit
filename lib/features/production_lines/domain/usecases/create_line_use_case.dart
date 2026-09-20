import '../../../../core/errors/api_result.dart';
import '../entities/production_line.dart';
import '../repos/production_line_repository.dart';

class CreateLineUseCase {
  final ProductionLineRepository _repository;

  CreateLineUseCase(this._repository);

  Future<ApiResult<ProductionLine>> call(ProductionLineDraft draft) {
    return _repository.createLine(draft);
  }
}
