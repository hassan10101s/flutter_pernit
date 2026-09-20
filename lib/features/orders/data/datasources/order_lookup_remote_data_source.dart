import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/helpers/json_helpers.dart';

abstract class OrderLookupRemoteDataSource {
  Future<List<Map<String, dynamic>>> searchSuppliers({String? search});

  Future<List<Map<String, dynamic>>> searchCustomers({String? search});

  Future<List<Map<String, dynamic>>> searchRawMaterials({String? search});

  Future<List<Map<String, dynamic>>> searchProducts({String? search});

  Future<List<Map<String, dynamic>>> searchWarehouses({String? search});

  Future<List<Map<String, dynamic>>> searchFormulas({String? search});

  Future<List<Map<String, dynamic>>> searchReceivedRawMaterials({
    String? search,
  });

  Future<List<Map<String, dynamic>>> searchUnits({String? search});
}

class DioOrderLookupRemoteDataSource implements OrderLookupRemoteDataSource {
  final Dio _dio;
  final Map<String, CancelToken> _tokens = {};

  DioOrderLookupRemoteDataSource(this._dio);

  @override
  Future<List<Map<String, dynamic>>> searchSuppliers({String? search}) {
    return _fetchLookup(ApiConstants.suppliers, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchCustomers({String? search}) {
    return _fetchLookup(ApiConstants.customers, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchRawMaterials({String? search}) {
    return _fetchLookup(ApiConstants.rawMaterials, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchProducts({String? search}) {
    return _fetchLookup(ApiConstants.products, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchWarehouses({String? search}) {
    return _fetchLookup(ApiConstants.warehouses, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchFormulas({String? search}) {
    return _fetchLookup(ApiConstants.formulas, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchReceivedRawMaterials({
    String? search,
  }) {
    return _fetchLookup(ApiConstants.receivedRawMaterials, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchUnits({String? search}) {
    return _fetchLookup(ApiConstants.units, search: search);
  }

  Future<List<Map<String, dynamic>>> _fetchLookup(
    String endpoint, {
    String? search,
  }) async {
    _tokens[endpoint]?.cancel();
    final token = CancelToken();
    _tokens[endpoint] = token;

    final response = await _dio.get<dynamic>(
      endpoint,
      queryParameters: {
        'page': 1,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
      cancelToken: token,
    );

    return listFromPayload(response.data);
  }
}
