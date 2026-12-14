import '../../../../core/errors/api_result.dart';
import '../entities/product_quality_workflow_entities.dart';

abstract class ProductQualityWorkflowRepository {
  Future<ApiResult<ProductQualityWorkspace>> loadWorkspace(int orderId);
  Future<ApiResult<ProductQualityDecision>> createDecision(
    QualityDecisionDraft draft,
  );
  Future<ApiResult<ProductQualityDecision>> reviseDecision({
    required int decisionId,
    required int decisionVersion,
    Map<int, String> exclusions = const {},
    required List<QualityDecisionBatchDraft> lines,
    String comments,
  });
  Future<ApiResult<QualityDecisionLine>> resolveHold(
    int lineId,
    String disposition,
  );
  Future<ApiResult<bool>> quarantine(int batchId);
  Future<ApiResult<QualityBatchTrace>> loadTrace(int batchId);
}
