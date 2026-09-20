import '../../../../core/errors/api_result.dart';
import '../entities/production_lookup.dart';
import '../entities/production_workflow_lookup_type.dart';
import '../repos/production_workflow_repository.dart';

class ProductionSearchWipWarehousesUseCase {
  final ProductionWorkflowRepository _repository;

  const ProductionSearchWipWarehousesUseCase(this._repository);

  Future<ApiResult<List<ProductionLookup>>> call({String? search}) {
    return _repository.searchLookups(
      ProductionWorkflowLookupType.warehouses,
      search: search,
      warehouseType: 'production_wip',
    );
  }
}
