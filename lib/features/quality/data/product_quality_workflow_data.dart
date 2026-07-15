import 'package:dio/dio.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/api_error_handler.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_code.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/connection_checker.dart';
import '../../../core/network/idempotency_interceptor.dart';
import '../domain/product_quality_workflow_domain.dart';

abstract class ProductQualityWorkflowRemoteDataSource {
  Future<Map<String, dynamic>> getWorkspace(int orderId);
  Future<Map<String, dynamic>> createDecision(Map<String, dynamic> data);
  Future<Map<String, dynamic>> reviseDecision(
    int decisionId,
    Map<String, dynamic> data,
  );
  Future<Map<String, dynamic>> resolveHold(
    int lineId,
    Map<String, dynamic> data,
  );
  Future<Map<String, dynamic>> quarantine(int batchId);
  Future<Map<String, dynamic>> getTrace(int batchId);
}

class DioProductQualityWorkflowRemoteDataSource
    implements ProductQualityWorkflowRemoteDataSource {
  final Dio _dio;
  CancelToken? _workspaceToken;
  CancelToken? _traceToken;

  DioProductQualityWorkflowRemoteDataSource(this._dio);

  @override
  Future<Map<String, dynamic>> getWorkspace(int orderId) async {
    _workspaceToken?.cancel();
    _workspaceToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionOrderQualityDecisionWorkspace(orderId),
      cancelToken: _workspaceToken,
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> createDecision(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productQualityDecisions,
      data: data,
      options: _idempotent(),
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> reviseDecision(
    int decisionId,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.put<dynamic>(
      '${ApiConstants.productQualityDecisions}$decisionId/',
      data: data,
      options: _idempotent(),
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> resolveHold(
    int lineId,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.post<dynamic>(
      '${ApiConstants.productQualityDecisionLines}$lineId/resolve-hold/',
      data: data,
      options: _idempotent(),
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> quarantine(int batchId) async {
    final response = await _dio.post<dynamic>(
      '${ApiConstants.finishedGoodsBatches}$batchId/quarantine/',
      data: const <String, dynamic>{},
      options: _idempotent(),
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> getTrace(int batchId) async {
    _traceToken?.cancel();
    _traceToken = CancelToken();
    final response = await _dio.get<dynamic>(
      '${ApiConstants.finishedGoodsBatches}$batchId/trace/',
      cancelToken: _traceToken,
    );
    return _map(response.data);
  }

  Options _idempotent() =>
      Options(extra: const {IdempotencyInterceptor.requiredExtraKey: true});
}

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
        () async => _workspace(await _remote.getWorkspace(orderId)),
      );

  @override
  Future<ApiResult<ProductQualityDecision>> createDecision(
    QualityDecisionDraft draft,
  ) => _validated(
    draft.isValid,
    () async => _decision(
      await _remote.createDecision({
        'production_order': draft.productionOrderId,
        'overall_decision': draft.overallDecision,
        'batch_lines': draft.lines.map(_linePayload).toList(growable: false),
        if (draft.comments.trim().isNotEmpty) 'comments': draft.comments.trim(),
      }),
    ),
  );

  @override
  Future<ApiResult<ProductQualityDecision>> reviseDecision({
    required int decisionId,
    required int decisionVersion,
    required List<QualityDecisionBatchDraft> lines,
    String comments = '',
  }) => _validated(
    decisionId > 0 &&
        decisionVersion > 0 &&
        lines.isNotEmpty &&
        lines.every((line) => line.isValid),
    () async => _decision(
      await _remote.reviseDecision(decisionId, {
        'decision_version': decisionVersion,
        'batch_lines': lines.map(_linePayload).toList(growable: false),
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
    () async => _standaloneLine(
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
    () async => _trace(await _remote.getTrace(batchId)),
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

Map<String, dynamic> _linePayload(QualityDecisionBatchDraft line) => {
  'batch_id': line.batchId,
  'line_decision': line.lineDecision,
  'affected_remaining_bags': line.affectedRemainingBags,
  if (line.lineDecision == 'partial_rejected') ...{
    'accepted_bags': line.acceptedBags,
    'rejected_bags': line.rejectedBags,
  },
  if (line.rejectionReason.trim().isNotEmpty)
    'rejection_reason': line.rejectionReason.trim(),
  if (line.lineDecision != 'accepted') 'disposition': line.disposition,
  if (line.overrideReason.trim().isNotEmpty)
    'override_reason': line.overrideReason.trim(),
};

ProductQualityWorkspace _workspace(Map<String, dynamic> json) =>
    ProductQualityWorkspace(
      productionOrderId: _int(json['production_order']) ?? 0,
      orderNo: _text(json['order_no']),
      batches: _maps(json['batches']).map(_batch).toList(growable: false),
      samples: _maps(json['samples']).map(_sample).toList(growable: false),
      decisions: _maps(
        json['existing_decisions'],
      ).map(_decision).toList(growable: false),
      decisionLockedBySales: json['decision_locked_by_sales'] == true,
      blockers: _maps(json['blockers'])
          .map(
            (item) => QualityWorkflowBlocker(
              code: _text(item['code']),
              message: _text(item['message']),
            ),
          )
          .toList(growable: false),
    );

QualityFinishedBatch _batch(Map<String, dynamic> json) => QualityFinishedBatch(
  id: _int(json['id']) ?? 0,
  batchCode: _text(json['batch_code']),
  productName: _display(json['product_detail']),
  packageName: _display(json['package_spec_detail']),
  warehouseName: _display(json['warehouse_detail']),
  totalBags: _int(json['total_bags']) ?? 0,
  undecidedBags: _int(json['undecided_bags']) ?? 0,
  qualityHoldBags: _int(json['quality_hold_bags']) ?? 0,
  availableBags: _int(json['available_bags']) ?? 0,
  quarantinedBags: _int(json['quarantined_bags']) ?? 0,
  acceptedClassifiedBags: _int(json['accepted_classified_bags']) ?? 0,
  rejectedClassifiedBags: _int(json['rejected_classified_bags']) ?? 0,
  qcStatus: _text(json['qc_status']),
  status: _text(json['status']),
);

QualitySampleSnapshot _sample(Map<String, dynamic> json) {
  final chemical = _maps(json['chemical_results'])
      .map(
        (item) => QualityResultSnapshot(
          parameterName: _text(item['parameter_name']),
          value: _text(item['value']),
          isWithinRange: item['is_within_range'] as bool?,
        ),
      )
      .toList(growable: true);
  chemical.addAll(
    _maps(json['physical_results']).map(
      (item) => QualityResultSnapshot(
        parameterName: _text(item['parameter_name']),
        value: _text(item['value']),
        isPhysical: true,
      ),
    ),
  );
  return QualitySampleSnapshot(
    id: _int(json['id']) ?? 0,
    sampleNo: _text(json['sample_no']),
    status: _text(json['status']),
    sampledAt: DateTime.tryParse(_text(json['sampled_at'])),
    results: List.unmodifiable(chemical),
  );
}

ProductQualityDecision _decision(Map<String, dynamic> json) =>
    ProductQualityDecision(
      id: _int(json['id']) ?? 0,
      productionOrderId: _int(json['production_order']) ?? 0,
      overallDecision: _text(json['overall_decision']),
      currentRevision: _int(json['current_revision']) ?? 0,
      checkedByName: _display(json['checked_by_detail']),
      checkedAt: DateTime.tryParse(_text(json['checked_at'])),
      comments: _text(json['comments']),
      revisions: _maps(json['revisions'])
          .map(
            (revision) => QualityDecisionRevision(
              revisionNumber: _int(revision['revision_number']) ?? 0,
              checkedBy: _int(revision['checked_by']),
              checkedAt: DateTime.tryParse(_text(revision['checked_at'])),
              comments: _text(revision['comments']),
              lines: _maps(
                revision['batch_lines'],
              ).map(_revisionLine).toList(growable: false),
            ),
          )
          .toList(growable: false),
    );

QualityDecisionLine _revisionLine(Map<String, dynamic> json) =>
    QualityDecisionLine(
      id: _int(json['id']) ?? 0,
      batchId: _int(json['batch']) ?? 0,
      decision: _text(json['decision']),
      acceptedBags: _int(json['accepted_bags']) ?? 0,
      rejectedBags: _int(json['rejected_bags']) ?? 0,
      disposition: _text(json['disposition']),
    );

QualityDecisionLine _standaloneLine(Map<String, dynamic> json) =>
    QualityDecisionLine(
      id: _int(json['id']) ?? 0,
      batchId: _int(json['finished_goods_batch']) ?? 0,
      decision: _text(json['line_decision']),
      acceptedBags: _int(json['accepted_bags']) ?? 0,
      rejectedBags: _int(json['rejected_bags']) ?? 0,
      disposition: _text(json['disposition']),
    );

QualityBatchTrace _trace(Map<String, dynamic> json) => QualityBatchTrace(
  batchCode: _text(json['batch_code']),
  product: _text(json['product']),
  status: _text(json['status']),
  qcStatus: _text(json['qc_status']),
  totalBags: _int(json['total_bags']) ?? 0,
  availableBags: _int(json['available_bags']) ?? 0,
  phases: _maps(json['phases']),
  rawMaterialSources: _maps(json['raw_material_sources']),
  qualityDecisions: _maps(json['quality_decisions']),
  customerAllocations: _maps(json['customer_allocations']),
  cycleWarning: json['cycle_warning'] == true,
  error: _text(json['error']),
);

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : const <String, dynamic>{};

List<Map<String, dynamic>> _maps(dynamic value) => value is List
    ? value.whereType<Map>().map(Map<String, dynamic>.from).toList()
    : const [];

int? _int(dynamic value) => value is int
    ? value
    : value is num
    ? value.toInt()
    : int.tryParse('$value');

String _text(dynamic value) => value == null ? '' : '$value';

String _display(dynamic value) {
  if (value is Map) {
    return _text(value['display_name'] ?? value['name'] ?? value['code']);
  }
  return _text(value);
}
