import '../../../../core/errors/api_result.dart';
import '../entities/order_lookup.dart';
import '../repos/order_lookup_repository.dart';

class SearchRawMaterialsUseCase {
  final OrderLookupRepository _repository;

  const SearchRawMaterialsUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchRawMaterials(search: search);
  }
}
