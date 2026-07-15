import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/inventory_workflow.dart';
import '../../domain/entities/raw_material_entry.dart';

enum RawMaterialInventoryAction {
  loadingStorageLookups,
  recordingStorage,
  recordingWeight,
  releasingVehicle,
  loadingMovements,
  creatingMovement,
}

sealed class RawMaterialInventoryState extends Equatable {
  final List<RawMaterialEntry> entries;
  final int totalCount;
  final int page;
  final bool hasNextPage;
  final List<RawMaterialStockItem> stockItems;
  final int stockTotalCount;
  final int stockPage;
  final bool stockHasNextPage;
  final bool stockWasTruncated;
  final RawMaterialStockItem? selectedStockItem;
  final List<RawMaterialStockMovement> stockMovements;
  final int movementTotalCount;
  final int movementPage;
  final bool movementHasNextPage;
  final int? activeBatchId;
  final int? activeStockItemId;
  final DateTime? lastLoadedAt;

  const RawMaterialInventoryState({
    this.entries = const [],
    this.totalCount = 0,
    this.page = 1,
    this.hasNextPage = false,
    this.stockItems = const [],
    this.stockTotalCount = 0,
    this.stockPage = 1,
    this.stockHasNextPage = false,
    this.stockWasTruncated = false,
    this.selectedStockItem,
    this.stockMovements = const [],
    this.movementTotalCount = 0,
    this.movementPage = 1,
    this.movementHasNextPage = false,
    this.activeBatchId,
    this.activeStockItemId,
    this.lastLoadedAt,
  });

  RawMaterialInventoryAction? get action => null;

  bool get loadingStock => false;

  @override
  List<Object?> get props => [
    entries,
    totalCount,
    page,
    hasNextPage,
    stockItems,
    stockTotalCount,
    stockPage,
    stockHasNextPage,
    stockWasTruncated,
    selectedStockItem,
    stockMovements,
    movementTotalCount,
    movementPage,
    movementHasNextPage,
    activeBatchId,
    activeStockItemId,
    lastLoadedAt,
  ];
}

final class RawMaterialInventoryInitial extends RawMaterialInventoryState {
  const RawMaterialInventoryInitial();
}

final class RawMaterialInventoryLoading extends RawMaterialInventoryState {
  const RawMaterialInventoryLoading({
    super.entries,
    super.stockItems,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    super.lastLoadedAt,
  });
}

final class RawMaterialInventoryLoaded extends RawMaterialInventoryState {
  const RawMaterialInventoryLoaded({
    required super.entries,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
    required super.stockItems,
    required super.stockTotalCount,
    required super.stockPage,
    required super.stockHasNextPage,
    required super.stockWasTruncated,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    required super.lastLoadedAt,
  });
}

final class RawMaterialInventoryLoadingMore extends RawMaterialInventoryState {
  const RawMaterialInventoryLoadingMore({
    required super.entries,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
    required super.stockItems,
    required super.stockTotalCount,
    required super.stockPage,
    required super.stockHasNextPage,
    required super.stockWasTruncated,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    super.lastLoadedAt,
  });
}

final class RawMaterialInventoryWorking extends RawMaterialInventoryState {
  @override
  final RawMaterialInventoryAction action;

  const RawMaterialInventoryWorking({
    required this.action,
    required super.entries,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
    required super.stockItems,
    required super.stockTotalCount,
    required super.stockPage,
    required super.stockHasNextPage,
    required super.stockWasTruncated,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    super.activeBatchId,
    super.activeStockItemId,
    super.lastLoadedAt,
  });

  @override
  List<Object?> get props => [...super.props, action];
}

final class RawMaterialInventoryError extends RawMaterialInventoryState {
  final Failure failure;

  const RawMaterialInventoryError({
    required this.failure,
    required super.entries,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
    required super.stockItems,
    required super.stockTotalCount,
    required super.stockPage,
    required super.stockHasNextPage,
    required super.stockWasTruncated,
    super.selectedStockItem,
    super.stockMovements,
    super.movementTotalCount,
    super.movementPage,
    super.movementHasNextPage,
    super.activeBatchId,
    super.activeStockItemId,
    super.lastLoadedAt,
  });

  @override
  List<Object?> get props => [...super.props, failure];
}
