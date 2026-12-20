import '../../../../core/errors/api_result.dart';
import '../entities/production_quality_batch.dart';
import '../repos/production_quality_repository.dart';

/// دفعات الإنتاج الفعلية المعلّقة للجودة (`qc_status=pending`)
/// التي يمكن أخذ عينة منها.
class LoadPendingProductionBatchesUseCase {
  final ProductionQualityRepository _repository;

  const LoadPendingProductionBatchesUseCase(this._repository);

  Future<ApiResult<List<ProductionQualityBatch>>> call() {
    return _repository.loadPendingBatches();
  }
}
