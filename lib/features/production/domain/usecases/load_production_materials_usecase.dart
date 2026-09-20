import '../../../../core/errors/api_result.dart';
import '../entities/production_material.dart';
import '../entities/production_page.dart';
import '../repos/production_order_repository.dart';

class LoadProductionMaterialsUseCase {
  final ProductionOrderRepository _repository;

  const LoadProductionMaterialsUseCase(this._repository);

  Future<ApiResult<ProductionPage<ProductionMaterial>>> call({
    required int orderId,
    required int page,
  }) {
    return _repository.loadMaterials(orderId: orderId, page: page);
  }
}
