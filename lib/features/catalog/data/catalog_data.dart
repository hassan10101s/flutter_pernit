import 'package:dio/dio.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/api_error_handler.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_code.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/connection_checker.dart';
import '../../../core/network/idempotency_interceptor.dart';
import '../domain/catalog_domain.dart';

class CatalogPagePayload {
  final List<Map<String, dynamic>> items;
  final int count;
  final bool hasMore;

  const CatalogPagePayload({
    required this.items,
    required this.count,
    required this.hasMore,
  });
}

abstract class CatalogRemoteDataSource {
  Future<CatalogPagePayload> fetchProducts(ProductQuery query);
  Future<Map<String, dynamic>> fetchProduct(int id);
  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updateProduct(int id, Map<String, dynamic> data);
  Future<void> deleteProduct(int id);

  Future<Map<String, dynamic>> createPackage(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updatePackage(int id, Map<String, dynamic> data);
  Future<void> deletePackage(int id);

  Future<CatalogPagePayload> fetchFormulas(FormulaQuery query);
  Future<Map<String, dynamic>> fetchFormula(int id);
  Future<Map<String, dynamic>> createFormula(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updateFormula(int id, Map<String, dynamic> data);
  Future<void> deleteFormula(int id);
  Future<Map<String, dynamic>> formulaAction(int id, String action);

  Future<List<Map<String, dynamic>>> searchLookups(
    CatalogLookupType type, {
    String? search,
  });
}

class DioCatalogRemoteDataSource implements CatalogRemoteDataSource {
  final Dio _dio;
  CancelToken? _productsToken;
  CancelToken? _formulasToken;
  final Map<CatalogLookupType, CancelToken> _lookupTokens = {};

  DioCatalogRemoteDataSource(this._dio);

  @override
  Future<CatalogPagePayload> fetchProducts(ProductQuery query) async {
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
    return _page(response.data);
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
  ) =>
      _writeMap('put', '${ApiConstants.products}$id/', data, idempotent: false);

  @override
  Future<void> deleteProduct(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.products}$id/');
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
  Future<CatalogPagePayload> fetchFormulas(FormulaQuery query) async {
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
    return _page(response.data);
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
    final response = await _dio.get<dynamic>(
      endpoint,
      queryParameters: {
        'page': 1,
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
      },
      cancelToken: token,
    );
    return _items(response.data);
  }

  Future<Map<String, dynamic>> _getMap(String endpoint) async {
    final response = await _dio.get<dynamic>(endpoint);
    return _map(response.data);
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
    return _map(response.data);
  }
}

class CatalogRepositoryImpl implements CatalogRepository {
  final CatalogRemoteDataSource _remote;
  final ConnectionChecker _connectionChecker;
  final ApiErrorHandler _errorHandler;
  final EnvConfig _envConfig;

  const CatalogRepositoryImpl(
    this._remote,
    this._connectionChecker,
    this._errorHandler,
    this._envConfig,
  );

  @override
  Future<ApiResult<CatalogPage<Product>>> loadProducts(ProductQuery query) =>
      _execute(() async {
        final payload = await _remote.fetchProducts(query);
        return CatalogPage(
          items: payload.items.map(_product).toList(growable: false),
          count: payload.count,
          page: query.page,
          hasMore: payload.hasMore,
        );
      });

  @override
  Future<ApiResult<Product>> loadProduct(int id) =>
      _validated(id > 0, () async => _product(await _remote.fetchProduct(id)));

  @override
  Future<ApiResult<Product>> createProduct(ProductDraft draft) => _validated(
    draft.isValid,
    () async => _product(await _remote.createProduct(_productPayload(draft))),
  );

  @override
  Future<ApiResult<Product>> updateProduct(int id, ProductDraft draft) =>
      _validated(
        id > 0 && draft.isValid,
        () async =>
            _product(await _remote.updateProduct(id, _productPayload(draft))),
      );

  @override
  Future<ApiResult<bool>> deleteProduct(int id) => _validated(id > 0, () async {
    await _remote.deleteProduct(id);
    return true;
  });

  @override
  Future<ApiResult<ProductPackageSpec>> createPackage(
    ProductPackageDraft draft,
  ) => _validated(
    draft.isValid,
    () async => _package(await _remote.createPackage(_packagePayload(draft))),
  );

  @override
  Future<ApiResult<ProductPackageSpec>> updatePackage(
    int id,
    ProductPackageDraft draft,
  ) => _validated(
    id > 0 && draft.isValid,
    () async =>
        _package(await _remote.updatePackage(id, _packagePayload(draft))),
  );

  @override
  Future<ApiResult<bool>> deletePackage(int id) => _validated(id > 0, () async {
    await _remote.deletePackage(id);
    return true;
  });

  @override
  Future<ApiResult<CatalogPage<Formula>>> loadFormulas(FormulaQuery query) =>
      _execute(() async {
        final payload = await _remote.fetchFormulas(query);
        return CatalogPage(
          items: payload.items.map(_formula).toList(growable: false),
          count: payload.count,
          page: query.page,
          hasMore: payload.hasMore,
        );
      });

  @override
  Future<ApiResult<Formula>> loadFormula(int id) =>
      _validated(id > 0, () async => _formula(await _remote.fetchFormula(id)));

  @override
  Future<ApiResult<Formula>> createFormula(FormulaDraft draft) => _validated(
    draft.isValid,
    () async => _formula(await _remote.createFormula(_formulaPayload(draft))),
  );

  @override
  Future<ApiResult<Formula>> updateFormula(int id, FormulaDraft draft) =>
      _validated(
        id > 0 && draft.isValid,
        () async =>
            _formula(await _remote.updateFormula(id, _formulaPayload(draft))),
      );

  @override
  Future<ApiResult<bool>> deleteFormula(int id) => _validated(id > 0, () async {
    await _remote.deleteFormula(id);
    return true;
  });

  @override
  Future<ApiResult<Formula>> approveFormula(int id) =>
      _formulaAction(id, 'approve');

  @override
  Future<ApiResult<Formula>> createFormulaVersion(int id) =>
      _formulaAction(id, 'new-version');

  @override
  Future<ApiResult<Formula>> setDefaultFormula(int id) =>
      _formulaAction(id, 'set-default');

  Future<ApiResult<Formula>> _formulaAction(int id, String action) =>
      _validated(
        id > 0,
        () async => _formula(await _remote.formulaAction(id, action)),
      );

  @override
  Future<ApiResult<List<CatalogLookup>>> searchLookups(
    CatalogLookupType type, {
    String? search,
  }) => _execute(() async {
    final payload = await _remote.searchLookups(type, search: search);
    return payload
        .map((json) => _lookup(json, type))
        .where((item) => item.id > 0 && item.label.isNotEmpty)
        .toList(growable: false);
  });

  Future<ApiResult<T>> _validated<T>(
    bool isValid,
    Future<T> Function() request,
  ) {
    if (!isValid) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _execute(request);
  }

  Future<ApiResult<T>> _execute<T>(Future<T> Function() request) async {
    if (!_envConfig.hasApiBaseUrl) {
      return const ApiFailure(
        Failure(
          code: FailureCode.unknown,
          messageKey: 'failureConfigurationMissing',
        ),
      );
    }
    if (!await _connectionChecker.hasConnection) {
      return const ApiFailure(
        Failure(
          code: FailureCode.internetRequired,
          messageKey: 'failureNetwork',
        ),
      );
    }
    try {
      return ApiSuccess(await request());
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }
}

CatalogPagePayload _page(Object? payload) {
  if (payload is Map) {
    final map = Map<String, dynamic>.from(payload);
    final items = _items(map);
    return CatalogPagePayload(
      items: items,
      count: _int(map['count']) ?? items.length,
      hasMore: map['next'] != null,
    );
  }
  final items = _items(payload);
  return CatalogPagePayload(items: items, count: items.length, hasMore: false);
}

List<Map<String, dynamic>> _items(Object? payload) {
  final source = payload is Map ? payload['results'] : payload;
  if (source is! List) return const [];
  return source
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
}

Map<String, dynamic> _map(Object? payload) {
  if (payload is Map) return Map<String, dynamic>.from(payload);
  throw const FormatException('Expected object response');
}

Product _product(Map<String, dynamic> json) {
  return Product(
    id: _int(json['id']) ?? 0,
    shortCode: _string(json['short_code']),
    name: _string(json['name']),
    categoryId: _int(json['category']) ?? 0,
    category: _relation(json['category_detail']),
    baseUnitId: _int(json['base_unit']) ?? 0,
    baseUnit: _relation(json['base_unit_detail']),
    reworkRawMaterialId: _int(json['rework_raw_material']),
    reworkRawMaterial: _relation(json['rework_raw_material_detail']),
    reworkWarehouseId: _int(json['rework_warehouse']),
    reworkWarehouse: _relation(json['rework_warehouse_detail']),
    wasteWarehouseId: _int(json['waste_warehouse']),
    wasteWarehouse: _relation(json['waste_warehouse_detail']),
    formulaVersions: _mapList(json['formula_versions'])
        .map(
          (item) => ProductFormulaSummary(
            id: _int(item['id']) ?? 0,
            code: _string(item['code']),
            name: _string(item['name']),
            version: _int(item['version']) ?? 0,
            status: _string(item['status']),
            isDefault: item['is_default'] == true,
          ),
        )
        .toList(growable: false),
    packageSpecs: _mapList(json['package_specs'])
        .map((item) => _package(item, productFallback: json))
        .toList(growable: false),
    productionReady: json['production_ready'] == true,
  );
}

ProductPackageSpec _package(
  Map<String, dynamic> json, {
  Map<String, dynamic>? productFallback,
}) {
  return ProductPackageSpec(
    id: _int(json['id']) ?? 0,
    productId: _int(json['product']) ?? _int(productFallback?['id']) ?? 0,
    productName: _string(json['product_name']).isNotEmpty
        ? _string(json['product_name'])
        : _string(productFallback?['name']),
    name: _string(json['name']),
    packageWeightKg: _string(json['package_weight_kg']),
    isDefault: json['is_default'] == true,
    isActive: json['is_active'] != false,
  );
}

Formula _formula(Map<String, dynamic> json) {
  final productRelation = _relation(json['product_detail']);
  return Formula(
    id: _int(json['id']) ?? 0,
    productId: _int(json['product']),
    productName: productRelation?.label ?? _string(json['product_name']),
    code: _string(json['code']),
    name: _string(json['name']),
    version: _int(json['version']) ?? 0,
    batchSizeKg: _string(json['batch_size_kg']),
    status: _string(json['status']),
    isDefault: json['is_default'] == true,
    supersedesId: _int(json['supersedes']),
    createdById: _int(json['created_by']),
    createdByName: _nullableString(json['created_by_name']),
    approvedById: _int(json['approved_by']),
    approvedByName: _nullableString(json['approved_by_name']),
    approvedAt: _date(json['approved_at']),
    ingredients: _mapList(json['ingredients'])
        .map(
          (item) => FormulaIngredient(
            id: _int(item['id']) ?? 0,
            rawMaterialId: _int(item['raw_material']) ?? 0,
            rawMaterialName: _string(item['raw_material_name']),
            percentage: _string(item['percentage']),
            plannedQuantityKg: _string(item['planned_quantity_kg']),
          ),
        )
        .toList(growable: false),
    createdAt: _date(json['created_at']),
  );
}

CatalogLookup _lookup(Map<String, dynamic> json, CatalogLookupType type) {
  final labelKeys = switch (type) {
    CatalogLookupType.productCategories => const ['name', 'category_name'],
    CatalogLookupType.units => const ['name', 'short_code'],
    CatalogLookupType.rawMaterials => const ['name', 'short_code'],
    CatalogLookupType.warehouses => const ['name', 'warehouse_name'],
    CatalogLookupType.products => const ['name', 'short_code'],
  };
  final label = labelKeys
      .map((key) => _string(json[key]))
      .firstWhere((value) => value.isNotEmpty, orElse: () => '');
  final code = _string(json['short_code']);
  return CatalogLookup(
    id: _int(json['id']) ?? 0,
    label: label,
    subtitle: code.isEmpty || code == label ? null : code,
  );
}

RelationDisplay? _relation(Object? value) {
  if (value is! Map) return null;
  final json = Map<String, dynamic>.from(value);
  return RelationDisplay(
    id: _int(json['id']) ?? 0,
    label: _string(json['display_name']).isNotEmpty
        ? _string(json['display_name'])
        : _string(json['label']).isNotEmpty
        ? _string(json['label'])
        : _string(json['name']),
    code: _nullableString(json['code'] ?? json['short_code']),
  );
}

Map<String, dynamic> _productPayload(ProductDraft draft) => {
  'short_code': draft.shortCode.trim(),
  'name': draft.name.trim(),
  'category': draft.categoryId,
  'base_unit': draft.baseUnitId,
  'rework_raw_material': draft.reworkRawMaterialId,
  'rework_warehouse': draft.reworkWarehouseId,
  'waste_warehouse': draft.wasteWarehouseId,
};

Map<String, dynamic> _packagePayload(ProductPackageDraft draft) => {
  'product': draft.productId,
  'name': draft.name.trim(),
  'package_weight_kg': draft.packageWeightKg.trim(),
  'is_default': draft.isDefault,
  'is_active': draft.isActive,
};

Map<String, dynamic> _formulaPayload(FormulaDraft draft) => {
  'product': draft.productId,
  'code': draft.code.trim(),
  'name': draft.name.trim(),
  'batch_size_kg': draft.batchSizeKg.trim(),
  'ingredients': draft.ingredients
      .map(
        (item) => {
          'raw_material_id': item.rawMaterialId,
          'percentage': item.percentage.trim(),
        },
      )
      .toList(growable: false),
};

List<Map<String, dynamic>> _mapList(Object? value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
}

int? _int(Object? value) => switch (value) {
  int value => value,
  String value => int.tryParse(value),
  _ => null,
};

String _string(Object? value) => value?.toString().trim() ?? '';
String? _nullableString(Object? value) {
  final text = _string(value);
  return text.isEmpty ? null : text;
}

DateTime? _date(Object? value) => DateTime.tryParse(_string(value));
