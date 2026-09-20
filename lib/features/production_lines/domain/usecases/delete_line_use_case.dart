import '../../../../core/errors/api_result.dart';
import '../repos/production_line_repository.dart';

class DeleteLineUseCase {
  final ProductionLineRepository _repository;

  DeleteLineUseCase(this._repository);

  Future<ApiResult<void>> call(int id) {
    return _repository.deleteLine(id);
  }
}
