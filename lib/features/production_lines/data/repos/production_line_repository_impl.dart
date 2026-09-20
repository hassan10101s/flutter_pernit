import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/production_line.dart';
import '../../domain/repos/production_line_repository.dart';
import '../datasources/production_line_remote_data_source.dart';
import '../models/production_line_model.dart';

class ProductionLineRepositoryImpl implements ProductionLineRepository {
  final ProductionLineRemoteDataSource _dataSource;
  final ApiErrorHandler _errorHandler;

  ProductionLineRepositoryImpl(this._dataSource, this._errorHandler);

  @override
  Future<ApiResult<List<ProductionLine>>> fetchLines({int page = 1, String? search}) async {
    try {
      final result = await _dataSource.fetchLines(page: page, search: search);
      final lines = result.items.map(ProductionLineModel.fromJson).toList(growable: false);
      return ApiSuccess(lines);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<ProductionLine>> fetchLine(int id) async {
    try {
      final result = await _dataSource.fetchLine(id);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<ProductionLine>> createLine(ProductionLineDraft draft) async {
    try {
      final model = ProductionLineModel.fromDraft(draft);
      final result = await _dataSource.createLine(model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<ProductionLine>> updateLine(int id, ProductionLineDraft draft) async {
    try {
      final model = ProductionLineModel.fromDraft(draft);
      final result = await _dataSource.updateLine(id, model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<void>> deleteLine(int id) async {
    try {
      await _dataSource.deleteLine(id);
      return const ApiSuccess(null);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }
}
