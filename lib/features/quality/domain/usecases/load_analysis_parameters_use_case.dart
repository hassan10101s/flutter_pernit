import '../../../../core/errors/api_result.dart';
import '../entities/production_analysis_parameter_lookup.dart';
import '../repos/production_quality_repository.dart';

class LoadAnalysisParametersUseCase {
  final ProductionQualityRepository _repository;

  const LoadAnalysisParametersUseCase(this._repository);

  Future<ApiResult<List<ProductionAnalysisParameterLookup>>> call() {
    return _repository.loadAnalysisParameters();
  }
}
