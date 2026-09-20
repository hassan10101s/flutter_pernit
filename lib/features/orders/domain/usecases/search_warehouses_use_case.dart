import '../../../../core/errors/api_result.dart';
import '../entities/order_lookup.dart';
import '../repos/order_lookup_repository.dart';

class SearchWarehousesUseCase {
  final OrderLookupRepository _repository;

  const SearchWarehousesUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchWarehouses(search: search);
  }
}
