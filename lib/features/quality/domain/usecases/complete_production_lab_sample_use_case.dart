import '../../../../core/errors/api_result.dart';
import '../entities/production_lab_sample.dart';
import '../repos/production_quality_repository.dart';

class CompleteProductionLabSampleUseCase {
  final ProductionQualityRepository _repository;

  const CompleteProductionLabSampleUseCase(this._repository);

  Future<ApiResult<ProductionLabSample>> call(int sampleId) =>
      _repository.completeSample(sampleId);
}
