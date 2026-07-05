import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/inventory_workflow.dart';
import '../../domain/entities/raw_material_entry_lookup.dart';

enum ProductInventoryAction {
  addingProductStock,
  loadingMovements,
  creatingMovement,
  loadingReceiveDetail,
  receivingProduction,
}

sealed class ProductInventoryState extends Equatable {
  final List<ProductStockItem> productStock;
  final int stockTotalCount;
  final int stockPage;
  final bool stockHasNextPage;
  final bool stockWasTruncated;
  final ProductStockItem? selectedStockItem;
  final List<ProductStockMovement> stockMovements;
  final int movementTotalCount;
  final int movementPage;
  final bool movementHasNextPage;
  final int? activeStockItemId;
  final List<ProductionStockReceiveCandidate> receiveCandidates;
  final int receiveTotalCount;
  final int receivePage;
  final bool receiveHasNextPage;
  final ProductionStockReceiveDetail? activeReceiveDetail;
  final int? activeReceiveCandidateId;
  final List<LookupOption> products;
  final List<LookupOption> warehouses;
  final DateTime? lastLoadedAt;

  const ProductInventoryState({
    this.productStock = const [],
    this.stockTotalCount = 0,
    this.stockPage = 1,
    this.stockHasNextPage = false,
    this.stockWasTruncated = false,
    this.selectedStockItem,
    this.stockMovements = const [],
    this.movementTotalCount = 0,
    this.movementPage = 1,
    this.movementHasNextPage = false,
    this.activeStockItemId,
    this.receiveCandidates = const [],
    this.receiveTotalCount = 0,
    this.receivePage = 1,
    this.receiveHasNextPage = false,
    this.activeReceiveDetail,
    this.activeReceiveCandidateId,
    this.products = const [],
    this.warehouses = const [],
    this.lastLoadedAt,
  });

  ProductInventoryAction? get action => null;

  @override
  List<Object?> get props => [
    productStock,
    stockTotalCount,
    stockPage,
    stockHasNextPage,
    stockWasTruncated,
    selectedStockItem,
    stockMovements,
    movementTotalCount,
    movementPage,
    movementHasNextPage,
    activeStockItemId,
    receiveCandidates,
    receiveTotalCount,
    receivePage,
    receiveHasNextPage,
    activeReceiveDetail,
    activeReceiveCandidateId,
    products,
    warehouses,
    lastLoadedAt,
  ];
}

final class ProductInventoryInitial extends ProductInventoryState {
  const ProductInventoryInitial();
}

final class ProductInventoryLoading extends ProductInventoryState {
  const ProductInventoryLoading({
    super.productStock,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    super.receiveCandidates,
    super.receiveTotalCount,
    super.receivePage,
    super.receiveHasNextPage,
    super.activeReceiveDetail,
    super.products,
    super.warehouses,
    super.lastLoadedAt,
  });
}

final class ProductInventoryLoaded extends ProductInventoryState {
  const ProductInventoryLoaded({
    required super.productStock,
    required super.stockTotalCount,
    required super.stockPage,
    required super.stockHasNextPage,
    required super.stockWasTruncated,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    super.receiveCandidates,
    super.receiveTotalCount,
    super.receivePage,
    super.receiveHasNextPage,
    super.activeReceiveDetail,
    super.activeReceiveCandidateId,
    required super.products,
    required super.warehouses,
    required super.lastLoadedAt,
  });
}

final class ProductInventoryLoadingMore extends ProductInventoryState {
  const ProductInventoryLoadingMore({
    required super.productStock,
    required super.stockTotalCount,
    required super.stockPage,
    required super.stockHasNextPage,
    required super.stockWasTruncated,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    super.receiveCandidates,
    super.receiveTotalCount,
    super.receivePage,
    super.receiveHasNextPage,
    super.activeReceiveDetail,
    super.activeReceiveCandidateId,
    required super.products,
    required super.warehouses,
    super.lastLoadedAt,
  });

  @override
  List<Object?> get props => [...super.props];
}

final class ProductInventoryWorking extends ProductInventoryState {
  @override
  final ProductInventoryAction action;

  const ProductInventoryWorking({
    required this.action,
    required super.productStock,
    required super.stockTotalCount,
    required super.stockPage,
    required super.stockHasNextPage,
    required super.stockWasTruncated,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    super.activeStockItemId,
    super.receiveCandidates,
    super.receiveTotalCount,
    super.receivePage,
    super.receiveHasNextPage,
    super.activeReceiveDetail,
    super.activeReceiveCandidateId,
    required super.products,
    required super.warehouses,
    super.lastLoadedAt,
  });

  @override
  List<Object?> get props => [...super.props, action];
}

final class ProductInventoryError extends ProductInventoryState {
  final Failure failure;

  const ProductInventoryError({
    required this.failure,
    required super.productStock,
    required super.stockTotalCount,
    required super.stockPage,
    required super.stockHasNextPage,
    required super.stockWasTruncated,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    super.activeStockItemId,
    super.receiveCandidates,
    super.receiveTotalCount,
    super.receivePage,
    super.receiveHasNextPage,
    super.activeReceiveDetail,
    super.activeReceiveCandidateId,
    required super.products,
    required super.warehouses,
    super.lastLoadedAt,
  });

  @override
  List<Object?> get props => [...super.props, failure];
}
