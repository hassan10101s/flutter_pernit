import '../../../../core/config/env_config.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../../../../core/network/connection_checker.dart';
import '../../domain/entities/product_quality_workflow_entities.dart';
import '../../domain/repos/product_quality_workflow_repository.dart';
import '../datasources/product_quality_workflow_remote_data_source.dart';
import '../models/product_quality_workflow_mappers.dart';

class ProductQualityWorkflowRepositoryImpl
    implements ProductQualityWorkflowRepository {
  final ProductQualityWorkflowRemoteDataSource _remote;
  final ConnectionChecker _connection;
  final ApiErrorHandler _errors;
  final EnvConfig _env;

  const ProductQualityWorkflowRepositoryImpl(
    this._remote,
    this._connection,
    this._errors,
    this._env,
  );

  @override
  Future<ApiResult<ProductQualityWorkspace>> loadWorkspace(int orderId) =>
      _validated(
        orderId > 0,
        () async => workspaceFromJson(await _remote.getWorkspace(orderId)),
      );

  @override
  Future<ApiResult<ProductQualityDecision>> createDecision(
    QualityDecisionDraft draft,
  ) => _validated(
    draft.isValid,
    () async => decisionFromJson(
      await _remote.createDecision({
        'production_order': draft.productionOrderId,
        'overall_decision': draft.overallDecision,
        if (draft.exclusions.isNotEmpty)
          'excluded_pending_samples': _excluded(draft.exclusions),
        'batch_lines': draft.lines.map(linePayload).toList(growable: false),
        if (draft.comments.trim().isNotEmpty) 'comments': draft.comments.trim(),
      }),
    ),
  );

  @override
  Future<ApiResult<ProductQualityDecision>> reviseDecision({
    required int decisionId,
    required int decisionVersion,
    Map<int, String> exclusions = const {},
    required List<QualityDecisionBatchDraft> lines,
    String comments = '',
  }) => _validated(
    decisionId > 0 &&
        decisionVersion > 0 &&
        lines.isNotEmpty &&
        lines.every((line) => line.isValid),
    () async => decisionFromJson(
      await _remote.reviseDecision(decisionId, {
        'decision_version': decisionVersion,
        if (exclusions.isNotEmpty)
          'excluded_pending_samples': _excluded(exclusions),
        'batch_lines': lines.map(linePayload).toList(growable: false),
        if (comments.trim().isNotEmpty) 'comments': comments.trim(),
      }),
    ),
  );

  @override
  Future<ApiResult<QualityDecisionLine>> resolveHold(
    int lineId,
    String disposition,
  ) => _validated(
    lineId > 0 &&
        const {
          'accepted',
          'rework',
          'repack',
          'waste_sale',
        }.contains(disposition),
    () async => standaloneLineFromJson(
      await _remote.resolveHold(lineId, {'disposition': disposition}),
    ),
  );

  @override
  Future<ApiResult<bool>> quarantine(int batchId) =>
      _validated(batchId > 0, () async {
        await _remote.quarantine(batchId);
        return true;
      });

  @override
  Future<ApiResult<QualityBatchTrace>> loadTrace(int batchId) => _validated(
    batchId > 0,
    () async => traceFromJson(await _remote.getTrace(batchId)),
  );

  Future<ApiResult<T>> _validated<T>(
    bool valid,
    Future<T> Function() request,
  ) => valid
      ? _execute(request)
      : Future.value(
          const ApiFailure(
            Failure(
              code: FailureCode.validation,
              messageKey: 'failureValidation',
            ),
          ),
        );

  Future<ApiResult<T>> _execute<T>(Future<T> Function() request) async {
    if (!_env.hasApiBaseUrl) {
      return const ApiFailure(
        Failure(
          code: FailureCode.unknown,
          messageKey: 'failureConfigurationMissing',
        ),
      );
    }
    if (!await _connection.hasConnection) {
      return const ApiFailure(
        Failure(
          code: FailureCode.internetRequired,
          messageKey: 'failureNetwork',
        ),
      );
    }
    try {
      return ApiSuccess(await request());
    } on Object catch (error) {
      return ApiFailure(_errors.handle(error));
    }
  }
}

List<Map<String, Object>> _excluded(Map<int, String> exclusions) => [
  for (final item in exclusions.entries)
    {'sample': item.key, 'reason': item.value.trim()},
];
