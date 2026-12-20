import '../../../../core/errors/api_result.dart';
import '../entities/production_analysis_parameter_lookup.dart';
import '../entities/production_lab_sample.dart';
import '../entities/production_lab_result.dart';
import '../entities/production_order_lookup.dart';
import '../entities/production_quality_batch.dart';
import '../entities/production_quality_check.dart';

abstract class ProductionQualityRepository {
  Future<ApiResult<ProductionLabSamplePage>> loadSamples({required int page});

  Future<ApiResult<ProductionLabSample>> createSample(
    int productionOrderId, {
    int? finishedGoodsBatchId,
  });

  Future<ApiResult<ProductionLabSample>> completeSample(int sampleId);

  Future<ApiResult<ProductionLabResultPage>> loadResults({required int page});

  Future<ApiResult<ProductionLabResult>> createResult({
    required int sampleId,
    required int parameterId,
    required String value,
    bool isPhysical = false,
  });

  Future<ApiResult<ProductionQualityCheckPage>> loadChecks({required int page});

  Future<ApiResult<List<ProductionOrderLookup>>> loadProductionOrders({
    String? search,
  });

  Future<ApiResult<ProductionOrderLookup>> loadProductionOrderById(int id);

  Future<ApiResult<List<ProductionAnalysisParameterLookup>>>
  loadAnalysisParameters();

  /// دفعات الإنتاج الفعلية المعلّقة للجودة التي يمكن أخذ عينة منها.
  Future<ApiResult<List<ProductionQualityBatch>>> loadPendingBatches();
}
