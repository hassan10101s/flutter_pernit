import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../models/production_lab_sample_model.dart';
import '../models/production_lab_result_model.dart';

abstract class ProductionQualityRemoteDataSource {
  Future<ProductionLabSamplePagePayload> fetchSamples({required int page});

  Future<ProductionLabSampleModel> createSample({
    required int productionOrderId,
    int? finishedGoodsBatchId,
  });

  Future<ProductionLabSampleModel> completeSample(int sampleId);

  Future<ProductionLabResultPagePayload> fetchResults({required int page});

  Future<ProductionLabResultModel> createResult({
    required int sampleId,
    required int parameterId,
    required String value,
    bool isPhysical = false,
  });

  Future<ProductionQualityCheckPagePayload> fetchChecks({required int page});

  Future<List<Map<String, dynamic>>> fetchAnalysisParameters();

  Future<List<Map<String, dynamic>>> fetchProductionOrders({String? search});

  /// دفعات الإنتاج الفعلية المعلّقة للجودة (`qc_status=pending`)
  /// عبر كل الصفحات.
  Future<List<dynamic>> fetchPendingBatches();

  Future<Map<String, dynamic>> fetchProductionOrderById(int id);
}

class ProductionLabSamplePagePayload {
  final List<dynamic> rawItems;
  final int totalCount;
  final int page;
  final bool hasMore;

  const ProductionLabSamplePagePayload({
    required this.rawItems,
    required this.totalCount,
    required this.page,
    required this.hasMore,
  });
}

class ProductionLabResultPagePayload {
  final List<dynamic> rawItems;
  final int totalCount;
  final int page;
  final bool hasMore;

  const ProductionLabResultPagePayload({
    required this.rawItems,
    required this.totalCount,
    required this.page,
    required this.hasMore,
  });
}

class ProductionQualityCheckPagePayload {
  final List<dynamic> rawItems;
  final int totalCount;
  final int page;
  final bool hasMore;

  const ProductionQualityCheckPagePayload({
    required this.rawItems,
    required this.totalCount,
    required this.page,
    required this.hasMore,
  });
}

class DioProductionQualityRemoteDataSource
    implements ProductionQualityRemoteDataSource {
  final Dio _dio;

  DioProductionQualityRemoteDataSource(this._dio);

  CancelToken? _samplesCancelToken;
  CancelToken? _resultsCancelToken;
  CancelToken? _checksCancelToken;
  CancelToken? _paramsCancelToken;
  CancelToken? _ordersCancelToken;
  CancelToken? _batchesCancelToken;

  @override
  Future<ProductionLabSamplePagePayload> fetchSamples({
    required int page,
  }) async {
    _samplesCancelToken?.cancel();
    _samplesCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionLabSamples,
      queryParameters: {'ordering': '-created_at', 'page': page},
      cancelToken: _samplesCancelToken,
    );

    return _parsePage(response.data, page: page);
  }

  @override
  Future<ProductionLabSampleModel> createSample({
    required int productionOrderId,
    int? finishedGoodsBatchId,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionLabSamples,
      data: {
        'production_order': productionOrderId,
        'finished_goods_batch': ?finishedGoodsBatchId,
        if (finishedGoodsBatchId == null) 'is_line_sample': true,
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );

    final payload = response.data;
    if (payload is Map<String, dynamic>) {
      return ProductionLabSampleModel.fromJson(payload);
    }
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      message: 'Unexpected response format for createSample',
    );
  }

  @override
  Future<ProductionLabSampleModel> completeSample(int sampleId) async {
    final response = await _dio.post<dynamic>(
      '${ApiConstants.productionLabSamples}$sampleId/complete/',
      data: const <String, dynamic>{},
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    final payload = response.data;
    if (payload is Map<String, dynamic>) {
      return ProductionLabSampleModel.fromJson(payload);
    }
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      message: 'Unexpected response format for completeSample',
    );
  }

  @override
  Future<ProductionLabResultPagePayload> fetchResults({
    required int page,
  }) async {
    _resultsCancelToken?.cancel();
    _resultsCancelToken = CancelToken();
    final responses = await Future.wait([
      _dio.get<dynamic>(
        ApiConstants.productionLabResults,
        queryParameters: {'ordering': '-created_at', 'page': page},
        cancelToken: _resultsCancelToken,
      ),
      _dio.get<dynamic>(
        ApiConstants.productPhysicalLabResults,
        queryParameters: {'ordering': '-created_at', 'page': page},
        cancelToken: _resultsCancelToken,
      ),
    ]);
    final chemical = _parsePageOfResults(responses[0].data, page: page);
    final physical = _parsePageOfResults(responses[1].data, page: page);
    return ProductionLabResultPagePayload(
      rawItems: [
        ...chemical.rawItems,
        ...physical.rawItems.map(_annotatePhysical),
      ],
      totalCount: chemical.totalCount + physical.totalCount,
      page: page,
      hasMore: chemical.hasMore || physical.hasMore,
    );
  }

  @override
  Future<ProductionLabResultModel> createResult({
    required int sampleId,
    required int parameterId,
    required String value,
    bool isPhysical = false,
  }) async {
    final response = await _dio.post<dynamic>(
      isPhysical
          ? ApiConstants.productPhysicalLabResults
          : ApiConstants.productionLabResults,
      data: {
        'sample': sampleId,
        isPhysical ? 'physical_parameter' : 'parameter': parameterId,
        'value': value,
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );

    final payload = response.data;
    if (payload is Map<String, dynamic>) {
      return ProductionLabResultModel.fromJson(
        isPhysical ? _annotatePhysical(payload) : payload,
      );
    }
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      message: 'Unexpected response format for createResult',
    );
  }

  @override
  Future<ProductionQualityCheckPagePayload> fetchChecks({
    required int page,
  }) async {
    _checksCancelToken?.cancel();
    _checksCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productQualityDecisions,
      queryParameters: {'ordering': '-created_at', 'page': page},
      cancelToken: _checksCancelToken,
    );

    return _parsePageOfChecks(response.data, page: page);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAnalysisParameters() async {
    _paramsCancelToken?.cancel();
    _paramsCancelToken = CancelToken();
    final responses = await Future.wait([
      _fetchAnalysisParameterPages(
        ApiConstants.productionAnalysisParameters,
        _paramsCancelToken!,
      ),
      _fetchAnalysisParameterPages(
        ApiConstants.productPhysicalAnalysisParameters,
        _paramsCancelToken!,
      ),
    ]);
    return [...responses[0], ...responses[1].map(_annotatePhysical)];
  }

  Future<List<Map<String, dynamic>>> _fetchAnalysisParameterPages(
    String endpoint,
    CancelToken cancelToken,
  ) async {
    final items = <Map<String, dynamic>>[];
    for (var page = 1; ; page++) {
      final response = await _dio.get<dynamic>(
        endpoint,
        queryParameters: {'page': page},
        cancelToken: cancelToken,
      );
      items.addAll(_listFromPayload(response.data));
      if (!_hasNextPage(response.data)) return items;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchProductionOrders({
    String? search,
  }) async {
    _ordersCancelToken?.cancel();
    _ordersCancelToken = CancelToken();
    final token = _ordersCancelToken;
    final items = <Map<String, dynamic>>[];
    // تصفح كل الصفحات حتى لا تضيع أوامر أقدم من الصفحة الأولى.
    for (var page = 1; page <= 20; page++) {
      final response = await _dio.get<dynamic>(
        ApiConstants.productionOrders,
        queryParameters: {
          'ordering': '-created_at',
          'page': page,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
        cancelToken: token,
      );

      items.addAll(_listFromPayload(response.data));
      if (!_hasNextPage(response.data)) break;
    }

    return items;
  }

  @override
  Future<List<dynamic>> fetchPendingBatches() async {
    _batchesCancelToken?.cancel();
    _batchesCancelToken = CancelToken();
    final token = _batchesCancelToken;
    final items = <dynamic>[];
    // الدفعات المعلّقة للجودة عبر كل الصفحات.
    for (var page = 1; ; page++) {
      final response = await _dio.get<dynamic>(
        ApiConstants.finishedGoodsBatches,
        queryParameters: {'needs_quality_decision': true, 'page': page},
        cancelToken: token,
      );

      final payload = _parsePage(response.data, page: page);
      items.addAll(payload.rawItems);
      if (!payload.hasMore) break;
    }

    return items;
  }

  bool _hasNextPage(Object? data) {
    if (data is! Map<String, dynamic>) return false;
    final next = data['next'];
    return next is String && next.isNotEmpty;
  }

  @override
  Future<Map<String, dynamic>> fetchProductionOrderById(int id) async {
    final response = await _dio.get<dynamic>(
      '${ApiConstants.productionOrders}$id/',
    );

    final payload = response.data;
    if (payload is Map<String, dynamic>) {
      return payload;
    }
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      message: 'Unexpected response format for fetchProductionOrderById',
    );
  }

  ProductionLabSamplePagePayload _parsePage(Object? data, {required int page}) {
    if (data is! Map<String, dynamic>) {
      return ProductionLabSamplePagePayload(
        rawItems: const [],
        totalCount: 0,
        page: page,
        hasMore: false,
      );
    }

    final results = data['results'];
    final rawItems = results is List<dynamic> ? results : <dynamic>[];
    final totalCount = (data['count'] as num?)?.toInt() ?? 0;
    final next = data['next'];
    final hasMore = next is String && next.isNotEmpty;

    return ProductionLabSamplePagePayload(
      rawItems: rawItems,
      totalCount: totalCount,
      page: page,
      hasMore: hasMore,
    );
  }

  ProductionLabResultPagePayload _parsePageOfResults(
    Object? data, {
    required int page,
  }) {
    if (data is! Map<String, dynamic>) {
      return ProductionLabResultPagePayload(
        rawItems: const [],
        totalCount: 0,
        page: page,
        hasMore: false,
      );
    }

    final results = data['results'];
    final rawItems = results is List<dynamic> ? results : <dynamic>[];
    final totalCount = (data['count'] as num?)?.toInt() ?? 0;
    final next = data['next'];
    final hasMore = next is String && next.isNotEmpty;

    return ProductionLabResultPagePayload(
      rawItems: rawItems,
      totalCount: totalCount,
      page: page,
      hasMore: hasMore,
    );
  }

  ProductionQualityCheckPagePayload _parsePageOfChecks(
    Object? data, {
    required int page,
  }) {
    if (data is! Map<String, dynamic>) {
      return ProductionQualityCheckPagePayload(
        rawItems: const [],
        totalCount: 0,
        page: page,
        hasMore: false,
      );
    }

    final results = data['results'];
    final rawItems = results is List<dynamic> ? results : <dynamic>[];
    final totalCount = (data['count'] as num?)?.toInt() ?? 0;
    final next = data['next'];
    final hasMore = next is String && next.isNotEmpty;

    return ProductionQualityCheckPagePayload(
      rawItems: rawItems,
      totalCount: totalCount,
      page: page,
      hasMore: hasMore,
    );
  }

  List<Map<String, dynamic>> _listFromPayload(Object? payload) {
    if (payload is List<dynamic>) {
      return payload.whereType<Map<String, dynamic>>().toList(growable: false);
    }

    if (payload is Map<String, dynamic>) {
      final results = payload['results'];
      if (results is List<dynamic>) {
        return results.whereType<Map<String, dynamic>>().toList(
          growable: false,
        );
      }
    }

    return const [];
  }

  Map<String, dynamic> _annotatePhysical(Object? value) => {
    if (value is Map) ...Map<String, dynamic>.from(value),
    '_is_physical': true,
  };
}
