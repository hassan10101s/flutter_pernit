import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/inventory_workflow.dart';
import '../../domain/entities/raw_material_entry_lookup.dart';
import '../../domain/usecases/raw_material_workflow_use_cases.dart';
import 'product_inventory_state.dart';

class ProductInventoryCubit extends SafeCubit<ProductInventoryState> {
  static const int maxInventoryPages = 50;
  static const int maxInventoryItems = 5000;

  final LoadProductStockUseCase _loadProductStock;
  final LoadProductStockLookupsUseCase _loadLookups;
  final AddProductStockUseCase _addProductStock;
  final LoadProductStockMovementsUseCase _loadMovements;
  final CreateProductStockMovementUseCase _createMovement;
  final LoadProductionStockReceiveCandidatesUseCase _loadReceiveCandidates;
  final LoadProductionStockReceiveDetailUseCase _loadReceiveDetail;
  final ReceiveProductionFinishedGoodsUseCase _receiveProduction;
  var _loadRequestId = 0;
  var _movementRequestId = 0;
  var _receiveRequestId = 0;

  ProductInventoryCubit(
    this._loadProductStock,
    this._loadLookups,
    this._addProductStock,
    this._loadMovements,
    this._createMovement,
    this._loadReceiveCandidates,
    this._loadReceiveDetail,
    this._receiveProduction,
  ) : super(const ProductInventoryInitial());

  Future<void> load({bool keepCurrentData = true}) async {
    final requestId = ++_loadRequestId;
    safeEmit(
      ProductInventoryLoading(
        productStock: keepCurrentData ? state.productStock : const [],
        selectedStockItem: keepCurrentData ? state.selectedStockItem : null,
        stockMovements: keepCurrentData ? state.stockMovements : const [],
        movementTotalCount: keepCurrentData ? state.movementTotalCount : 0,
        movementPage: keepCurrentData ? state.movementPage : 1,
        movementHasNextPage: keepCurrentData
            ? state.movementHasNextPage
            : false,
        receiveCandidates: keepCurrentData ? state.receiveCandidates : const [],
        receiveTotalCount: keepCurrentData ? state.receiveTotalCount : 0,
        receivePage: keepCurrentData ? state.receivePage : 1,
        receiveHasNextPage: keepCurrentData ? state.receiveHasNextPage : false,
        activeReceiveDetail: keepCurrentData ? state.activeReceiveDetail : null,
        products: keepCurrentData ? state.products : const [],
        warehouses: keepCurrentData ? state.warehouses : const [],
        lastLoadedAt: state.lastLoadedAt,
      ),
    );

    final allStock = await _loadAllStockPages(requestId);
    if (allStock == null) {
      return;
    }
    if (requestId != _loadRequestId) {
      return;
    }

    final wasTruncated = _wasStockTruncated(allStock);

    final productsResult = await _loadLookups.products();
    final warehousesResult = await _loadLookups.warehouses();
    final receiveResult = await _loadReceiveCandidates(page: 1);
    if (requestId != _loadRequestId) {
      return;
    }

    switch ((productsResult, warehousesResult, receiveResult)) {
      case (
        ApiSuccess<List<LookupOption>>(data: final products),
        ApiSuccess<List<LookupOption>>(data: final warehouses),
        ApiSuccess<ProductionStockReceiveCandidatePage>(data: final receive),
      ):
        safeEmit(
          ProductInventoryLoaded(
            productStock: allStock,
            stockTotalCount: allStock.length,
            stockPage: 1,
            stockHasNextPage: false,
            stockWasTruncated: wasTruncated,
            selectedStockItem: state.selectedStockItem,
            stockMovements: state.stockMovements,
            movementTotalCount: state.movementTotalCount,
            movementPage: state.movementPage,
            movementHasNextPage: state.movementHasNextPage,
            receiveCandidates: receive.items,
            receiveTotalCount: receive.totalCount,
            receivePage: receive.page,
            receiveHasNextPage: receive.hasNextPage,
            activeReceiveDetail: state.activeReceiveDetail,
            products: products,
            warehouses: warehouses,
            lastLoadedAt: DateTime.now(),
          ),
        );
      case (ApiFailure<List<LookupOption>>(failure: final failure), _, _):
        _emitError(failure);
      case (_, ApiFailure<List<LookupOption>>(failure: final failure), _):
        _emitError(failure);
      case (
        _,
        _,
        ApiFailure<ProductionStockReceiveCandidatePage>(failure: final failure),
      ):
        _emitError(failure);
    }
  }

  Future<List<ProductStockItem>?> _loadAllStockPages(int requestId) async {
    var allItems = <ProductStockItem>[];
    var page = 1;
    var hasNextPage = true;

    while (hasNextPage && page <= maxInventoryPages) {
      final result = await _loadProductStock(page: page);
      if (requestId != _loadRequestId) {
        return null;
      }
      switch (result) {
        case ApiFailure<ProductStockPage>(failure: final failure):
          _emitError(failure);
          return null;
        case ApiSuccess<ProductStockPage>(data: final stock):
          allItems.addAll(stock.items);
          if (allItems.length >= maxInventoryItems) {
            hasNextPage = false;
          } else {
            hasNextPage = stock.hasNextPage;
          }
          page++;
      }
    }

    _stockPagesLoaded = page - 1;
    allItems.sort((a, b) => b.availableQuantity.compareTo(a.availableQuantity));
    return allItems;
  }

  int _stockPagesLoaded = 0;

  bool _wasStockTruncated(List<ProductStockItem> items) {
    return items.length >= maxInventoryItems ||
        _stockPagesLoaded >= maxInventoryPages;
  }

  Future<bool> addFinishedProductStock(ProductStockDraft draft) async {
    _emitWorking(ProductInventoryAction.addingProductStock);
    final result = await _addProductStock(draft);
    switch (result) {
      case ApiSuccess<ProductStockItem>():
        await load();
        return true;
      case ApiFailure<ProductStockItem>(failure: final failure):
        _emitError(failure);
        return false;
    }
  }

  Future<void> loadMovementsForStock(ProductStockItem item) async {
    final requestId = ++_movementRequestId;
    _emitWorking(
      ProductInventoryAction.loadingMovements,
      selectedStockItem: item,
      activeStockItemId: item.id,
      stockMovements: const [],
      movementTotalCount: 0,
      movementPage: 1,
      movementHasNextPage: false,
    );
    final result = await _loadMovements(inventoryProductId: item.id, page: 1);
    if (requestId != _movementRequestId) {
      return;
    }
    switch (result) {
      case ApiSuccess<ProductStockMovementPage>(data: final page):
        _emitLoaded(
          selectedStockItem: item,
          stockMovements: page.items,
          movementTotalCount: page.totalCount,
          movementPage: page.page,
          movementHasNextPage: page.hasNextPage,
        );
      case ApiFailure<ProductStockMovementPage>(failure: final failure):
        _emitError(failure, activeStockItemId: item.id);
    }
  }

  Future<void> loadMoreMovements() async {
    final item = state.selectedStockItem;
    if (item == null ||
        !state.movementHasNextPage ||
        state is ProductInventoryWorking &&
            state.action == ProductInventoryAction.loadingMovements) {
      return;
    }
    final requestId = ++_movementRequestId;
    _emitWorking(
      ProductInventoryAction.loadingMovements,
      selectedStockItem: item,
      activeStockItemId: item.id,
    );
    final result = await _loadMovements(
      inventoryProductId: item.id,
      page: state.movementPage + 1,
    );
    if (requestId != _movementRequestId) {
      return;
    }
    switch (result) {
      case ApiSuccess<ProductStockMovementPage>(data: final page):
        _emitLoaded(
          selectedStockItem: item,
          stockMovements: _mergeMovements(state.stockMovements, page.items),
          movementTotalCount: page.totalCount,
          movementPage: page.page,
          movementHasNextPage: page.hasNextPage,
        );
      case ApiFailure<ProductStockMovementPage>(failure: final failure):
        _emitError(failure, activeStockItemId: item.id);
    }
  }

  Future<bool> createManualMovement(ProductStockMovementDraft draft) async {
    _emitWorking(
      ProductInventoryAction.creatingMovement,
      activeStockItemId: draft.inventoryProductId,
    );
    final result = await _createMovement(draft);
    switch (result) {
      case ApiSuccess<ProductStockMovement>():
        final selected = state.selectedStockItem;
        await load();
        if (selected != null) {
          ProductStockItem? refreshed;
          for (final item in state.productStock) {
            if (item.id == selected.id) {
              refreshed = item;
              break;
            }
          }
          if (refreshed != null) {
            await loadMovementsForStock(refreshed);
          }
        }
        return true;
      case ApiFailure<ProductStockMovement>(failure: final failure):
        _emitError(failure, activeStockItemId: draft.inventoryProductId);
        return false;
    }
  }

  Future<void> loadMoreReceiveCandidates() async {
    if (!state.receiveHasNextPage ||
        state is ProductInventoryWorking &&
            state.action == ProductInventoryAction.loadingReceiveDetail) {
      return;
    }
    final requestId = ++_receiveRequestId;
    _emitWorking(ProductInventoryAction.loadingReceiveDetail);
    final result = await _loadReceiveCandidates(page: state.receivePage + 1);
    if (requestId != _receiveRequestId) {
      return;
    }
    switch (result) {
      case ApiSuccess<ProductionStockReceiveCandidatePage>(data: final page):
        _emitLoaded(
          receiveCandidates: _mergeReceiveCandidates(
            state.receiveCandidates,
            page.items,
          ),
          receiveTotalCount: page.totalCount,
          receivePage: page.page,
          receiveHasNextPage: page.hasNextPage,
        );
      case ApiFailure<ProductionStockReceiveCandidatePage>(
        failure: final failure,
      ):
        _emitError(failure);
    }
  }

  Future<ProductionStockReceiveDetail?> loadReceiveDetail(
    ProductionStockReceiveCandidate candidate,
  ) async {
    final requestId = ++_receiveRequestId;
    _emitWorking(
      ProductInventoryAction.loadingReceiveDetail,
      activeReceiveCandidateId: candidate.qualityCheckId,
    );
    final result = await _loadReceiveDetail(candidate);
    if (requestId != _receiveRequestId) {
      return null;
    }
    switch (result) {
      case ApiSuccess<ProductionStockReceiveDetail>(data: final detail):
        _emitLoaded(
          activeReceiveDetail: detail,
          activeReceiveCandidateId: candidate.qualityCheckId,
        );
        return detail;
      case ApiFailure<ProductionStockReceiveDetail>(failure: final failure):
        _emitError(failure, activeReceiveCandidateId: candidate.qualityCheckId);
        return null;
    }
  }

  Future<bool> receiveProductionFinishedGoods(
    ProductionFinishedGoodsReceiveDraft draft,
  ) async {
    _emitWorking(
      ProductInventoryAction.receivingProduction,
      activeReceiveCandidateId: state.activeReceiveDetail?.qualityCheckId,
    );
    final result = await _receiveProduction(draft);
    switch (result) {
      case ApiSuccess<bool>():
        await load();
        return true;
      case ApiFailure<bool>(failure: final failure):
        _emitError(
          failure,
          activeReceiveCandidateId: state.activeReceiveDetail?.qualityCheckId,
        );
        return false;
    }
  }

  void _emitLoaded({
    ProductStockItem? selectedStockItem,
    List<ProductStockMovement>? stockMovements,
    int? movementTotalCount,
    int? movementPage,
    bool? movementHasNextPage,
    List<ProductionStockReceiveCandidate>? receiveCandidates,
    int? receiveTotalCount,
    int? receivePage,
    bool? receiveHasNextPage,
    ProductionStockReceiveDetail? activeReceiveDetail,
    int? activeReceiveCandidateId,
  }) {
    safeEmit(
      ProductInventoryLoaded(
        productStock: state.productStock,
        stockTotalCount: state.stockTotalCount,
        stockPage: state.stockPage,
        stockHasNextPage: state.stockHasNextPage,
        stockWasTruncated: state.stockWasTruncated,
        selectedStockItem: selectedStockItem ?? state.selectedStockItem,
        stockMovements: stockMovements ?? state.stockMovements,
        movementTotalCount: movementTotalCount ?? state.movementTotalCount,
        movementPage: movementPage ?? state.movementPage,
        movementHasNextPage: movementHasNextPage ?? state.movementHasNextPage,
        receiveCandidates: receiveCandidates ?? state.receiveCandidates,
        receiveTotalCount: receiveTotalCount ?? state.receiveTotalCount,
        receivePage: receivePage ?? state.receivePage,
        receiveHasNextPage: receiveHasNextPage ?? state.receiveHasNextPage,
        activeReceiveDetail: activeReceiveDetail ?? state.activeReceiveDetail,
        activeReceiveCandidateId:
            activeReceiveCandidateId ?? state.activeReceiveCandidateId,
        products: state.products,
        warehouses: state.warehouses,
        lastLoadedAt: state.lastLoadedAt ?? DateTime.now(),
      ),
    );
  }

  void _emitWorking(
    ProductInventoryAction action, {
    ProductStockItem? selectedStockItem,
    List<ProductStockMovement>? stockMovements,
    int? movementTotalCount,
    int? movementPage,
    bool? movementHasNextPage,
    int? activeStockItemId,
    int? activeReceiveCandidateId,
  }) {
    safeEmit(
      ProductInventoryWorking(
        action: action,
        productStock: state.productStock,
        stockTotalCount: state.stockTotalCount,
        stockPage: state.stockPage,
        stockHasNextPage: state.stockHasNextPage,
        stockWasTruncated: state.stockWasTruncated,
        selectedStockItem: selectedStockItem ?? state.selectedStockItem,
        stockMovements: stockMovements ?? state.stockMovements,
        movementTotalCount: movementTotalCount ?? state.movementTotalCount,
        movementPage: movementPage ?? state.movementPage,
        movementHasNextPage: movementHasNextPage ?? state.movementHasNextPage,
        activeStockItemId: activeStockItemId,
        receiveCandidates: state.receiveCandidates,
        receiveTotalCount: state.receiveTotalCount,
        receivePage: state.receivePage,
        receiveHasNextPage: state.receiveHasNextPage,
        activeReceiveDetail: state.activeReceiveDetail,
        activeReceiveCandidateId: activeReceiveCandidateId,
        products: state.products,
        warehouses: state.warehouses,
        lastLoadedAt: state.lastLoadedAt,
      ),
    );
  }

  void _emitError(
    Failure failure, {
    int? activeStockItemId,
    int? activeReceiveCandidateId,
  }) {
    safeEmit(
      ProductInventoryError(
        failure: failure,
        productStock: state.productStock,
        stockTotalCount: state.stockTotalCount,
        stockPage: state.stockPage,
        stockHasNextPage: state.stockHasNextPage,
        stockWasTruncated: state.stockWasTruncated,
        selectedStockItem: state.selectedStockItem,
        stockMovements: state.stockMovements,
        movementTotalCount: state.movementTotalCount,
        movementPage: state.movementPage,
        movementHasNextPage: state.movementHasNextPage,
        activeStockItemId: activeStockItemId,
        receiveCandidates: state.receiveCandidates,
        receiveTotalCount: state.receiveTotalCount,
        receivePage: state.receivePage,
        receiveHasNextPage: state.receiveHasNextPage,
        activeReceiveDetail: state.activeReceiveDetail,
        activeReceiveCandidateId: activeReceiveCandidateId,
        products: state.products,
        warehouses: state.warehouses,
        lastLoadedAt: state.lastLoadedAt,
      ),
    );
  }

  List<ProductStockMovement> _mergeMovements(
    List<ProductStockMovement> current,
    List<ProductStockMovement> incoming,
  ) {
    final byId = {for (final movement in current) movement.id: movement};
    for (final movement in incoming) {
      byId[movement.id] = movement;
    }
    final values = byId.values.toList(growable: false);
    values.sort((a, b) {
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return values;
  }

  List<ProductionStockReceiveCandidate> _mergeReceiveCandidates(
    List<ProductionStockReceiveCandidate> current,
    List<ProductionStockReceiveCandidate> incoming,
  ) {
    final byId = {
      for (final candidate in current) candidate.qualityCheckId: candidate,
    };
    for (final candidate in incoming) {
      byId[candidate.qualityCheckId] = candidate;
    }
    return byId.values.toList(growable: false);
  }
}
