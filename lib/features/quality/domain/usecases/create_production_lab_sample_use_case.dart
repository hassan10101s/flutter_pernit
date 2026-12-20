import '../../../../core/errors/api_result.dart';
import '../entities/production_lab_sample.dart';
import '../repos/production_quality_repository.dart';

class CreateProductionLabSampleUseCase {
  final ProductionQualityRepository _repository;

  CreateProductionLabSampleUseCase(this._repository);

  Future<ApiResult<ProductionLabSample>> call(
    int productionOrderId, {
    int? finishedGoodsBatchId,
  }) => _repository.createSample(
    productionOrderId,
    finishedGoodsBatchId: finishedGoodsBatchId,
  );
}
