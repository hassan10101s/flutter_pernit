import '../../../../core/errors/api_result.dart';
import '../entities/order_lookup.dart';

abstract class OrderLookupRepository {
  Future<ApiResult<List<OrderLookup>>> searchSuppliers({String? search});

  Future<ApiResult<List<OrderLookup>>> searchCustomers({String? search});

  Future<ApiResult<List<OrderLookup>>> searchRawMaterials({String? search});

  Future<ApiResult<List<OrderLookup>>> searchProducts({String? search});

  Future<ApiResult<List<OrderLookup>>> searchWarehouses({String? search});

  Future<ApiResult<List<OrderLookup>>> searchFormulas({String? search});

  Future<ApiResult<List<OrderLookup>>> searchReceivedRawMaterials({
    String? search,
  });

  Future<ApiResult<List<OrderLookup>>> searchUnits({String? search});
}
