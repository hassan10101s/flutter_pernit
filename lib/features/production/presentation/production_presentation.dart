import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';

import '../../../core/bloc/safe_cubit.dart';
import '../../../core/di/dependency_injection.dart';
import '../../auth/presentation/bloc/auth_session_cubit.dart';
import '../../auth/presentation/bloc/auth_session_state.dart';
import '../../../core/constants/permissions.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/localization/failure_message_localizer.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/routing/routes.dart';
import '../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../design_system/feedback/pernit_feedback.dart';
import '../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../design_system/tokens/pernit_colors.dart';
import '../../../design_system/widgets/pernit_action_icon_button.dart';
import '../../../design_system/widgets/pernit_button.dart';
import '../../../design_system/widgets/pernit_floating_action_button.dart';
import '../../../design_system/widgets/pernit_sheet_header.dart';
import '../domain/production_domain.dart';
import 'production_workflow_presentation.dart';

sealed class ProductionListState extends Equatable {
  final List<ProductionOrder> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const ProductionListState({
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class ProductionListInitial extends ProductionListState {
  const ProductionListInitial();
}

final class ProductionListLoading extends ProductionListState {
  const ProductionListLoading({super.items, super.page, super.hasMore});
}

final class ProductionListLoaded extends ProductionListState {
  const ProductionListLoaded({
    required super.items,
    required super.page,
    required super.hasMore,
  });
}

final class ProductionListFailure extends ProductionListState {
  const ProductionListFailure(
    Failure failure, {
    super.items,
    super.page,
    super.hasMore,
  }) : super(failure: failure);
}

final class ProductionListDeleting extends ProductionListState {
  final int deletingId;

  const ProductionListDeleting({
    required this.deletingId,
    required super.items,
    required super.page,
    required super.hasMore,
  });

  @override
  List<Object?> get props => [...super.props, deletingId];
}

sealed class ProductionFormState extends Equatable {
  final ProductionOrder? order;
  final Failure? failure;

  const ProductionFormState({this.order, this.failure});

  @override
  List<Object?> get props => [order, failure];
}

final class ProductionFormInitial extends ProductionFormState {
  const ProductionFormInitial();
}

final class ProductionFormLoading extends ProductionFormState {
  const ProductionFormLoading();
}

final class ProductionFormReady extends ProductionFormState {
  const ProductionFormReady({super.order});
}

final class ProductionFormSubmitting extends ProductionFormState {
  const ProductionFormSubmitting({super.order});
}

final class ProductionFormSuccess extends ProductionFormState {
  const ProductionFormSuccess(ProductionOrder order) : super(order: order);
}

final class ProductionFormFailure extends ProductionFormState {
  const ProductionFormFailure(Failure failure, {super.order})
    : super(failure: failure);
}

sealed class ProductionMaterialsState extends Equatable {
  final List<ProductionMaterial> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const ProductionMaterialsState({
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class ProductionMaterialsInitial extends ProductionMaterialsState {
  const ProductionMaterialsInitial();
}

final class ProductionMaterialsLoading extends ProductionMaterialsState {
  const ProductionMaterialsLoading({super.items, super.page, super.hasMore});
}

final class ProductionMaterialsLoaded extends ProductionMaterialsState {
  const ProductionMaterialsLoaded({
    required super.items,
    required super.page,
    required super.hasMore,
  });
}

final class ProductionMaterialsWorking extends ProductionMaterialsState {
  final int? activeId;

  const ProductionMaterialsWorking({
    this.activeId,
    required super.items,
    required super.page,
    required super.hasMore,
  });

  @override
  List<Object?> get props => [...super.props, activeId];
}

final class ProductionMaterialsFailure extends ProductionMaterialsState {
  const ProductionMaterialsFailure(
    Failure failure, {
    super.items,
    super.page,
    super.hasMore,
  }) : super(failure: failure);
}

sealed class ProductionActionState extends Equatable {
  final ProductionOrder? order;
  final Failure? failure;

  const ProductionActionState({this.order, this.failure});

  @override
  List<Object?> get props => [order, failure];
}

final class ProductionActionInitial extends ProductionActionState {
  const ProductionActionInitial();
}

final class ProductionActionLoading extends ProductionActionState {
  const ProductionActionLoading();
}

final class ProductionActionReady extends ProductionActionState {
  const ProductionActionReady(ProductionOrder order) : super(order: order);
}

final class ProductionActionSubmitting extends ProductionActionState {
  final String action;

  const ProductionActionSubmitting(ProductionOrder order, this.action)
    : super(order: order);

  @override
  List<Object?> get props => [...super.props, action];
}

final class ProductionActionSuccess extends ProductionActionState {
  final String action;

  const ProductionActionSuccess(ProductionOrder order, this.action)
    : super(order: order);

  @override
  List<Object?> get props => [...super.props, action];
}

final class ProductionActionFailure extends ProductionActionState {
  const ProductionActionFailure(Failure failure, {super.order})
    : super(failure: failure);
}

class ProductionListCubit extends SafeCubit<ProductionListState> {
  final LoadProductionOrdersUseCase _loadOrders;
  final DeleteProductionOrderUseCase _deleteOrder;
  int _requestId = 0;
  String? _status;
  int? _productionLine;

  ProductionListCubit(this._loadOrders, this._deleteOrder)
    : super(const ProductionListInitial());

  Future<void> load({String? status, int page = 1, int? productionLine}) async {
    _productionLine = productionLine ?? _productionLine;
    _status = status;
    final requestId = ++_requestId;
    safeEmit(
      ProductionListLoading(
        items: page == 1 ? state.items : state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _loadOrders(
      ProductionOrderQuery(page: page, status: _status, productionLine: _productionLine),
    );
    if (requestId != _requestId || isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(
          ProductionListLoaded(
            items: page == 1 ? data.items : [...state.items, ...data.items],
            page: data.page,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          ProductionListFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<void> loadCurrent() async {
    final requestId = ++_requestId;
    safeEmit(ProductionListLoading(items: state.items));
    final reserved = await _loadOrders(
      const ProductionOrderQuery(status: 'reserved'),
    );
    final inProgress = await _loadOrders(
      const ProductionOrderQuery(status: 'in_progress'),
    );
    if (requestId != _requestId || isClosed) {
      return;
    }

    final failures = [
      if (reserved case ApiFailure(:final failure)) failure,
      if (inProgress case ApiFailure(:final failure)) failure,
    ];
    if (failures.length == 2) {
      safeEmit(ProductionListFailure(failures.first, items: state.items));
      return;
    }

    final items = [
      if (reserved case ApiSuccess(:final data)) ...data.items,
      if (inProgress case ApiSuccess(:final data)) ...data.items,
    ];
    safeEmit(ProductionListLoaded(items: items, page: 1, hasMore: false));
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state is ProductionListLoading ||
        state is ProductionListDeleting) {
      return;
    }
    await load(status: _status, page: state.page + 1);
  }

  Future<bool> delete(int id) async {
    safeEmit(
      ProductionListDeleting(
        deletingId: id,
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _deleteOrder(id);
    if (isClosed) {
      return false;
    }
    switch (result) {
      case ApiSuccess():
        safeEmit(
          ProductionListLoaded(
            items: state.items.where((item) => item.id != id).toList(),
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          ProductionListFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return false;
    }
  }
}

class ProductionFormCubit extends SafeCubit<ProductionFormState> {
  final LoadProductionOrderByIdUseCase _loadOrder;
  final CreateProductionOrderUseCase _createOrder;
  final UpdateProductionOrderUseCase _updateOrder;
  final ProductionSearchProductsUseCase _searchProducts;
  final ProductionSearchFormulasUseCase _searchFormulas;
  final ProductionSearchWarehousesUseCase _searchWarehouses;

  ProductionFormCubit(
    this._loadOrder,
    this._createOrder,
    this._updateOrder,
    this._searchProducts,
    this._searchFormulas,
    this._searchWarehouses,
  ) : super(const ProductionFormInitial());

  Future<void> load(int id) async {
    safeEmit(const ProductionFormLoading());
    final result = await _loadOrder(id);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(ProductionFormReady(order: data));
      case ApiFailure(:final failure):
        safeEmit(ProductionFormFailure(failure));
    }
  }

  Future<void> submit({
    required int? id,
    required ProductionOrderDraft draft,
  }) async {
    safeEmit(ProductionFormSubmitting(order: state.order));
    final result = id == null
        ? await _createOrder(draft)
        : await _updateOrder(id, draft);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(ProductionFormSuccess(data));
      case ApiFailure(:final failure):
        safeEmit(ProductionFormFailure(failure, order: state.order));
    }
  }

  Future<List<ProductionLookup>> searchProducts(String query) async {
    final result = await _searchProducts(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  Future<List<ProductionLookup>> searchFormulas(String query) async {
    final result = await _searchFormulas(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  Future<List<ProductionLookup>> searchWarehouses(String query) async {
    final result = await _searchWarehouses(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }
}

class ProductionMaterialsCubit extends SafeCubit<ProductionMaterialsState> {
  final LoadProductionMaterialsUseCase _loadMaterials;
  final CreateProductionMaterialUseCase _createMaterial;
  final UpdateProductionMaterialUseCase _updateMaterial;
  final DeleteProductionMaterialUseCase _deleteMaterial;
  final ProductionSearchReceivedRawMaterialsUseCase _searchReceivedRawMaterials;
  int? _orderId;

  ProductionMaterialsCubit(
    this._loadMaterials,
    this._createMaterial,
    this._updateMaterial,
    this._deleteMaterial,
    this._searchReceivedRawMaterials,
  ) : super(const ProductionMaterialsInitial());

  Future<void> load(int orderId, {int page = 1}) async {
    _orderId = orderId;
    safeEmit(
      ProductionMaterialsLoading(
        items: page == 1 ? const [] : state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _loadMaterials(orderId: orderId, page: page);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(
          ProductionMaterialsLoaded(
            items: page == 1 ? data.items : [...state.items, ...data.items],
            page: data.page,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          ProductionMaterialsFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<void> loadMore() async {
    final orderId = _orderId;
    if (orderId == null ||
        !state.hasMore ||
        state is ProductionMaterialsLoading ||
        state is ProductionMaterialsWorking) {
      return;
    }
    await load(orderId, page: state.page + 1);
  }

  Future<bool> save({
    int? materialId,
    required ProductionMaterialDraft draft,
  }) async {
    safeEmit(
      ProductionMaterialsWorking(
        activeId: materialId,
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = materialId == null
        ? await _createMaterial(draft)
        : await _updateMaterial(materialId, draft);
    if (isClosed) {
      return false;
    }
    switch (result) {
      case ApiSuccess(:final data):
        final items = materialId == null
            ? [data, ...state.items]
            : state.items
                  .map((item) => item.id == data.id ? data : item)
                  .toList();
        safeEmit(
          ProductionMaterialsLoaded(
            items: items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          ProductionMaterialsFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return false;
    }
  }

  Future<bool> delete(int id) async {
    safeEmit(
      ProductionMaterialsWorking(
        activeId: id,
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _deleteMaterial(id);
    if (isClosed) {
      return false;
    }
    switch (result) {
      case ApiSuccess():
        safeEmit(
          ProductionMaterialsLoaded(
            items: state.items.where((item) => item.id != id).toList(),
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          ProductionMaterialsFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return false;
    }
  }

  Future<List<ProductionLookup>> searchReceivedRawMaterials(
    String query,
  ) async {
    final result = await _searchReceivedRawMaterials(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }
}

class ProductionActionsCubit extends SafeCubit<ProductionActionState> {
  final LoadProductionOrderByIdUseCase _loadOrder;
  final ReserveMaterialsUseCase _reserveMaterials;
  final UpdateProductionStatusUseCase _updateStatus;

  ProductionActionsCubit(
    this._loadOrder,
    this._reserveMaterials,
    this._updateStatus,
  ) : super(const ProductionActionInitial());

  Future<void> load(int id) async {
    safeEmit(const ProductionActionLoading());
    final result = await _loadOrder(id);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(ProductionActionReady(data));
      case ApiFailure(:final failure):
        safeEmit(ProductionActionFailure(failure));
    }
  }

  Future<void> reserveMaterials() async {
    final order = state.order;
    if (order == null) {
      return;
    }
    safeEmit(ProductionActionSubmitting(order, 'reserve'));
    final result = await _reserveMaterials(order);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(ProductionActionSuccess(data, 'reserve'));
      case ApiFailure(:final failure):
        safeEmit(ProductionActionFailure(failure, order: order));
    }
  }

  Future<void> updateStatus(String status) async {
    final order = state.order;
    if (order == null) {
      return;
    }
    safeEmit(ProductionActionSubmitting(order, 'status'));
    final result = await _updateStatus(order.id, status);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(ProductionActionSuccess(data, 'status'));
      case ApiFailure(:final failure):
        safeEmit(ProductionActionFailure(failure, order: order));
    }
  }
}

class ProductionListScreen extends StatelessWidget {
  final SiloOrderTarget? siloTarget;
  const ProductionListScreen({super.key, this.siloTarget});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductionListCubit>()..load(productionLine: siloTarget?.productionLine),
      child: _ProductionListView(siloTarget: siloTarget),
    );
  }
}

class _ProductionListView extends StatelessWidget {
  final SiloOrderTarget? siloTarget;
  const _ProductionListView({this.siloTarget});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(siloTarget == null ? l10n.productionOrdersTitle : l10n.siloSelectOrder)),
      floatingActionButton: siloTarget == null && _hasPermission(Permissions.addProductionOrder)
          ? PernitFloatingActionButton(
              heroTag: 'production-list-create',
              tooltip: l10n.productionCreateOrder,
              onPressed: () async {
                final changed = await Navigator.pushNamed(
                  context,
                  Routes.productionOrderDetail,
                );
                if (changed != null && context.mounted) {
                  context.read<ProductionListCubit>().load();
                }
              },
              icon: Icons.add_rounded,
            )
          : null,
      body: _ProductionListBody(
        emptyText: l10n.productionNoOrders,
        siloTarget: siloTarget,
        onRefresh: () => context.read<ProductionListCubit>().load(),
        onLoadMore: () => context.read<ProductionListCubit>().loadMore(),
      ),
    );
  }
}

class ProductionCurrentScreen extends StatelessWidget {
  const ProductionCurrentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductionListCubit>()..loadCurrent(),
      child: const _ProductionCurrentView(),
    );
  }
}

class _ProductionCurrentView extends StatelessWidget {
  const _ProductionCurrentView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.productionCurrentTitle)),
      body: _ProductionListBody(
        emptyText: l10n.productionCurrentEmpty,
        onRefresh: () => context.read<ProductionListCubit>().loadCurrent(),
        onLoadMore: () => context.read<ProductionListCubit>().loadMore(),
        currentMode: true,
      ),
    );
  }
}

class _ProductionListBody extends StatelessWidget {
  final String emptyText;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLoadMore;
  final bool currentMode;
  final String? targetRoute;

  final SiloOrderTarget? siloTarget;

  const _ProductionListBody({
    required this.emptyText,
    required this.onRefresh,
    required this.onLoadMore,
    this.siloTarget,
    this.currentMode = false,
    this.targetRoute,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductionListCubit, ProductionListState>(
      listener: (context, state) {
        if (state.failure != null) {
          _showFailure(context, state.failure!);
        }
      },
      builder: (context, state) {
        if (state is ProductionListLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(12.r),
              children: [_EmptyState(message: emptyText)],
            ),
          );
        }
        final isLoadingMore = state is ProductionListLoading;
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            padding: EdgeInsets.all(12.r),
            itemCount: state.items.length + (state.hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index < state.items.length) {
                return _ProductionOrderTile(
                  order: state.items[index],
                  targetRoute: targetRoute,
                  siloTarget: siloTarget,
                  currentMode: currentMode,
                );
              }
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Center(
                  child: PernitButton(
                    label: AppLocalizations.of(context)!.rawWorkflowLoadMore,
                    icon: Icons.expand_more_rounded,
                    fullWidth: false,
                    isLoading: isLoadingMore,
                    onPressed: isLoadingMore ? null : onLoadMore,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ProductionOrderTile extends StatelessWidget {
  final ProductionOrder order;
  final String? targetRoute;
  final bool currentMode;
  final bool showRouteActions;

  final SiloOrderTarget? siloTarget;

  const _ProductionOrderTile({
    required this.order,
    this.siloTarget,
    this.targetRoute,
    this.currentMode = false,
    this.showRouteActions = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = order.displayOrderNo ??
        (order.orderNo.isEmpty ? l10n.entryIdPrefix(order.id.toString()) : order.orderNo);
    final subtitle = [
      if (order.formulaName != null) order.formulaName!,
      '${l10n.productionTotalTons}: ${order.totalTons}',
    ].join(' | ');

    return _EntityCard(
      title: title,
      subtitle: subtitle,
      leading: Icons.factory_outlined,
      badge: _StatusBadge(status: order.status),
      footer: [
        if (order.scheduledStart != null)
          _SmallInfo(_dateText(order.scheduledStart)!),
      ],
      trailing: siloTarget != null || targetRoute != null || !showRouteActions
          ? const []
          : [
              PernitActionIconButton(
                tooltip: l10n.productionWorkflowTitle,
                onPressed: () => Navigator.pushNamed(
                  context,
                  Routes.productionOrderDetail,
                  arguments: order.id,
                ),
                icon: Icons.dashboard_customize_outlined,
              ),
            ],
      onTap: targetRoute == null
          ? () => Navigator.pushNamed(
              context,
              Routes.productionOrderDetail,
              arguments: siloTarget == null ? order.id : (order.id, siloTarget!),
            )
          : () => Navigator.pushReplacementNamed(
              context,
              targetRoute!,
              arguments: order.id,
            ),
    );
  }
}

class ProductionFormScreen extends StatelessWidget {
  final int? editId;

  const ProductionFormScreen({super.key, this.editId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<ProductionFormCubit>();
        final id = editId;
        if (id != null) {
          cubit.load(id);
        }
        return cubit;
      },
      child: _ProductionFormView(editId: editId),
    );
  }
}

class _ProductionFormView extends StatefulWidget {
  final int? editId;

  const _ProductionFormView({this.editId});

  @override
  State<_ProductionFormView> createState() => _ProductionFormViewState();
}

class _ProductionFormViewState extends State<_ProductionFormView> {
  static const _statuses = [
    'planned',
    'reserved',
    'in_progress',
    'completed',
    'cancelled',
  ];

  final _tonsController = TextEditingController();
  final _scheduledController = TextEditingController();
  ProductionLookup? _product;
  ProductionLookup? _formula;
  ProductionLookup? _warehouse;
  String _status = 'planned';
  bool _initialized = false;

  @override
  void dispose() {
    _tonsController.dispose();
    _scheduledController.dispose();
    super.dispose();
  }

  void _initialize(ProductionOrder? order) {
    if (_initialized || order == null) {
      return;
    }
    _initialized = true;
    _product = ProductionLookup(
      id: order.productId,
      label: order.productName ?? order.productId.toString(),
    );
    _formula = ProductionLookup(
      id: order.formulaId,
      label: order.formulaName ?? order.formulaId.toString(),
    );
    if (order.warehouseFinishedGoodsId != null) {
      _warehouse = ProductionLookup(
        id: order.warehouseFinishedGoodsId!,
        label:
            order.warehouseFinishedGoodsName ??
            order.warehouseFinishedGoodsId.toString(),
      );
    }
    _tonsController.text = order.totalTons;
    _scheduledController.text = _dateText(order.scheduledStart) ?? '';
    _status = order.status;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ProductionFormCubit, ProductionFormState>(
      listener: (context, state) {
        if (state is ProductionFormSuccess) {
          Navigator.of(context).pop(true);
        } else if (state.failure != null) {
          _showFailure(context, state.failure!);
        }
      },
      builder: (context, state) {
        _initialize(state.order);
        final isSubmitting = state is ProductionFormSubmitting;
        if (state is ProductionFormLoading && state.order == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.editId == null
                  ? l10n.productionCreateOrder
                  : l10n.productionEditOrder,
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PernitLookupAutocompleteField<int>(
                  key: ValueKey(_product?.id),
                  fetchItems: (query) async {
                    final items = await context
                        .read<ProductionFormCubit>()
                        .searchProducts(query);
                    return items.map(_lookupItem).toList(growable: false);
                  },
                  selectedItem: _product == null
                      ? null
                      : _lookupItem(_product!),
                  onSelected: (item) => setState(
                    () => _product = ProductionLookup(
                      id: item.value,
                      label: item.label,
                    ),
                  ),
                  onCleared: () => setState(() => _product = null),
                  labelText: l10n.productionProductName,
                  hintText: l10n.productionProductNameHint,
                  emptyText: l10n.commonNoResults,
                  errorText: l10n.failureUnknown,
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
                SizedBox(height: 12.h),
                PernitLookupAutocompleteField<int>(
                  key: ValueKey(_formula?.id),
                  fetchItems: (query) async {
                    final items = await context
                        .read<ProductionFormCubit>()
                        .searchFormulas(query);
                    return items.map(_lookupItem).toList(growable: false);
                  },
                  selectedItem: _formula == null
                      ? null
                      : _lookupItem(_formula!),
                  onSelected: (item) => setState(
                    () => _formula = ProductionLookup(
                      id: item.value,
                      label: item.label,
                    ),
                  ),
                  onCleared: () => setState(() => _formula = null),
                  labelText: l10n.productionFormula,
                  hintText: l10n.productionFormulaHint,
                  emptyText: l10n.commonNoResults,
                  errorText: l10n.failureUnknown,
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _tonsController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,6}'),
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.productionTotalTons,
                    hintText: l10n.productionTotalTonsHint,
                  ),
                ),
                SizedBox(height: 12.h),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _statuses.contains(_status)
                      ? _status
                      : 'planned',
                  decoration: InputDecoration(
                    labelText: l10n.productionStatusTitle,
                  ),
                  items: [
                    for (final status in _statuses)
                      DropdownMenuItem(value: status, child: Text(status)),
                  ],
                  onChanged: (value) =>
                      setState(() => _status = value ?? 'planned'),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _scheduledController,
                  keyboardType: TextInputType.datetime,
                  decoration: InputDecoration(
                    labelText: l10n.productionScheduledStart,
                    hintText: l10n.productionScheduledStartHint,
                  ),
                ),
                SizedBox(height: 12.h),
                PernitLookupAutocompleteField<int>(
                  key: ValueKey(_warehouse?.id),
                  fetchItems: (query) async {
                    final items = await context
                        .read<ProductionFormCubit>()
                        .searchWarehouses(query);
                    return items.map(_lookupItem).toList(growable: false);
                  },
                  selectedItem: _warehouse == null
                      ? null
                      : _lookupItem(_warehouse!),
                  onSelected: (item) => setState(
                    () => _warehouse = ProductionLookup(
                      id: item.value,
                      label: item.label,
                    ),
                  ),
                  onCleared: () => setState(() => _warehouse = null),
                  labelText: l10n.productionWarehouse,
                  hintText: l10n.productionWarehouseHint,
                  emptyText: l10n.commonNoResults,
                  errorText: l10n.failureUnknown,
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
                SizedBox(height: 20.h),
                PernitButton(
                  label: l10n.commonSave,
                  icon: Icons.save_outlined,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit() {
    final product = _product;
    final formula = _formula;
    if (product == null ||
        formula == null ||
        _tonsController.text.trim().isEmpty) {
      _showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    context.read<ProductionFormCubit>().submit(
      id: widget.editId,
      draft: ProductionOrderDraft(
        productId: product.id,
        formulaId: formula.id,
        totalTons: _tonsController.text,
        status: _status,
        scheduledStart: _parseDate(_scheduledController.text),
        warehouseFinishedGoodsId: _warehouse?.id,
      ),
    );
  }
}

class ProductionMaterialsScreen extends StatelessWidget {
  final int? orderId;

  const ProductionMaterialsScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    final id = orderId;
    if (id == null) {
      return _ProductionOrderPicker(
        title: AppLocalizations.of(context)!.productionMaterialsTitle,
        targetRoute: Routes.productionMaterials,
      );
    }
    return BlocProvider(
      create: (_) => sl<ProductionMaterialsCubit>()..load(id),
      child: _ProductionMaterialsView(orderId: id),
    );
  }
}

class _ProductionMaterialsView extends StatelessWidget {
  final int orderId;

  const _ProductionMaterialsView({required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProductionMaterialsCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.productionMaterialsTitle)),
      floatingActionButton: PernitFloatingActionButton(
        heroTag: 'production-material-create',
        tooltip: l10n.productionMaterialCreate,
        onPressed: () => _showMaterialSheet(context, orderId: orderId),
        icon: Icons.add_rounded,
      ),
      body: BlocConsumer<ProductionMaterialsCubit, ProductionMaterialsState>(
        listener: (context, state) {
          if (state.failure != null) {
            _showFailure(context, state.failure!);
          }
        },
        builder: (context, state) {
          if (state is ProductionMaterialsLoading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.items.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => cubit.load(orderId),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(12.r),
                children: [_EmptyState(message: l10n.productionNoMaterials)],
              ),
            );
          }
          final isLoadingMore = state is ProductionMaterialsLoading;
          return RefreshIndicator(
            onRefresh: () => cubit.load(orderId),
            child: ListView.builder(
              padding: EdgeInsets.all(12.r),
              itemCount: state.items.length + (state.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < state.items.length) {
                  return _ProductionMaterialTile(
                    material: state.items[index],
                    orderId: orderId,
                  );
                }
                return Center(
                  child: PernitButton(
                    label: l10n.rawWorkflowLoadMore,
                    icon: Icons.expand_more_rounded,
                    fullWidth: false,
                    isLoading: isLoadingMore,
                    onPressed: isLoadingMore ? null : cubit.loadMore,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ProductionMaterialTile extends StatelessWidget {
  final ProductionMaterial material;
  final int orderId;

  const _ProductionMaterialTile({
    required this.material,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProductionMaterialsCubit>();
    return _EntityCard(
      title: material.rawMaterialName,
      subtitle:
          '${l10n.productionMaterialQuantityTons}: ${material.quantityTons ?? ''}',
      leading: Icons.inventory_2_outlined,
      trailing: [
        PernitActionIconButton(
          tooltip: l10n.screenEditAction,
          onPressed: () =>
              _showMaterialSheet(context, orderId: orderId, material: material),
          icon: Icons.edit_outlined,
        ),
        PernitActionIconButton(
          tooltip: l10n.screenDeleteAction,
          onPressed: () async {
            if (await _confirm(context, l10n.productionMaterialDeleteConfirm)) {
              await cubit.delete(material.id);
            }
          },
          icon: Icons.delete_outline,
        ),
      ],
    );
  }
}

class ProductionStatusScreen extends StatelessWidget {
  final int? orderId;

  const ProductionStatusScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    final id = orderId;
    if (id == null) {
      return _ProductionOrderPicker(
        title: AppLocalizations.of(context)!.productionStatusTitle,
        targetRoute: Routes.productionStatus,
      );
    }
    return BlocProvider(
      create: (_) => sl<ProductionActionsCubit>()..load(id),
      child: _ProductionStatusView(orderId: id),
    );
  }
}

class _ProductionStatusView extends StatefulWidget {
  final int orderId;

  const _ProductionStatusView({required this.orderId});

  @override
  State<_ProductionStatusView> createState() => _ProductionStatusViewState();
}

class _ProductionStatusViewState extends State<_ProductionStatusView> {
  static const _statuses = [
    'planned',
    'reserved',
    'in_progress',
    'completed',
    'cancelled',
  ];

  String? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ProductionActionsCubit, ProductionActionState>(
      listener: (context, state) {
        if (state is ProductionActionSuccess) {
          _showText(
            context,
            state.action == 'reserve'
                ? l10n.productionReserveSuccess
                : l10n.productionStatusSuccess,
            tone: PernitFeedbackTone.success,
          );
        } else if (state.failure != null) {
          _showFailure(context, state.failure!);
        }
      },
      builder: (context, state) {
        final order = state.order;
        if (state is ProductionActionLoading && order == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (order == null) {
          return _ErrorScaffold(
            title: l10n.productionStatusTitle,
            message: l10n.failureUnknown,
            onRetry: () =>
                context.read<ProductionActionsCubit>().load(widget.orderId),
          );
        }
        _selectedStatus ??= _validDropdownValue(order.status, _statuses);
        final isStatusSubmitting =
            state is ProductionActionSubmitting && state.action == 'status';
        final isReserveSubmitting =
            state is ProductionActionSubmitting && state.action == 'reserve';

        return Scaffold(
          appBar: AppBar(title: Text(l10n.productionStatusTitle)),
          body: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProductionOrderTile(
                  order: order,
                  currentMode: true,
                  showRouteActions: false,
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _validDropdownValue(_selectedStatus, _statuses),
                  decoration: InputDecoration(
                    labelText: l10n.productionStatusCurrent,
                  ),
                  items: [
                    for (final status in _statuses)
                      DropdownMenuItem(value: status, child: Text(status)),
                  ],
                  onChanged: isStatusSubmitting
                      ? null
                      : (value) => setState(() => _selectedStatus = value),
                ),
                SizedBox(height: 14.h),
                PernitButton(
                  label: l10n.productionStatusUpdate,
                  icon: Icons.save_outlined,
                  isLoading: isStatusSubmitting,
                  onPressed: isStatusSubmitting ? null : _updateStatus,
                ),
                SizedBox(height: 10.h),
                PernitButton(
                  label: l10n.productionReserveMaterials,
                  icon: Icons.inventory_2_outlined,
                  variant: PernitButtonVariant.outlined,
                  isLoading: isReserveSubmitting,
                  onPressed: isReserveSubmitting ? null : _reserve,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _updateStatus() async {
    final status = _selectedStatus;
    if (status == null) {
      _showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (await _confirm(context, l10n.productionStatusConfirm(status))) {
      if (!mounted) {
        return;
      }
      await context.read<ProductionActionsCubit>().updateStatus(status);
    }
  }

  Future<void> _reserve() async {
    final l10n = AppLocalizations.of(context)!;
    if (await _confirm(context, l10n.productionReserveConfirm)) {
      if (!mounted) {
        return;
      }
      await context.read<ProductionActionsCubit>().reserveMaterials();
    }
  }
}

class _ProductionOrderPicker extends StatelessWidget {
  final String title;
  final String targetRoute;

  const _ProductionOrderPicker({
    required this.title,
    required this.targetRoute,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => sl<ProductionListCubit>()..load(),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: _ProductionListBody(
            emptyText: l10n.productionNoOrders,
            onRefresh: () => context.read<ProductionListCubit>().load(),
            onLoadMore: () => context.read<ProductionListCubit>().loadMore(),
            targetRoute: targetRoute,
          ),
        ),
      ),
    );
  }
}

Future<void> _showMaterialSheet(
  BuildContext context, {
  required int orderId,
  ProductionMaterial? material,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: context.read<ProductionMaterialsCubit>(),
      child: _MaterialSheet(orderId: orderId, material: material),
    ),
  );
}

class _MaterialSheet extends StatefulWidget {
  final int orderId;
  final ProductionMaterial? material;

  const _MaterialSheet({required this.orderId, this.material});

  @override
  State<_MaterialSheet> createState() => _MaterialSheetState();
}

class _MaterialSheetState extends State<_MaterialSheet> {
  final _quantityController = TextEditingController();
  ProductionLookup? _receivedRawMaterial;

  @override
  void initState() {
    super.initState();
    final material = widget.material;
    if (material != null) {
      _receivedRawMaterial = ProductionLookup(
        id: material.receivedRawMaterialId,
        label: material.rawMaterialName,
      );
      _quantityController.text = material.quantityTons ?? '';
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        12.h,
        16.w,
        16.h + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetHeader(
              title: widget.material == null
                  ? l10n.productionMaterialCreate
                  : l10n.productionMaterialEdit,
            ),
            PernitLookupAutocompleteField<int>(
              fetchItems: (query) async {
                final items = await context
                    .read<ProductionMaterialsCubit>()
                    .searchReceivedRawMaterials(query);
                return items.map(_lookupItem).toList(growable: false);
              },
              selectedItem: _receivedRawMaterial == null
                  ? null
                  : _lookupItem(_receivedRawMaterial!),
              onSelected: (item) => setState(
                () => _receivedRawMaterial = ProductionLookup(
                  id: item.value,
                  label: item.label,
                ),
              ),
              onCleared: () => setState(() => _receivedRawMaterial = null),
              labelText: l10n.productionMaterialRawMaterial,
              hintText: l10n.productionMaterialRawMaterialHint,
              emptyText: l10n.commonNoResults,
              errorText: l10n.failureUnknown,
              loadingText: l10n.commonLoading,
              retryText: l10n.commonRetry,
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _quantityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
              ],
              decoration: InputDecoration(
                labelText: l10n.productionMaterialQuantityTons,
                hintText: l10n.productionMaterialQuantityTonsHint,
              ),
            ),
            SizedBox(height: 18.h),
            PernitButton(
              label: l10n.commonSave,
              icon: Icons.save_outlined,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final item = _receivedRawMaterial;
    if (item == null) {
      _showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    final ok = await context.read<ProductionMaterialsCubit>().save(
      materialId: widget.material?.id,
      draft: ProductionMaterialDraft(
        productionOrderId: widget.orderId,
        receivedRawMaterialId: item.id,
        quantityTons: _quantityController.text,
      ),
    );
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }
}

class _EntityCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData leading;
  final Widget? badge;
  final List<Widget> trailing;
  final List<Widget> footer;
  final VoidCallback? onTap;

  const _EntityCard({
    required this.title,
    required this.subtitle,
    required this.leading,
    this.badge,
    this.trailing = const [],
    this.footer = const [],
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: PernitColors.borderMuted),
        boxShadow: const [
          BoxShadow(
            color: PernitColors.shadowMuted,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: PernitColors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42.r,
                      height: 42.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: PernitColors.primary.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        leading,
                        color: PernitColors.primary,
                        size: 21.r,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: PernitColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    if (badge != null) ...[
                      SizedBox(width: 8.w),
                      Flexible(
                        fit: FlexFit.loose,
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 136.w),
                            child: badge!,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (trailing.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Wrap(
                      spacing: 4.w,
                      runSpacing: 4.h,
                      children: trailing,
                    ),
                  ),
                ],
                if (footer.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Wrap(spacing: 6.w, runSpacing: 6.h, children: footer),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final tone = switch (status) {
      'completed' || 'reserved' => PernitStatusBadgeTone.success,
      'cancelled' => PernitStatusBadgeTone.danger,
      'in_progress' => PernitStatusBadgeTone.neutral,
      _ => PernitStatusBadgeTone.pending,
    };
    return PernitStatusBadge(label: status, tone: tone);
  }
}

class _SmallInfo extends StatelessWidget {
  final String text;

  const _SmallInfo(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: PernitColors.background,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;

  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 36.r, color: PernitColors.textMuted),
          SizedBox(height: 8.h),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final String title;

  const _SheetHeader({required this.title});

  @override
  Widget build(BuildContext context) => PernitSheetHeader(title: title);
}

class _ErrorScaffold extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;

  const _ErrorScaffold({
    required this.title,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              SizedBox(height: 12.h),
              PernitButton(
                label: l10n.commonRetry,
                icon: Icons.refresh_rounded,
                fullWidth: false,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

PernitLookupItem<int> _lookupItem(ProductionLookup item) {
  return PernitLookupItem<int>(
    value: item.id,
    label: item.label,
    subtitle: item.subtitle,
  );
}

DateTime? _parseDate(String value) {
  final text = value.trim();
  if (text.isEmpty) {
    return null;
  }
  return DateTime.tryParse(text);
}

String? _dateText(DateTime? date) {
  if (date == null) {
    return null;
  }
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String? _validDropdownValue(String? value, List<String> allowedValues) {
  if (value == null) {
    return null;
  }
  var matches = 0;
  for (final item in allowedValues) {
    if (item == value) {
      matches++;
    }
  }
  return matches == 1 ? value : null;
}

Future<bool> _confirm(BuildContext context, String message) async {
  final l10n = AppLocalizations.of(context)!;
  return showPernitConfirmationDialog(
    context: context,
    title: l10n.commonConfirm,
    message: message,
    cancelLabel: l10n.commonCancel,
    confirmLabel: l10n.commonConfirm,
    danger: true,
  );
}

void _showFailure(BuildContext context, Failure failure) {
  final l10n = AppLocalizations.of(context)!;
  _showText(
    context,
    FailureMessageLocalizer.messageForFailure(l10n, failure),
    tone: PernitFeedbackTone.error,
  );
}

bool _hasPermission(String permission) {
  if (!sl.isRegistered<AuthSessionCubit>()) return true;
  final state = sl<AuthSessionCubit>().state;
  return state is AuthSessionAuthenticated &&
      state.session.user.hasPermission(permission);
}

void _showText(
  BuildContext context,
  String message, {
  PernitFeedbackTone tone = PernitFeedbackTone.info,
}) {
  PernitFeedback.show(context, message: message, tone: tone);
}
