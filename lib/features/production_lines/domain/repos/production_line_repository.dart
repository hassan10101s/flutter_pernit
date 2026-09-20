import '../../../../core/errors/api_result.dart';
import '../entities/production_line.dart';

abstract class ProductionLineRepository {
  Future<ApiResult<List<ProductionLine>>> fetchLines({int page = 1, String? search});

  Future<ApiResult<ProductionLine>> fetchLine(int id);

  Future<ApiResult<ProductionLine>> createLine(ProductionLineDraft draft);

  Future<ApiResult<ProductionLine>> updateLine(int id, ProductionLineDraft draft);

  Future<ApiResult<void>> deleteLine(int id);
}
