import 'package:equatable/equatable.dart';

import '../../../core/errors/api_result.dart';

class ProductionLookup extends Equatable {
  final int id;
  final String label;
  final String? subtitle;
  final Map<String, String> metadata;

  const ProductionLookup({
    required this.id,
    required this.label,
    this.subtitle,
    this.metadata = const {},
  });

  @override
  List<Object?> get props => [id, label, subtitle, metadata];
}

class ProductionPage<T> extends Equatable {
  final List<T> items;
  final int page;
  final int totalCount;
  final bool hasMore;

  const ProductionPage({
    required this.items,
    required this.page,
    required this.totalCount,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [items, page, totalCount, hasMore];
}

class ProductionOrder extends Equatable {
  final int id;
  final String orderNo;
  final int productId;
  final String? productName;
  final int formulaId;
  final String? formulaName;
  final String totalTons;
  final String status;
  final DateTime? scheduledStart;
  final DateTime? actualStart;
  final DateTime? actualEnd;
  final int? warehouseFinishedGoodsId;
  final String? warehouseFinishedGoodsName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductionOrder({
    required this.id,
    required this.orderNo,
    required this.productId,
    this.productName,
    required this.formulaId,
    this.formulaName,
    required this.totalTons,
    required this.status,
    this.scheduledStart,
    this.actualStart,
    this.actualEnd,
    this.warehouseFinishedGoodsId,
    this.warehouseFinishedGoodsName,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    orderNo,
    productId,
    productName,
    formulaId,
    formulaName,
    totalTons,
    status,
    scheduledStart,
    actualStart,
    actualEnd,
    warehouseFinishedGoodsId,
    warehouseFinishedGoodsName,
    createdAt,
    updatedAt,
  ];
}

class ProductionMaterial extends Equatable {
  final int id;
  final int productionOrderId;
  final int receivedRawMaterialId;
  final String rawMaterialName;
  final String? quantityTons;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductionMaterial({
    required this.id,
    required this.productionOrderId,
    required this.receivedRawMaterialId,
    required this.rawMaterialName,
    this.quantityTons,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    productionOrderId,
    receivedRawMaterialId,
    rawMaterialName,
    quantityTons,
    createdAt,
    updatedAt,
  ];
}

class ProductionOrderDraft extends Equatable {
  final int productId;
  final int formulaId;
  final String totalTons;
  final String status;
  final DateTime? scheduledStart;
  final int? warehouseFinishedGoodsId;

  const ProductionOrderDraft({
    required this.productId,
    required this.formulaId,
    required this.totalTons,
    this.status = 'planned',
    this.scheduledStart,
    this.warehouseFinishedGoodsId,
  });

  bool get isValid {
    return productId > 0 &&
        formulaId > 0 &&
        double.tryParse(totalTons.trim()) != null &&
        double.parse(totalTons.trim()) > 0 &&
        status.trim().isNotEmpty;
  }

  @override
  List<Object?> get props => [
    productId,
    formulaId,
    totalTons,
    status,
    scheduledStart,
    warehouseFinishedGoodsId,
  ];
}

class ProductionMaterialDraft extends Equatable {
  final int productionOrderId;
  final int receivedRawMaterialId;
  final String? quantityTons;

  const ProductionMaterialDraft({
    required this.productionOrderId,
    required this.receivedRawMaterialId,
    this.quantityTons,
  });

  bool get isValid {
    final quantity = quantityTons?.trim();
    return productionOrderId > 0 &&
        receivedRawMaterialId > 0 &&
        (quantity == null ||
            quantity.isEmpty ||
            (double.tryParse(quantity) != null && double.parse(quantity) > 0));
  }

  @override
  List<Object?> get props => [
    productionOrderId,
    receivedRawMaterialId,
    quantityTons,
  ];
}

class ProductionOrderQuery extends Equatable {
  final int page;
  final String? search;
  final String? status;

  const ProductionOrderQuery({this.page = 1, this.search, this.status});

  @override
  List<Object?> get props => [page, search, status];
}

abstract class ProductionOrderRepository {
  Future<ApiResult<ProductionPage<ProductionOrder>>> loadOrders(
    ProductionOrderQuery query,
  );

  Future<ApiResult<ProductionOrder>> loadOrder(int id);

  Future<ApiResult<ProductionOrder>> createOrder(ProductionOrderDraft draft);

  Future<ApiResult<ProductionOrder>> updateOrder(
    int id,
    ProductionOrderDraft draft,
  );

  Future<ApiResult<bool>> deleteOrder(int id);

  Future<ApiResult<ProductionPage<ProductionMaterial>>> loadMaterials({
    required int orderId,
    required int page,
  });

  Future<ApiResult<ProductionMaterial>> createMaterial(
    ProductionMaterialDraft draft,
  );

  Future<ApiResult<ProductionMaterial>> updateMaterial(
    int id,
    ProductionMaterialDraft draft,
  );

  Future<ApiResult<bool>> deleteMaterial(int id);

  Future<ApiResult<ProductionOrder>> reserveMaterials(ProductionOrder order);

  Future<ApiResult<ProductionOrder>> updateStatus(int id, String status);

  Future<ApiResult<List<ProductionLookup>>> searchProducts({String? search});

  Future<ApiResult<List<ProductionLookup>>> searchFormulas({String? search});

  Future<ApiResult<List<ProductionLookup>>> searchWarehouses({String? search});

  Future<ApiResult<List<ProductionLookup>>> searchReceivedRawMaterials({
    String? search,
  });
}

class LoadProductionOrdersUseCase {
  final ProductionOrderRepository _repository;

  const LoadProductionOrdersUseCase(this._repository);

  Future<ApiResult<ProductionPage<ProductionOrder>>> call(
    ProductionOrderQuery query,
  ) {
    return _repository.loadOrders(query);
  }
}

class LoadProductionOrderByIdUseCase {
  final ProductionOrderRepository _repository;

  const LoadProductionOrderByIdUseCase(this._repository);

  Future<ApiResult<ProductionOrder>> call(int id) {
    return _repository.loadOrder(id);
  }
}

class CreateProductionOrderUseCase {
  final ProductionOrderRepository _repository;

  const CreateProductionOrderUseCase(this._repository);

  Future<ApiResult<ProductionOrder>> call(ProductionOrderDraft draft) {
    return _repository.createOrder(draft);
  }
}

class UpdateProductionOrderUseCase {
  final ProductionOrderRepository _repository;

  const UpdateProductionOrderUseCase(this._repository);

  Future<ApiResult<ProductionOrder>> call(int id, ProductionOrderDraft draft) {
    return _repository.updateOrder(id, draft);
  }
}

class DeleteProductionOrderUseCase {
  final ProductionOrderRepository _repository;

  const DeleteProductionOrderUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteOrder(id);
  }
}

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

class CreateProductionMaterialUseCase {
  final ProductionOrderRepository _repository;

  const CreateProductionMaterialUseCase(this._repository);

  Future<ApiResult<ProductionMaterial>> call(ProductionMaterialDraft draft) {
    return _repository.createMaterial(draft);
  }
}

class UpdateProductionMaterialUseCase {
  final ProductionOrderRepository _repository;

  const UpdateProductionMaterialUseCase(this._repository);

  Future<ApiResult<ProductionMaterial>> call(
    int id,
    ProductionMaterialDraft draft,
  ) {
    return _repository.updateMaterial(id, draft);
  }
}

class DeleteProductionMaterialUseCase {
  final ProductionOrderRepository _repository;

  const DeleteProductionMaterialUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteMaterial(id);
  }
}

class ReserveMaterialsUseCase {
  final ProductionOrderRepository _repository;

  const ReserveMaterialsUseCase(this._repository);

  Future<ApiResult<ProductionOrder>> call(ProductionOrder order) {
    return _repository.reserveMaterials(order);
  }
}

class UpdateProductionStatusUseCase {
  final ProductionOrderRepository _repository;

  const UpdateProductionStatusUseCase(this._repository);

  Future<ApiResult<ProductionOrder>> call(int id, String status) {
    return _repository.updateStatus(id, status);
  }
}

class ProductionSearchProductsUseCase {
  final ProductionOrderRepository _repository;

  const ProductionSearchProductsUseCase(this._repository);

  Future<ApiResult<List<ProductionLookup>>> call({String? search}) {
    return _repository.searchProducts(search: search);
  }
}

class ProductionSearchFormulasUseCase {
  final ProductionOrderRepository _repository;

  const ProductionSearchFormulasUseCase(this._repository);

  Future<ApiResult<List<ProductionLookup>>> call({String? search}) {
    return _repository.searchFormulas(search: search);
  }
}

class ProductionSearchWarehousesUseCase {
  final ProductionOrderRepository _repository;

  const ProductionSearchWarehousesUseCase(this._repository);

  Future<ApiResult<List<ProductionLookup>>> call({String? search}) {
    return _repository.searchWarehouses(search: search);
  }
}

class ProductionSearchReceivedRawMaterialsUseCase {
  final ProductionOrderRepository _repository;

  const ProductionSearchReceivedRawMaterialsUseCase(this._repository);

  Future<ApiResult<List<ProductionLookup>>> call({String? search}) {
    return _repository.searchReceivedRawMaterials(search: search);
  }
}
