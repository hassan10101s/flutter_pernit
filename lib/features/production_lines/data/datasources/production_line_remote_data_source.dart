import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../../../core/pagination/page_payload.dart';
import '../models/production_line_model.dart';

abstract class ProductionLineRemoteDataSource {
  Future<PagePayload> fetchLines({required int page, String? search});

  Future<ProductionLineModel> fetchLine(int id);

  Future<ProductionLineModel> createLine(ProductionLineModel model);

  Future<ProductionLineModel> updateLine(int id, ProductionLineModel model);

  Future<void> deleteLine(int id);
}

class DioProductionLineRemoteDataSource implements ProductionLineRemoteDataSource {
  final Dio _dio;
  CancelToken? _listToken;

  DioProductionLineRemoteDataSource(this._dio);

  @override
  Future<PagePayload> fetchLines({required int page, String? search}) async {
    _listToken?.cancel();
    _listToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionLines,
      queryParameters: {
        'page': page,
        'ordering': '-created_at',
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
      },
      cancelToken: _listToken,
    );
    final payload = response.data;
    final data = payload is Map<String, dynamic> ? payload : <String, dynamic>{};
    final results = data['results'];
    final items = results is List<dynamic>
        ? results.whereType<Map<String, dynamic>>().toList(growable: false)
        : <Map<String, dynamic>>[];
    final count = (data['count'] as num?)?.toInt() ?? items.length;
    final next = data['next'];
    return PagePayload(
      items: items,
      totalCount: count,
      hasMore: next is String && next.isNotEmpty,
    );
  }

  @override
  Future<ProductionLineModel> fetchLine(int id) async {
    final response = await _dio.get<dynamic>('${ApiConstants.productionLines}$id/');
    return ProductionLineModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ProductionLineModel> createLine(ProductionLineModel model) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionLines,
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return ProductionLineModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ProductionLineModel> updateLine(int id, ProductionLineModel model) async {
    final response = await _dio.put<dynamic>(
      '${ApiConstants.productionLines}$id/',
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return ProductionLineModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteLine(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.productionLines}$id/');
  }
}
