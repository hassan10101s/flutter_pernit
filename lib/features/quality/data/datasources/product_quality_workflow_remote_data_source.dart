import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';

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

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : const <String, dynamic>{};
