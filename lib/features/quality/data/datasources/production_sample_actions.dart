import 'package:dio/dio.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../domain/entities/production_lab_result.dart';
import '../models/production_lab_result_model.dart';

class ProductionSampleActions {
  final Dio dio;
  ProductionSampleActions(this.dio);

  Future<List<ProductionLabResult>> results(int sample) async {
    Future<List<ProductionLabResult>> read(String path) async {
      final items = <ProductionLabResult>[];
      for (var page = 1; ; page++) {
        final response = await dio.get<dynamic>(
          path,
          queryParameters: {'sample': sample, 'page': page},
        );
        final raw = response.data;
        final rows = raw is Map ? raw['results'] : raw;
        if (rows is! List) {
          throw const FormatException('Invalid sample results');
        }
        items.addAll(
          ProductionLabResultModel.listFromJson(
            rows,
          ).where((r) => r.sampleId == sample),
        );
        if (raw is! Map || raw['next'] == null || rows.isEmpty) break;
      }
      return items;
    }

    final groups = await Future.wait([
      read(ApiConstants.productionLabResults),
      read(ApiConstants.productPhysicalLabResults),
    ]);
    return groups.expand((g) => g).toList();
  }

  Future<void> edit(ProductionLabResult result, String value) async {
    final base = result.isPhysical
        ? ApiConstants.productPhysicalLabResults
        : ApiConstants.productionLabResults;
    await dio.patch<dynamic>(
      '$base${result.id}/',
      data: {'value': value},
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
  }

  Future<void> invalidate(int sample, String reason) async {
    await dio.post<dynamic>(
      '${ApiConstants.productionLabSamples}$sample/invalidate/',
      data: {'reason': reason},
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
  }

  Future<({List<Map<String, dynamic>> items, bool more})> queue(
    String kind,
    int page,
  ) async {
    final response = await dio.get<dynamic>(
      '${ApiConstants.warehouseOps}quality-queue/',
      queryParameters: {'kind': kind, 'page': page},
    );
    final raw = response.data;
    final rows = raw is Map ? raw['results'] : raw;
    if (rows is! List) throw const FormatException('Invalid quality queue');
    return (
      items: rows.cast<Map<String, dynamic>>(),
      more: raw is Map && raw['next'] != null,
    );
  }

  Future<Map<String, dynamic>> review(
    int id,
    String action,
    Map<String, dynamic> fields, {
    String? disposition,
  }) async {
    final path = switch (action) {
      'release' => '${ApiConstants.finishedGoodsBatches}$id/release/',
      'resolve' =>
        '${ApiConstants.productQualityDecisionLines}$id/resolve-hold/',
      'count' => '${ApiConstants.warehouseOps}$id/review-count/',
      _ => '${ApiConstants.warehouseOps}$id/review-weight/',
    };
    final r = await dio.post<dynamic>(
      path,
      data: {
        ...fields,
        'disposition': ?disposition,
        if (action == 'sample' || action == 'stop') 'action': action,
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return r.data is Map<String, dynamic>
        ? r.data as Map<String, dynamic>
        : <String, dynamic>{};
  }
}
