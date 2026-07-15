import 'package:equatable/equatable.dart';

import '../../../core/errors/api_result.dart';
import '../../../core/pagination/paginated_page.dart';

class OrderLookup extends Equatable {
  final int id;
  final String label;
  final String? subtitle;
  final Map<String, String> metadata;

  const OrderLookup({
    required this.id,
    required this.label,
    this.subtitle,
    this.metadata = const {},
  });

  @override
  List<Object?> get props => [id, label, subtitle, metadata];
}

typedef OrderPage<T> = PaginatedPage<T>;

class PurchaseOrder extends Equatable {
  final int id;
  final int supplierId;
  final String supplierName;
  final String status;
  final DateTime? expectedDate;
  final String totalAmount;
  final String totalQuantity;
  final String? notes;
  final bool isClosed;
  final DateTime? closedAt;
  final String? closedByUsername;
  final String? closeReason;
  final int? createdById;
  final String? createdByUsername;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PurchaseOrder({
    required this.id,
    required this.supplierId,
    required this.supplierName,
    required this.status,
    required this.totalAmount,
    required this.totalQuantity,
    required this.isClosed,
    this.expectedDate,
    this.notes,
    this.closedAt,
    this.closedByUsername,
    this.closeReason,
    this.createdById,
    this.createdByUsername,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    supplierId,
    supplierName,
    status,
    expectedDate,
    totalAmount,
    totalQuantity,
    notes,
    isClosed,
    closedAt,
    closedByUsername,
    closeReason,
    createdById,
    createdByUsername,
    createdAt,
    updatedAt,
  ];
}

class PurchaseOrderDetail extends Equatable {
  final int id;
  final int purchaseOrderId;
  final int rawMaterialId;
  final String rawMaterialName;
  final int unitId;
  final String unitName;
  final String quantity;
  final String receivedQuantity;
  final String available;
  final String? priceUnit;
  final String? supplierName;
  final bool purchaseOrderIsClosed;

  const PurchaseOrderDetail({
    required this.id,
    required this.purchaseOrderId,
    required this.rawMaterialId,
    required this.rawMaterialName,
    required this.unitId,
    required this.unitName,
    required this.quantity,
    required this.receivedQuantity,
    required this.available,
    this.priceUnit,
    this.supplierName,
    required this.purchaseOrderIsClosed,
  });

  @override
  List<Object?> get props => [
    id,
    purchaseOrderId,
    rawMaterialId,
    rawMaterialName,
    unitId,
    unitName,
    quantity,
    receivedQuantity,
    available,
    priceUnit,
    supplierName,
    purchaseOrderIsClosed,
  ];
}

class PurchaseOrderDraft extends Equatable {
  final int supplierId;
  final String status;
  final DateTime? expectedDate;
  final String? notes;

  const PurchaseOrderDraft({
    required this.supplierId,
    this.status = 'draft',
    this.expectedDate,
    this.notes,
  });

  bool get isValid =>
      supplierId > 0 &&
      const {'draft', 'ordered', 'received', 'cancelled'}.contains(status);

  @override
  List<Object?> get props => [supplierId, status, expectedDate, notes];
}

class PurchaseOrderDetailDraft extends Equatable {
  final int purchaseOrderId;
  final int rawMaterialId;
  final int unitId;
  final String quantity;
  final String? priceUnit;

  const PurchaseOrderDetailDraft({
    required this.purchaseOrderId,
    required this.rawMaterialId,
    required this.unitId,
    required this.quantity,
    this.priceUnit,
  });

  bool get isValid {
    return purchaseOrderId > 0 &&
        rawMaterialId > 0 &&
        unitId > 0 &&
        double.tryParse(quantity.trim()) != null &&
        double.parse(quantity.trim()) > 0;
  }

  @override
  List<Object?> get props => [
    purchaseOrderId,
    rawMaterialId,
    unitId,
    quantity,
    priceUnit,
  ];
}

class PurchaseOrderQuery extends Equatable {
  final int page;
  final String? search;
  final String? status;
  final bool? isClosed;
  final bool? includeClosed;
  final int? supplierId;
  final int? createdById;
  final DateTime? createdAfter;
  final DateTime? createdBefore;
  final DateTime? expectedAfter;
  final DateTime? expectedBefore;
  final String ordering;

  const PurchaseOrderQuery({
    this.page = 1,
    this.search,
    this.status,
    this.isClosed,
    this.includeClosed,
    this.supplierId,
    this.createdById,
    this.createdAfter,
    this.createdBefore,
    this.expectedAfter,
    this.expectedBefore,
    this.ordering = '-created_at',
  });

  @override
  List<Object?> get props => [
    page,
    search,
    status,
    isClosed,
    includeClosed,
    supplierId,
    createdById,
    createdAfter,
    createdBefore,
    expectedAfter,
    expectedBefore,
    ordering,
  ];
}

class SalesOrder extends Equatable {
  final int id;
  final String orderNo;
  final int customerId;
  final String customerName;
  final int warehouseSourceId;
  final String? warehouseSourceName;
  final String status;
  final DateTime? deliveryDate;
  final String? totalOrdered;
  final String? totalLoaded;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SalesOrder({
    required this.id,
    required this.orderNo,
    required this.customerId,
    required this.customerName,
    required this.warehouseSourceId,
    this.warehouseSourceName,
    required this.status,
    this.deliveryDate,
    this.totalOrdered,
    this.totalLoaded,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    orderNo,
    customerId,
    customerName,
    warehouseSourceId,
    warehouseSourceName,
    status,
    deliveryDate,
    totalOrdered,
    totalLoaded,
    notes,
    createdAt,
    updatedAt,
  ];
}

class SalesOrderDetail extends Equatable {
  final int id;
  final int salesOrderId;
  final int productId;
  final String productName;
  final String quantity;
  final String loadedQuantity;
  final String? priceUnit;

  const SalesOrderDetail({
    required this.id,
    required this.salesOrderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.loadedQuantity,
    this.priceUnit,
  });

  @override
  List<Object?> get props => [
    id,
    salesOrderId,
    productId,
    productName,
    quantity,
    loadedQuantity,
    priceUnit,
  ];
}

class SalesOrderDraft extends Equatable {
  final String orderNo;
  final int customerId;
  final int warehouseSourceId;
  final String status;
  final DateTime? deliveryDate;
  final String? totalOrdered;
  final String? totalLoaded;
  final String? notes;

  const SalesOrderDraft({
    required this.orderNo,
    required this.customerId,
    required this.warehouseSourceId,
    this.status = 'draft',
    this.deliveryDate,
    this.totalOrdered,
    this.totalLoaded,
    this.notes,
  });

  bool get isValid {
    return orderNo.trim().isNotEmpty &&
        customerId > 0 &&
        warehouseSourceId > 0 &&
        status.trim().isNotEmpty;
  }

  @override
  List<Object?> get props => [
    orderNo,
    customerId,
    warehouseSourceId,
    status,
    deliveryDate,
    totalOrdered,
    totalLoaded,
    notes,
  ];
}

class SalesOrderDetailDraft extends Equatable {
  final int salesOrderId;
  final int productId;
  final String quantity;
  final String? loadedQuantity;
  final String? priceUnit;

  const SalesOrderDetailDraft({
    required this.salesOrderId,
    required this.productId,
    required this.quantity,
    this.loadedQuantity,
    this.priceUnit,
  });

  bool get isValid {
    return salesOrderId > 0 &&
        productId > 0 &&
        double.tryParse(quantity.trim()) != null &&
        double.parse(quantity.trim()) > 0;
  }

  @override
  List<Object?> get props => [
    salesOrderId,
    productId,
    quantity,
    loadedQuantity,
    priceUnit,
  ];
}

class SalesOrderQuery extends Equatable {
  final int page;
  final String? search;
  final String? status;

  const SalesOrderQuery({this.page = 1, this.search, this.status});

  @override
  List<Object?> get props => [page, search, status];
}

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

abstract class PurchaseRepository {
  Future<ApiResult<OrderPage<PurchaseOrder>>> loadOrders(
    PurchaseOrderQuery query,
  );

  Future<ApiResult<PurchaseOrder>> loadOrder(int id);

  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft);

  Future<ApiResult<PurchaseOrder>> updateOrder(
    int id,
    PurchaseOrderDraft draft,
  );

  Future<ApiResult<bool>> deleteOrder(int id);

  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  });

  Future<ApiResult<PurchaseOrderDetail>> createDetail(
    PurchaseOrderDetailDraft draft,
  );

  Future<ApiResult<PurchaseOrderDetail>> updateDetail(
    int id,
    PurchaseOrderDetailDraft draft,
  );

  Future<ApiResult<bool>> deleteDetail(int id);

  Future<ApiResult<PurchaseOrder>> closeOrder(int id, {String? reason});

  Future<ApiResult<PurchaseOrder>> reopenOrder(int id, {String? reason});
}

abstract class SalesRepository {
  Future<ApiResult<OrderPage<SalesOrder>>> loadOrders(SalesOrderQuery query);

  Future<ApiResult<SalesOrder>> loadOrder(int id);

  Future<ApiResult<SalesOrder>> createOrder(SalesOrderDraft draft);

  Future<ApiResult<SalesOrder>> updateOrder(int id, SalesOrderDraft draft);

  Future<ApiResult<bool>> deleteOrder(int id);

  Future<ApiResult<OrderPage<SalesOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  });

  Future<ApiResult<SalesOrderDetail>> createDetail(SalesOrderDetailDraft draft);

  Future<ApiResult<SalesOrderDetail>> updateDetail(
    int id,
    SalesOrderDetailDraft draft,
  );

  Future<ApiResult<bool>> deleteDetail(int id);

  Future<ApiResult<SalesOrder>> updateStatus(int id, String status);
}

class SearchSuppliersUseCase {
  final OrderLookupRepository _repository;

  const SearchSuppliersUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchSuppliers(search: search);
  }
}

class SearchCustomersUseCase {
  final OrderLookupRepository _repository;

  const SearchCustomersUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchCustomers(search: search);
  }
}

class SearchRawMaterialsUseCase {
  final OrderLookupRepository _repository;

  const SearchRawMaterialsUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchRawMaterials(search: search);
  }
}

class SearchProductsUseCase {
  final OrderLookupRepository _repository;

  const SearchProductsUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchProducts(search: search);
  }
}

class SearchWarehousesUseCase {
  final OrderLookupRepository _repository;

  const SearchWarehousesUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchWarehouses(search: search);
  }
}

class SearchFormulasUseCase {
  final OrderLookupRepository _repository;

  const SearchFormulasUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchFormulas(search: search);
  }
}

class SearchReceivedRawMaterialsUseCase {
  final OrderLookupRepository _repository;

  const SearchReceivedRawMaterialsUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchReceivedRawMaterials(search: search);
  }
}

class SearchUnitsUseCase {
  final OrderLookupRepository _repository;

  const SearchUnitsUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchUnits(search: search);
  }
}

class LoadPurchaseOrdersUseCase {
  final PurchaseRepository _repository;

  const LoadPurchaseOrdersUseCase(this._repository);

  Future<ApiResult<OrderPage<PurchaseOrder>>> call(PurchaseOrderQuery query) {
    return _repository.loadOrders(query);
  }
}

class LoadPurchaseOrderByIdUseCase {
  final PurchaseRepository _repository;

  const LoadPurchaseOrderByIdUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(int id) {
    return _repository.loadOrder(id);
  }
}

class CreatePurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const CreatePurchaseOrderUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(PurchaseOrderDraft draft) {
    return _repository.createOrder(draft);
  }
}

class UpdatePurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const UpdatePurchaseOrderUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(int id, PurchaseOrderDraft draft) {
    return _repository.updateOrder(id, draft);
  }
}

class DeletePurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const DeletePurchaseOrderUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteOrder(id);
  }
}

class LoadPurchaseOrderDetailsUseCase {
  final PurchaseRepository _repository;

  const LoadPurchaseOrderDetailsUseCase(this._repository);

  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> call({
    required int orderId,
    required int page,
  }) {
    return _repository.loadDetails(orderId: orderId, page: page);
  }
}

class CreatePurchaseOrderDetailUseCase {
  final PurchaseRepository _repository;

  const CreatePurchaseOrderDetailUseCase(this._repository);

  Future<ApiResult<PurchaseOrderDetail>> call(PurchaseOrderDetailDraft draft) {
    return _repository.createDetail(draft);
  }
}

class UpdatePurchaseOrderDetailUseCase {
  final PurchaseRepository _repository;

  const UpdatePurchaseOrderDetailUseCase(this._repository);

  Future<ApiResult<PurchaseOrderDetail>> call(
    int id,
    PurchaseOrderDetailDraft draft,
  ) {
    return _repository.updateDetail(id, draft);
  }
}

class DeletePurchaseOrderDetailUseCase {
  final PurchaseRepository _repository;

  const DeletePurchaseOrderDetailUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteDetail(id);
  }
}

class ClosePurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const ClosePurchaseOrderUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(int id, {String? reason}) {
    return _repository.closeOrder(id, reason: reason);
  }
}

class ReopenPurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const ReopenPurchaseOrderUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(int id, {String? reason}) {
    return _repository.reopenOrder(id, reason: reason);
  }
}

class LoadSalesOrdersUseCase {
  final SalesRepository _repository;

  const LoadSalesOrdersUseCase(this._repository);

  Future<ApiResult<OrderPage<SalesOrder>>> call(SalesOrderQuery query) {
    return _repository.loadOrders(query);
  }
}

class LoadSalesOrderByIdUseCase {
  final SalesRepository _repository;

  const LoadSalesOrderByIdUseCase(this._repository);

  Future<ApiResult<SalesOrder>> call(int id) {
    return _repository.loadOrder(id);
  }
}

class CreateSalesOrderUseCase {
  final SalesRepository _repository;

  const CreateSalesOrderUseCase(this._repository);

  Future<ApiResult<SalesOrder>> call(SalesOrderDraft draft) {
    return _repository.createOrder(draft);
  }
}

class UpdateSalesOrderUseCase {
  final SalesRepository _repository;

  const UpdateSalesOrderUseCase(this._repository);

  Future<ApiResult<SalesOrder>> call(int id, SalesOrderDraft draft) {
    return _repository.updateOrder(id, draft);
  }
}

class DeleteSalesOrderUseCase {
  final SalesRepository _repository;

  const DeleteSalesOrderUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteOrder(id);
  }
}

class LoadSalesOrderDetailsUseCase {
  final SalesRepository _repository;

  const LoadSalesOrderDetailsUseCase(this._repository);

  Future<ApiResult<OrderPage<SalesOrderDetail>>> call({
    required int orderId,
    required int page,
  }) {
    return _repository.loadDetails(orderId: orderId, page: page);
  }
}

class CreateSalesOrderDetailUseCase {
  final SalesRepository _repository;

  const CreateSalesOrderDetailUseCase(this._repository);

  Future<ApiResult<SalesOrderDetail>> call(SalesOrderDetailDraft draft) {
    return _repository.createDetail(draft);
  }
}

class UpdateSalesOrderDetailUseCase {
  final SalesRepository _repository;

  const UpdateSalesOrderDetailUseCase(this._repository);

  Future<ApiResult<SalesOrderDetail>> call(
    int id,
    SalesOrderDetailDraft draft,
  ) {
    return _repository.updateDetail(id, draft);
  }
}

class DeleteSalesOrderDetailUseCase {
  final SalesRepository _repository;

  const DeleteSalesOrderDetailUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteDetail(id);
  }
}

class UpdateSalesOrderStatusUseCase {
  final SalesRepository _repository;

  const UpdateSalesOrderStatusUseCase(this._repository);

  Future<ApiResult<SalesOrder>> call(int id, String status) {
    return _repository.updateStatus(id, status);
  }
}
