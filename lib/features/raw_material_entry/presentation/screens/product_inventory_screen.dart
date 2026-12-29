import '../../../../core/value_objects/erp_decimal.dart';
import '../../../production/presentation/production_workflow_presentation.dart';
import '../../../orders/presentation/screens/warehouse_tasks.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/export/inventory_pdf_exporter.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_bottom_segmented_bar.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../domain/entities/inventory_workflow.dart';
import '../bloc/product_inventory_cubit.dart';
import '../bloc/product_inventory_state.dart';
import '../widgets/inventory_pdf_fab.dart';
import '../widgets/inventory_summary.dart';

class ProductInventoryScreen extends StatelessWidget {
  const ProductInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductInventoryCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.inventoryProductWarehouseTab,
          ),
        ),
        body: const ProductInventoryPanel(),
      ),
    );
  }
}

class ProductInventoryPanel extends StatefulWidget {
  const ProductInventoryPanel({super.key});

  @override
  State<ProductInventoryPanel> createState() => _ProductInventoryPanelState();
}

class _ProductInventoryPanelState extends State<ProductInventoryPanel> {
  var _selectedTab = 0;
  final _searchController = TextEditingController();
  var _searchQuery = '';
  final _selectedWarehouses = <int>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilterSheet(
    BuildContext context,
    ProductInventoryState state,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final warehouses = <int, String>{
      for (final item in state.productStock)
        item.warehouseId: item.warehouseName,
    };
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16.h),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.invFilterTitle,
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                    ),
                    if (_selectedWarehouses.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() => _selectedWarehouses.clear());
                          setSheetState(() {});
                        },
                        child: Text(l10n.invClearAll),
                      ),
                  ],
                ),
                if (warehouses.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.invWarehouseFilter,
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final warehouseId in warehouses.keys)
                        FilterChip(
                          label: Text(warehouses[warehouseId]!),
                          selected: _selectedWarehouses.contains(warehouseId),
                          onSelected: (v) {
                            setState(() {
                              if (v) {
                                _selectedWarehouses.add(warehouseId);
                              } else {
                                _selectedWarehouses.remove(warehouseId);
                              }
                            });
                            setSheetState(() {});
                          },
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                PernitButton(
                  label: l10n.invApplyFilters,
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ProductInventoryCubit, ProductInventoryState>(
      listener: (context, state) {
        if (state is ProductInventoryError) {
          final message = FailureMessageLocalizer.messageForFailure(
            l10n,
            state.failure,
          );
          PernitFeedback.error(context, message);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProductInventoryCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_selectedTab == 0) ...[
              InventorySummary(
                trailing: PopupMenuButton<int>(
                  icon: const Icon(Icons.more_vert),
                  tooltip: l10n.whMore,
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 0, child: Text(l10n.rawSilosTab)),
                    if (hasPermission('erpsystem.change_inventoryproduct'))
                      PopupMenuItem(
                        value: 1,
                        child: Text(l10n.productInventoryManualMovementTab),
                      ),
                  ],
                  onSelected: (value) async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => value == 0
                            ? const PackingScreen(readOnly: true)
                            : BlocProvider.value(
                                value: cubit,
                                child: Scaffold(
                                  appBar: AppBar(
                                    title: Text(
                                      l10n.productInventoryManualMovementTab,
                                    ),
                                  ),
                                  body: SafeArea(
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child:
                                          BlocBuilder<
                                            ProductInventoryCubit,
                                            ProductInventoryState
                                          >(
                                            builder: (_, current) =>
                                                _ProductManualMovementTab(
                                                  state: current,
                                                  cubit: cubit,
                                                ),
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    );
                    if (context.mounted && value == 1) await cubit.load();
                  },
                ),
                count: l10n.rawInventoryProductCount(state.stockTotalCount),
                lastLoaded: state.lastLoadedAt,
                warning: state.stockWasTruncated
                    ? l10n.inventoryTruncatedWarning(state.stockTotalCount)
                    : null,
                searchController: _searchController,
                onSearchChanged: (v) => setState(() => _searchQuery = v),
                searchHint: l10n.invProductSearch,
                onFilterPressed: () => _openFilterSheet(context, state),
                activeFilterCount: _selectedWarehouses.length,
              ),
              Expanded(
                child: Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: cubit.load,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child:
                            state is ProductInventoryLoading &&
                                state.productStock.isEmpty
                            ? const _ProductInventoryLoadingList()
                            : _ProductStockTab(
                                state: state,
                                searchQuery: _searchQuery,
                                selectedWarehouses: _selectedWarehouses,
                              ),
                      ),
                    ),

                    PositionedDirectional(
                      end: 16.w,
                      bottom: 16.h,
                      child: InventoryPdfFab(
                        tooltip: l10n.inventoryDownloadPdf,
                        heroTag: 'product-inventory-pdf',
                        onPressed: state is ProductInventoryLoading
                            ? null
                            : () => _exportProductPdf(context, state, l10n),
                      ),
                    ),
                  ],
                ),
              ),
            ] else
              Expanded(child: WarehouseTasksPanel(loads: _selectedTab == 2)),
            _ProductBottomBar(
              selectedIndex: _selectedTab,
              onSelected: (index) {
                if (_selectedTab != 0 && index == 0) cubit.load();
                setState(() => _selectedTab = index);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _exportProductPdf(
    BuildContext context,
    ProductInventoryState state,
    AppLocalizations l10n,
  ) async {
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    final rows = _visibleStock(state, _searchQuery, _selectedWarehouses)
        .map(
          (item) => PdfInventoryRow(
            name: item.productName,
            warehouse: item.warehouseName,
            quantity: item.quantity.toStringAsFixed(3),
            available: item.availableQuantity.toStringAsFixed(3),
            reserved: item.reservedQuantity.toStringAsFixed(3),
            unit: item.unitName ?? '',
          ),
        )
        .toList();
    try {
      ByteData? fontData;
      try {
        fontData = await DefaultAssetBundle.of(
          context,
        ).load('assets/fonts/Cairo-Bold.ttf');
      } catch (_) {
        fontData = null;
      }
      final bytes = await InventoryPdfExporter.generateReport(
        labels: PdfLabels(
          title: l10n.inventoryProductWarehouseTab,
          item: l10n.inventoryPdfItem,
          warehouse: l10n.inventoryPdfWarehouse,
          total: l10n.inventoryPdfTotal,
          available: l10n.inventoryPdfAvailable,
          reserved: l10n.inventoryPdfReserved,
          unit: l10n.inventoryPdfUnit,
          lastLoaded: l10n.inventoryPdfLastLoaded,
          items: l10n.inventoryPdfItems,
          truncatedNote: state.stockWasTruncated
              ? l10n.inventoryPdfTruncatedNote(state.stockTotalCount)
              : null,
        ),
        lastLoadedAt: state.lastLoadedAt,
        itemCount: rows.length,
        rows: rows,
        fontData: fontData,
        isRtl: isRtl,
      );
      if (context.mounted) {
        await InventoryPdfExporter.sharePdf(
          bytes,
          filename: 'product_inventory.pdf',
        );
      }
    } catch (_) {
      if (context.mounted) {
        PernitFeedback.error(context, l10n.inventoryPdfExportError);
      }
    }
  }
}

class _ProductBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _ProductBottomBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PernitBottomSegmentedBar(
      selectedIndex: selectedIndex,
      onSelected: onSelected,
      items: [
        PernitBottomSegmentedBarItem(
          icon: Icons.inventory_2_outlined,
          label: l10n.productInventoryStockTab,
        ),
        PernitBottomSegmentedBarItem(
          icon: Icons.fact_check_outlined,
          label: l10n.productInventoryReceiveTab,
        ),
        PernitBottomSegmentedBarItem(
          icon: Icons.local_shipping_outlined,
          label: l10n.whLoads,
        ),
      ],
    );
  }
}

class _ProductInventoryLoadingList extends StatelessWidget {
  const _ProductInventoryLoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: 220.h),
        const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

class _ProductStockTab extends StatelessWidget {
  final ProductInventoryState state;
  final String searchQuery;
  final Set<int> selectedWarehouses;

  const _ProductStockTab({
    required this.state,
    this.searchQuery = '',
    this.selectedWarehouses = const {},
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = _visibleStock(state, searchQuery, selectedWarehouses);
    if (filtered.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [_ProductEmptyState(message: l10n.rawInventoryProductEmpty)],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 76.h),
      itemBuilder: (context, index) {
        return _ProductStockCard(item: filtered[index]);
      },
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemCount: filtered.length,
    );
  }
}

class _ProductStockCard extends StatelessWidget {
  final ProductStockItem item;

  const _ProductStockCard({required this.item});

  @override
  Widget build(BuildContext context) {
    String quantity(double value) =>
        '${value.toStringAsFixed(3)} ${item.unitName ?? ''}'.trimRight();
    return InkWell(
      onTap: () => _openProductMovementHistorySheet(context, item),
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PernitColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: PernitColors.borderMuted),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const PernitIconDisc(Icons.inventory_outlined, size: 36),
                SizedBox(width: 9.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        item.warehouseName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: PernitColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: PernitColors.textMuted,
                ),
              ],
            ),
            SizedBox(height: 6.h),
            StockQuantities(
              total: quantity(item.quantity),
              available: quantity(item.availableQuantity),
              reserved: quantity(item.reservedQuantity),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductManualMovementTab extends StatefulWidget {
  final ProductInventoryState state;
  final ProductInventoryCubit cubit;

  const _ProductManualMovementTab({required this.state, required this.cubit});

  @override
  State<_ProductManualMovementTab> createState() =>
      _ProductManualMovementTabState();
}

class _ProductManualMovementTabState extends State<_ProductManualMovementTab> {
  final _quantityController = TextEditingController();
  int? _stockItemId;
  var _moveType = InventoryMovementType.inbound;
  String? _error;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    final selectedItem = _selectedStockItem(state.productStock);
    final isSubmitting =
        state is ProductInventoryWorking &&
        state.action == ProductInventoryAction.creatingMovement;
    return ListView(
      children: [
        Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: PernitColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: PernitColors.borderMuted),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.inventoryMovementManualTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              SizedBox(height: 10.h),
              DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: _validDropdownValue(
                  _stockItemId,
                  state.productStock.map((item) => item.id),
                ),
                items: [
                  for (final item in state.productStock)
                    DropdownMenuItem(
                      value: item.id,
                      child: Text(
                        _productStockLabel(item),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: isSubmitting
                    ? null
                    : (value) {
                        setState(() {
                          _stockItemId = value;
                          _error = null;
                        });
                        final item = _selectedStockItem(state.productStock);
                        if (item != null) {
                          widget.cubit.loadMovementsForStock(item);
                        }
                      },
                decoration: InputDecoration(
                  labelText: l10n.productInventoryStockTab,
                  prefixIcon: const Icon(Icons.inventory_2_outlined),
                ),
              ),
              SizedBox(height: 8.h),
              DropdownButtonFormField<InventoryMovementType>(
                isExpanded: true,
                initialValue: _moveType,
                items: [
                  DropdownMenuItem(
                    value: InventoryMovementType.inbound,
                    child: Text(l10n.inventoryMovementIn),
                  ),
                  DropdownMenuItem(
                    value: InventoryMovementType.outbound,
                    child: Text(l10n.inventoryMovementOut),
                  ),
                ],
                onChanged: isSubmitting
                    ? null
                    : (value) => setState(() {
                        _moveType = value ?? InventoryMovementType.inbound;
                        _error = null;
                      }),
                decoration: InputDecoration(
                  labelText: l10n.inventoryMovementType,
                  prefixIcon: const Icon(Icons.swap_horiz_rounded),
                ),
              ),
              SizedBox(height: 8.h),
              TextField(
                controller: _quantityController,
                enabled: !isSubmitting,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'^[0-9٠-٩۰-۹]*[.,٫]?[0-9٠-٩۰-۹]{0,6}'),
                  ),
                ],
                decoration: InputDecoration(
                  labelText: l10n.inventoryMovementQuantity,
                  prefixIcon: const Icon(Icons.numbers_outlined),
                  suffixText: selectedItem?.unitName,
                ),
              ),
              if (_error != null) ...[
                SizedBox(height: 6.h),
                Text(
                  _error!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: PernitColors.danger),
                ),
              ],
              SizedBox(height: 10.h),
              PernitButton(
                label: l10n.commonSave,
                icon: Icons.save_outlined,
                isLoading: isSubmitting,
                onPressed: isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        if (selectedItem == null)
          _ProductEmptyState(message: l10n.inventoryMovementSelectStock)
        else
          _ProductMovementList(
            movements: state.stockMovements,
            isLoading:
                state is ProductInventoryWorking &&
                state.action == ProductInventoryAction.loadingMovements,
            hasMore: state.movementHasNextPage,
            onLoadMore: widget.cubit.loadMoreMovements,
          ),
      ],
    );
  }

  ProductStockItem? _selectedStockItem(List<ProductStockItem> stockItems) {
    final id = _stockItemId;
    if (id == null) {
      return null;
    }
    for (final item in stockItems) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final quantity = double.tryParse(
      ErpDecimal.tryParseLocalized(_quantityController.text)?.value ?? '',
    );
    if (_stockItemId == null || quantity == null || quantity <= 0) {
      setState(() => _error = l10n.inventoryMovementRequired);
      return;
    }
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.inventoryMovementManualTitle,
      message: l10n.inventoryMovementConfirm,
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonConfirm,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final ok = await widget.cubit.createManualMovement(
      ProductStockMovementDraft(
        inventoryProductId: _stockItemId!,
        moveType: _moveType,
        quantity: quantity,
      ),
    );
    if (ok && mounted) {
      _quantityController.clear();
      setState(() => _error = null);
      PernitFeedback.success(context, l10n.inventoryMovementSuccess);
    }
  }
}

Future<void> _openProductMovementHistorySheet(
  BuildContext context,
  ProductStockItem item,
) {
  final cubit = context.read<ProductInventoryCubit>();
  cubit.loadMovementsForStock(item);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _ProductMovementHistorySheet(item: item),
    ),
  );
}

class _ProductMovementHistorySheet extends StatelessWidget {
  final ProductStockItem item;

  const _ProductMovementHistorySheet({required this.item});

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
      child: BlocBuilder<ProductInventoryCubit, ProductInventoryState>(
        builder: (context, state) {
          final isLoading =
              state is ProductInventoryWorking &&
              state.action == ProductInventoryAction.loadingMovements &&
              state.activeStockItemId == item.id;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PernitSheetHeader(
                title: l10n.inventoryMovementHistoryTitle,
                subtitle: Text(
                  '${item.productName}${l10n.separatorDot}${item.warehouseName}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Flexible(
                child: _ProductMovementList(
                  movements: state.stockMovements,
                  isLoading: isLoading && state.stockMovements.isEmpty,
                  hasMore: state.movementHasNextPage,
                  onLoadMore: context
                      .read<ProductInventoryCubit>()
                      .loadMoreMovements,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductMovementList extends StatelessWidget {
  final List<ProductStockMovement> movements;
  final bool isLoading;
  final bool hasMore;
  final VoidCallback onLoadMore;

  const _ProductMovementList({
    required this.movements,
    required this.isLoading,
    required this.hasMore,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (movements.isEmpty) {
      return _ProductEmptyState(message: l10n.inventoryMovementEmpty);
    }
    return ListView.separated(
      shrinkWrap: true,
      itemBuilder: (context, index) {
        if (index == movements.length) {
          return Center(
            child: PernitButton(
              label: l10n.inventoryMovementLoadMore,
              icon: Icons.expand_more_rounded,
              fullWidth: false,
              onPressed: onLoadMore,
            ),
          );
        }
        return _ProductMovementTile(movement: movements[index]);
      },
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemCount: movements.length + (hasMore ? 1 : 0),
    );
  }
}

class _ProductMovementTile extends StatelessWidget {
  final ProductStockMovement movement;

  const _ProductMovementTile({required this.movement});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isIn = movement.moveType == InventoryMovementType.inbound;
    final createdAt = movement.createdAt == null
        ? null
        : DateFormat('yyyy-MM-dd HH:mm').format(movement.createdAt!);
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                isIn ? Icons.call_received_rounded : Icons.call_made_rounded,
                color: isIn ? PernitColors.success : PernitColors.danger,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  _movementTypeLabel(l10n, movement.moveType),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Text(
                  '${movement.quantity.toStringAsFixed(3)} ${movement.unitName ?? ''}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isIn ? PernitColors.success : PernitColors.danger,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 4.h,
            children: [
              if (createdAt != null)
                InventoryDetail(
                  label: '${l10n.inventoryMovementTime}: $createdAt',
                ),
              InventoryDetail(
                label:
                    '${l10n.inventoryMovementUser}: ${movement.userName ?? '-'}',
              ),
              InventoryDetail(
                label:
                    '${l10n.inventoryMovementReference}: ${_referenceLabel(l10n, movement.referenceType, movement.referenceId)}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductEmptyState extends StatelessWidget {
  final String message;

  const _ProductEmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 38.r,
            color: PernitColors.textMuted,
          ),
          SizedBox(height: 8.h),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

String _productStockLabel(ProductStockItem item) {
  return '${item.productName} - ${item.warehouseName}';
}

String _movementTypeLabel(
  AppLocalizations l10n,
  InventoryMovementType moveType,
) {
  return moveType == InventoryMovementType.inbound
      ? l10n.inventoryMovementIn
      : l10n.inventoryMovementOut;
}

String _referenceLabel(
  AppLocalizations l10n,
  String? referenceType,
  String? referenceId,
) {
  final type = referenceType?.trim();
  if (type == null || type.isEmpty || type == 'manual_inventory') {
    return l10n.inventoryMovementManualReference;
  }
  final id = referenceId?.trim();
  return id == null || id.isEmpty ? type : '$type #$id';
}

T? _validDropdownValue<T>(T? value, Iterable<T> allowedValues) {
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

List<ProductStockItem> _visibleStock(
  ProductInventoryState state,
  String searchQuery,
  Set<int> selectedWarehouses,
) {
  final query = searchQuery.trim().toLowerCase();
  return state.productStock.where((item) {
    if (query.isNotEmpty) {
      final matchesName = item.productName.toLowerCase().contains(query);
      final matchesWarehouse = item.warehouseName.toLowerCase().contains(query);
      if (!matchesName && !matchesWarehouse) return false;
    }
    if (selectedWarehouses.isNotEmpty &&
        !selectedWarehouses.contains(item.warehouseId)) {
      return false;
    }
    return true;
  }).toList();
}
