import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../domain/catalog_domain.dart';
import '../models/catalog_mappers.dart';
import 'catalog_remote_data_source.dart';

class DioCatalogRemoteDataSource implements CatalogRemoteDataSource {
  final Dio _dio;
  CancelToken? _productsToken;
  CancelToken? _packagesToken;
  CancelToken? _formulasToken;
  final Map<CatalogLookupType, CancelToken> _lookupTokens = {};

  DioCatalogRemoteDataSource(this._dio);

  @override
  Future<PagePayload> fetchProducts(ProductQuery query) async {
    _productsToken?.cancel();
    _productsToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.products,
      queryParameters: {
        'page': query.page,
        'ordering': query.ordering,
        if (query.search?.trim().isNotEmpty ?? false)
          'search': query.search!.trim(),
      },
      cancelToken: _productsToken,
    );
    return pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> fetchProduct(int id) =>
      _getMap('${ApiConstants.products}$id/');

  @override
  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> data) =>
      _writeMap('post', ApiConstants.products, data, idempotent: false);

  @override
  Future<Map<String, dynamic>> updateProduct(
    int id,
    Map<String, dynamic> data,
  ) => _writeMap('put', '${ApiConstants.products}$id/', data);

  @override
  Future<void> deleteProduct(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.products}$id/');
  }

  /// Loads every package spec of [productId] from the dedicated
  /// product-package-specs endpoint. The product payload embeds
  /// `package_specs`, but that embedded list is not refreshed right after
  /// a package is created/updated on the server, so the form must read the
  /// specs from their own endpoint (same source the packing lookup uses).
  @override
  Future<List<Map<String, dynamic>>> fetchPackages(int productId) async {
    _packagesToken?.cancel();
    final token = CancelToken();
    _packagesToken = token;
    final items = <Map<String, dynamic>>[];
    var page = 1;
    while (true) {
      final response = await _dio.get<dynamic>(
        ApiConstants.productPackageSpecs,
        queryParameters: {'page': page, 'product': productId},
        cancelToken: token,
      );
      final payload = pageFromPayload(response.data);
      items.addAll(payload.items);
      if (!payload.hasMore) return items;
      page++;
    }
  }

  @override
  Future<Map<String, dynamic>> createPackage(Map<String, dynamic> data) =>
      _writeMap('post', ApiConstants.productPackageSpecs, data);

  @override
  Future<Map<String, dynamic>> updatePackage(
    int id,
    Map<String, dynamic> data,
  ) => _writeMap('put', '${ApiConstants.productPackageSpecs}$id/', data);

  @override
  Future<void> deletePackage(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.productPackageSpecs}$id/');
  }

  @override
  Future<PagePayload> fetchFormulas(FormulaQuery query) async {
    _formulasToken?.cancel();
    _formulasToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.formulas,
      queryParameters: {
        'page': query.page,
        'ordering': query.ordering,
        if (query.search?.trim().isNotEmpty ?? false)
          'search': query.search!.trim(),
        if (query.productId != null) 'product': query.productId,
        if (query.status?.trim().isNotEmpty ?? false)
          'status': query.status!.trim(),
        if (query.isDefault != null) 'is_default': query.isDefault,
      },
      cancelToken: _formulasToken,
    );
    return pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> fetchFormula(int id) =>
      _getMap('${ApiConstants.formulas}$id/');

  @override
  Future<Map<String, dynamic>> createFormula(Map<String, dynamic> data) =>
      _writeMap('post', ApiConstants.formulas, data);

  @override
  Future<Map<String, dynamic>> updateFormula(
    int id,
    Map<String, dynamic> data,
  ) => _writeMap('put', '${ApiConstants.formulas}$id/', {
    'name': data['name'],
    'batch_size_kg': data['batch_size_kg'],
    'ingredients': data['ingredients'],
  });

  @override
  Future<void> deleteFormula(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.formulas}$id/');
  }

  @override
  Future<Map<String, dynamic>> formulaAction(int id, String action) =>
      _writeMap(
        'post',
        ApiConstants.formulaAction(id, action),
        const <String, dynamic>{},
      );

  @override
  Future<List<Map<String, dynamic>>> searchLookups(
    CatalogLookupType type, {
    String? search,
  }) async {
    _lookupTokens[type]?.cancel();
    final token = CancelToken();
    _lookupTokens[type] = token;
    final endpoint = switch (type) {
      CatalogLookupType.productCategories => ApiConstants.productCategories,
      CatalogLookupType.units => ApiConstants.units,
      CatalogLookupType.rawMaterials => ApiConstants.rawMaterials,
      CatalogLookupType.warehouses => ApiConstants.warehouses,
      CatalogLookupType.products => ApiConstants.products,
    };
    final formulaLookup =
        type == CatalogLookupType.products ||
        type == CatalogLookupType.rawMaterials;
    final response = await _dio.get<dynamic>(
      formulaLookup ? '${ApiConstants.formulas}ingredients-lookup/' : endpoint,
      queryParameters: {
        if (formulaLookup)
          'kind': type == CatalogLookupType.products ? 'product' : 'raw',
        'page': 1,
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
      },
      cancelToken: token,
    );
    return itemsFromPayload(response.data);
  }

  Future<Map<String, dynamic>> _getMap(String endpoint) async {
    final response = await _dio.get<dynamic>(endpoint);
    return payloadToMap(response.data);
  }

  Future<Map<String, dynamic>> _writeMap(
    String method,
    String endpoint,
    Map<String, dynamic> data, {
    bool idempotent = true,
  }) async {
    final options = Options(
      method: method.toUpperCase(),
      extra: idempotent
          ? const {IdempotencyInterceptor.requiredExtraKey: true}
          : const {},
    );
    final response = await _dio.request<dynamic>(
      endpoint,
      data: data,
      options: options,
    );
    final statusCode = response.statusCode ?? 0;
    if (statusCode >= 400) {
      throw DioException.badResponse(
        statusCode: statusCode,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    return payloadToMap(response.data);
  }
}
