import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../models/production_mappers.dart';

abstract class ProductionLookupRemoteDataSource {
  Future<List<Map<String, dynamic>>> searchProducts({String? search});

  Future<List<Map<String, dynamic>>> searchFormulas({String? search});

  Future<List<Map<String, dynamic>>> searchWarehouses({String? search});

  Future<List<Map<String, dynamic>>> searchReceivedRawMaterials({
    String? search,
  });
}

class DioProductionLookupRemoteDataSource
    implements ProductionLookupRemoteDataSource {
  final Dio _dio;
  final Map<String, CancelToken> _tokens = {};

  DioProductionLookupRemoteDataSource(this._dio);

  @override
  Future<List<Map<String, dynamic>>> searchProducts({String? search}) {
    return _fetchLookup(ApiConstants.products, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchFormulas({String? search}) {
    return _fetchLookup(ApiConstants.formulas, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchWarehouses({String? search}) {
    return _fetchLookup(ApiConstants.warehouses, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchReceivedRawMaterials({
    String? search,
  }) {
    return _fetchLookup(ApiConstants.receivedRawMaterials, search: search);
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
