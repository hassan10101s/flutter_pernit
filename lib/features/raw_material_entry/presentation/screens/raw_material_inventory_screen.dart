import '../../../../design_system/forms/stock_date_field.dart';
import '../../../production/presentation/plan_edit_sheet.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/errors/api_result.dart';
import '../../../production/presentation/screens/widgets/silo_visual.dart';
import '../../../production/domain/entities/production_silo.dart';
import '../../../production/presentation/silo_mass_formatter.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/export/inventory_pdf_exporter.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_bottom_segmented_bar.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../domain/entities/inventory_workflow.dart';
import '../../domain/entities/raw_material_entry.dart';
import '../../domain/entities/raw_material_entry_lookup.dart';
import '../bloc/raw_material_inventory_cubit.dart';
import '../bloc/raw_material_inventory_state.dart';
import '../widgets/inventory_pdf_fab.dart';
import '../widgets/inventory_summary.dart';
import '../widgets/raw_material_workflow_card.dart';

class RawMaterialInventoryScreen extends StatelessWidget {
  const RawMaterialInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RawMaterialInventoryCubit>()..load(),
      child: const _RawMaterialContentView(),
    );
  }
}

class _RawMaterialContentView extends StatefulWidget {
  const _RawMaterialContentView();

  @override
  State<_RawMaterialContentView> createState() =>
      _RawMaterialContentViewState();
}

class _RawMaterialContentViewState extends State<_RawMaterialContentView> {
  var _selectedTab = 0;
  final _searchController = TextEditingController();
  var _searchQuery = '';
  final _selectedSuppliers = <String>{};
  final _selectedWarehouses = <int>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilterSheet(
    BuildContext context,
    RawMaterialInventoryState state,
  ) async {
    final suppliers = <String>{
      for (final e in state.entries)
        if ((e.supplierName ?? '').trim().isNotEmpty)
          (e.supplierName ?? '').trim(),
    }.toList()..sort();
    final l10n = AppLocalizations.of(context)!;
    final warehouses = <int, String>{
      for (final item in state.stockItems) item.warehouseId: item.warehouseName,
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
                    if (_selectedSuppliers.isNotEmpty ||
                        _selectedWarehouses.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedSuppliers.clear();
                            _selectedWarehouses.clear();
                          });
                          setSheetState(() {});
                        },
                        child: Text(l10n.invClearAll),
                      ),
                  ],
                ),
                if (suppliers.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.invSupplierItems,
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final sup in suppliers)
                        FilterChip(
                          label: Text(sup),
                          selected: _selectedSuppliers.contains(sup),
                          onSelected: (v) {
                            setState(() {
                              if (v) {
                                _selectedSuppliers.add(sup);
                              } else {
                                _selectedSuppliers.remove(sup);
                              }
                            });
                            setSheetState(() {});
                          },
                        ),
                    ],
                  ),
                ],
                if (warehouses.isNotEmpty) ...[
                  const SizedBox(height: 12),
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
    return BlocConsumer<RawMaterialInventoryCubit, RawMaterialInventoryState>(
      listener: (context, state) {
        if (state is RawMaterialInventoryError) {
          final message = FailureMessageLocalizer.messageForFailure(
            l10n,
            state.failure,
          );
          PernitFeedback.error(context, message);
        }
      },
      builder: (context, state) {
        final cubit = context.read<RawMaterialInventoryCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_selectedTab != 3)
              InventorySummary(
                count: l10n.rawInventoryCurrentCount(state.stockTotalCount),
                lastLoaded: state.lastLoadedAt,
                warning: state.stockWasTruncated
                    ? l10n.inventoryTruncatedWarning(state.stockTotalCount)
                    : null,
                searchController: _searchController,
                onSearchChanged: (v) => setState(() => _searchQuery = v),
                searchHint: l10n.invRawSearch,
                onFilterPressed: () => _openFilterSheet(context, state),
                activeFilterCount:
                    _selectedSuppliers.length + _selectedWarehouses.length,
              ),
            Expanded(
              child: Stack(
                children: [
                  if (_selectedTab == 3)
                    const _StorageSilosTab()
                  else
                    RefreshIndicator(
                      onRefresh: cubit.load,
                      child: switch (state) {
                        RawMaterialInventoryLoading(
                          :final entries,
                          :final stockItems,
                        )
                            when entries.isEmpty && stockItems.isEmpty =>
                          const _InventoryLoadingList(),
                        _ => switch (_selectedTab) {
                          0 => _CurrentStockTab(
                            state: state,
                            searchQuery: _searchQuery,
                            selectedSuppliers: _selectedSuppliers,
                            selectedWarehouses: _selectedWarehouses,
                          ),
                          1 => _RawMaterialReceivingTab(
                            state: state,
                            cubit: cubit,
                          ),
                          _ => _RawMaterialManualMovementTab(
                            state: state,
                            cubit: cubit,
                          ),
                        },
                      },
                    ),
                  if (_selectedTab == 0)
                    PositionedDirectional(
                      end: 16.w,
                      bottom: 16.h,
                      child: InventoryPdfFab(
                        tooltip: l10n.inventoryDownloadPdf,
                        heroTag: 'raw-inventory-pdf',
                        onPressed: state is RawMaterialInventoryLoading
                            ? null
                            : () => _exportRawPdf(context, state, l10n),
                      ),
                    ),
                ],
              ),
            ),
            _RawBottomBar(
              selectedIndex: _selectedTab,
              onSelected: (index) => setState(() => _selectedTab = index),
            ),
          ],
        );
      },
    );
  }

  Future<void> _exportRawPdf(
    BuildContext context,
    RawMaterialInventoryState state,
    AppLocalizations l10n,
  ) async {
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    final items =
        _visibleStock(
              state,
              _searchQuery,
              _selectedWarehouses,
              _selectedSuppliers,
            )
            .map(
              (item) => PdfInventoryRow(
                name: item.rawMaterialName,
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
          title: l10n.menuInventory,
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
        itemCount: items.length,
        rows: items,
        fontData: fontData,
        isRtl: isRtl,
      );
      if (context.mounted) {
        await InventoryPdfExporter.sharePdf(
          bytes,
          filename: 'raw_material_inventory.pdf',
        );
      }
    } catch (_) {
      if (context.mounted) {
        PernitFeedback.error(context, l10n.inventoryPdfExportError);
      }
    }
  }
}

class _RawBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _RawBottomBar({required this.selectedIndex, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PernitBottomSegmentedBar(
      selectedIndex: selectedIndex,
      onSelected: onSelected,
      items: [
        PernitBottomSegmentedBarItem(
          icon: Icons.inventory_2_outlined,
          label: l10n.rawInventoryCurrentTab,
        ),
        PernitBottomSegmentedBarItem(
          icon: Icons.scale_outlined,
          label: l10n.rawInventoryReceivingTab,
        ),
        PernitBottomSegmentedBarItem(
          icon: Icons.swap_horiz_rounded,
          label: l10n.rawInventoryManualMovementTab,
        ),
        PernitBottomSegmentedBarItem(
          icon: Icons.storage_rounded,
          label: l10n.rawSilosTab,
        ),
      ],
    );
  }
}

class _CurrentStockTab extends StatelessWidget {
  final RawMaterialInventoryState state;
  final String searchQuery;
  final Set<String> selectedSuppliers;
  final Set<int> selectedWarehouses;

  const _CurrentStockTab({
    required this.state,
    this.searchQuery = '',
    this.selectedSuppliers = const {},
    this.selectedWarehouses = const {},
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = _visibleStock(
      state,
      searchQuery,
      selectedWarehouses,
      selectedSuppliers,
    );
    if (filtered.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _InventoryEmptyState(message: l10n.rawInventoryCurrentEmpty),
        ],
      );
    }

    final byWarehouse = <String, List<RawMaterialStockItem>>{};
    for (final item in filtered) {
      byWarehouse.putIfAbsent(item.warehouseName, () => []).add(item);
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 84),
      children: [
        for (final warehouse in byWarehouse.entries) ...[
          _WarehouseStockCard(
            warehouseName: warehouse.key,
            items: warehouse.value,
            isSiloOnly:
                warehouse.key.contains('صومعة') ||
                state.entries.any(
                  (e) =>
                      e.isBulk &&
                      (e.storageSiloName == warehouse.key ||
                          warehouse.value.any(
                            (i) => i.rawMaterialId == e.rawMaterialId,
                          )),
                ),
          ),
          SizedBox(height: 10.h),
        ],
      ],
    );
  }
}

class _InventoryLoadingList extends StatelessWidget {
  const _InventoryLoadingList();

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

class _WarehouseStockCard extends StatelessWidget {
  final String warehouseName;
  final List<RawMaterialStockItem> items;
  final bool isSiloOnly;

  const _WarehouseStockCard({
    required this.warehouseName,
    required this.items,
    this.isSiloOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(12.r),
            child: Row(
              children: [
                PernitIconDisc(
                  isSiloOnly
                      ? Icons.storage_outlined
                      : Icons.warehouse_outlined,
                  size: 36,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    warehouseName,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text(
                  l10n.rawInventoryItemsCount(items.length),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (var index = 0; index < items.length; index++) ...[
            _StockRow(item: items[index]),
            if (index < items.length - 1)
              const Divider(height: 1, indent: 12, endIndent: 12),
          ],
        ],
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  final RawMaterialStockItem item;

  const _StockRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String inTons(double kg) =>
        '${NumberFormat('0.######', l10n.localeName).format(kg / 1000)} ${l10n.ton}';
    return InkWell(
      onTap: () => _openRawMovementHistorySheet(context, item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.rawMaterialName,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: PernitColors.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 8),
            StockQuantities(
              total: inTons(item.quantity),
              available: inTons(item.availableQuantity),
              reserved: inTons(item.reservedQuantity),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _openRawMovementHistorySheet(
  BuildContext context,
  RawMaterialStockItem item,
) {
  final cubit = context.read<RawMaterialInventoryCubit>();
  cubit.loadMovementsForStock(item);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _RawMovementHistorySheet(item: item),
    ),
  );
}

class _RawMovementHistorySheet extends StatelessWidget {
  final RawMaterialStockItem item;

  const _RawMovementHistorySheet({required this.item});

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
      child: BlocBuilder<RawMaterialInventoryCubit, RawMaterialInventoryState>(
        builder: (context, state) {
          final isLoading =
              state is RawMaterialInventoryWorking &&
              state.action == RawMaterialInventoryAction.loadingMovements &&
              state.activeStockItemId == item.id;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PernitSheetHeader(
                title: l10n.inventoryMovementHistoryTitle,
                subtitle: Text(
                  '${item.rawMaterialName}${l10n.separatorDot}${item.warehouseName}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Flexible(
                child: _RawMovementList(
                  movements: state.stockMovements,
                  isLoading: isLoading && state.stockMovements.isEmpty,
                  hasMore: state.movementHasNextPage,
                  onLoadMore: context
                      .read<RawMaterialInventoryCubit>()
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

class _RawMovementList extends StatelessWidget {
  final List<RawMaterialStockMovement> movements;
  final bool isLoading;
  final bool hasMore;
  final VoidCallback onLoadMore;

  const _RawMovementList({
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
      return _InventoryEmptyState(message: l10n.inventoryMovementEmpty);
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
        return _RawMovementTile(movement: movements[index]);
      },
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemCount: movements.length + (hasMore ? 1 : 0),
    );
  }
}

class _RawMovementTile extends StatelessWidget {
  final RawMaterialStockMovement movement;

  const _RawMovementTile({required this.movement});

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
                  '${movement.quantity.toStringAsFixed(3)} ${l10n.bulkRawSaleKg}',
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

class _RawMaterialManualMovementTab extends StatefulWidget {
  final RawMaterialInventoryState state;
  final RawMaterialInventoryCubit cubit;

  const _RawMaterialManualMovementTab({
    required this.state,
    required this.cubit,
  });

  @override
  State<_RawMaterialManualMovementTab> createState() =>
      _RawMaterialManualMovementTabState();
}

class _RawMaterialManualMovementTabState
    extends State<_RawMaterialManualMovementTab> {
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
    final stockItems = state.stockItems;
    final selectedItem = _selectedStockItem(stockItems);
    final isSubmitting =
        state is RawMaterialInventoryWorking &&
        state.action == RawMaterialInventoryAction.creatingMovement;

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
                  stockItems.map((item) => item.id),
                ),
                items: [
                  for (final item in stockItems)
                    DropdownMenuItem(
                      value: item.id,
                      child: Text(
                        _stockItemLabel(item),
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
                        final item = _selectedStockItem(stockItems);
                        if (item != null) {
                          widget.cubit.loadMovementsForStock(item);
                        }
                      },
                decoration: InputDecoration(
                  labelText: l10n.rawInventoryCurrentTab,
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
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
                ],
                decoration: InputDecoration(
                  labelText: l10n.inventoryMovementQuantity,
                  prefixIcon: const Icon(Icons.numbers_outlined),
                  suffixText: selectedItem == null ? null : l10n.bulkRawSaleKg,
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
          _InventoryEmptyState(message: l10n.inventoryMovementSelectStock)
        else
          _RawMovementList(
            movements: state.stockMovements,
            isLoading:
                state is RawMaterialInventoryWorking &&
                state.action == RawMaterialInventoryAction.loadingMovements,
            hasMore: state.movementHasNextPage,
            onLoadMore: widget.cubit.loadMoreMovements,
          ),
      ],
    );
  }

  RawMaterialStockItem? _selectedStockItem(
    List<RawMaterialStockItem> stockItems,
  ) {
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
    final quantity = double.tryParse(_quantityController.text.trim());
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
    final succeeded = await widget.cubit.createManualMovement(
      RawMaterialStockMovementDraft(
        inventoryRawMaterialId: _stockItemId!,
        moveType: _moveType,
        quantity: quantity,
      ),
    );
    if (succeeded && mounted) {
      _quantityController.clear();
      setState(() => _error = null);
      PernitFeedback.success(context, l10n.inventoryMovementSuccess);
    }
  }
}

class _RawMaterialReceivingTab extends StatelessWidget {
  final RawMaterialInventoryState state;
  final RawMaterialInventoryCubit cubit;

  const _RawMaterialReceivingTab({required this.state, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (state.entries.isEmpty) {
      return _InventoryEmptyState(message: l10n.rawInventoryEmpty);
    }

    return ListView(
      children: [
        for (final entry in state.entries) ...[
          _receivingCard(context, entry),
          SizedBox(height: 10.h),
        ],
        if (state.hasNextPage)
          Center(
            child: PernitButton(
              label: l10n.rawWorkflowLoadMore,
              icon: Icons.expand_more_rounded,
              fullWidth: false,
              isLoading: state is RawMaterialInventoryLoadingMore,
              onPressed: state is RawMaterialInventoryLoadingMore
                  ? null
                  : cubit.loadMoreQueue,
            ),
          ),
      ],
    );
  }

  Widget _receivingCard(BuildContext context, RawMaterialEntry entry) {
    final l10n = AppLocalizations.of(context)!;
    final workflow = cubit.receivingWorkflowFor(entry.id);
    final isRejected = entry.status == RawMaterialEntryStatus.rejected;
    final nextStep = isRejected ? null : workflow?.nextIncompleteStep;
    final actionCode = switch (nextStep) {
      'storage' => 'record_storage',
      'weight' => 'record_weight',
      'vehicle_release' => 'release_vehicle',
      _ => null,
    };
    final selectedAction = actionCode == null
        ? null
        : workflow?.action(actionCode);
    final isComplete = workflow != null && nextStep == null;
    final canShowAction =
        actionCode != 'release_vehicle' && selectedAction?.allowed == true;
    final showStorage = actionCode == 'record_storage';
    final showWeight = actionCode == 'record_weight';
    final working =
        state is RawMaterialInventoryWorking &&
        state.activeBatchId == entry.id &&
        (state.action == RawMaterialInventoryAction.loadingStorageLookups ||
            state.action == RawMaterialInventoryAction.recordingStorage ||
            state.action == RawMaterialInventoryAction.recordingWeight ||
            state.action == RawMaterialInventoryAction.releasingVehicle);

    return RawMaterialWorkflowCard(
      entry: entry,
      workflow: workflow,
      statusLabel: isComplete
          ? isRejected
                ? l10n.rawQualityRejected
                : l10n.rawReceivingComplete
          : actionCode == null
          ? l10n.rawReceivingWaitingPrevious
          : showStorage
          ? l10n.rawReceivingAwaitingStorage
          : showWeight
          ? l10n.rawReceivingAwaitingWeight
          : l10n.rawReceivingAwaitingRelease,
      statusTone: isComplete
          ? isRejected
                ? PernitStatusBadgeTone.danger
                : PernitStatusBadgeTone.success
          : PernitStatusBadgeTone.pending,
      actionLabel: isComplete || actionCode == null || !canShowAction
          ? null
          : showStorage
          ? l10n.rawReceivingRecordStorage
          : showWeight
          ? l10n.rawReceivingRecordWeight
          : null,
      actionIcon: actionCode == null || !canShowAction
          ? null
          : showStorage
          ? Icons.warehouse_outlined
          : showWeight
          ? Icons.scale_outlined
          : Icons.exit_to_app_rounded,
      blockers: selectedAction?.allowed == false
          ? selectedAction!.blockers
                .map(
                  (blocker) =>
                      FailureMessageLocalizer.messageForServerCode(
                        l10n,
                        blocker.code,
                      ) ??
                      blocker.message,
                )
                .toList()
          : const [],
      isWorking: working,
      // The weight and storage step circles are tappable. Weight opens the
      // recorded scale image once weighing is done and the weight sheet
      // while it is the next step; storage opens the same entry sheet,
      // prefilled with the recorded values, so it can be edited (until the
      // vehicle is released, which locks the receiving data).
      tappableStepCodes: {
        if (!working &&
            (showWeight && canShowAction ||
                workflow?.step('weight')?.completed == true &&
                    entry.measuredImage?.trim().isNotEmpty == true))
          'weight',
        if (!working &&
            entry.vehicleExitedAt == null &&
            !isRejected &&
            (showStorage && canShowAction ||
                workflow?.step('storage')?.completed == true))
          'storage',
      },
      onStepTap: working
          ? null
          : (stepCode) async {
              switch (stepCode) {
                case 'weight':
                  if (workflow?.step('weight')?.completed == true &&
                      entry.measuredImage?.trim().isNotEmpty == true) {
                    await _openMeasuredImageSheet(context, entry);
                  } else if (showWeight && canShowAction && context.mounted) {
                    await _openWeightSheet(context, entry);
                  }
                case 'storage':
                  if (context.mounted &&
                      entry.vehicleExitedAt == null &&
                      !isRejected &&
                      ((showStorage && canShowAction) ||
                          workflow?.step('storage')?.completed == true)) {
                    await _openStorageSheet(context, entry);
                  }
              }
            },
      onAction: isComplete || selectedAction?.allowed != true
          ? null
          : showStorage
          ? () => _openStorageSheet(context, entry)
          : showWeight
          ? () => _openWeightSheet(context, entry)
          : null,
    );
  }

  Future<void> _openStorageSheet(
    BuildContext context,
    RawMaterialEntry entry,
  ) async {
    final loaded =
        entry.handlingMode == RawMaterialHandlingMode.bulk ||
        await cubit.loadStorageWarehouses(entry.id);
    if (!loaded || !context.mounted) {
      return;
    }
    final succeeded = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _StorageSheet(entry: entry),
      ),
    );
    if (succeeded == true && context.mounted) {
      PernitFeedback.success(
        context,
        AppLocalizations.of(context)!.rawReceivingStorageSuccess,
      );
    }
  }

  Future<void> _openWeightSheet(
    BuildContext context,
    RawMaterialEntry entry,
  ) async {
    final succeeded = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _ActualWeightSheet(entry: entry),
      ),
    );
    if (succeeded == true && context.mounted) {
      PernitFeedback.success(
        context,
        AppLocalizations.of(context)!.rawInventorySuccess,
      );
    }
  }

  Future<void> _openMeasuredImageSheet(
    BuildContext context,
    RawMaterialEntry entry,
  ) async {
    final url = EnvConfig.instance.resolveMediaUrl(entry.measuredImage);
    if (url.isEmpty || !context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: PernitColors.surface,
      builder: (sheetContext) => _ScaleImageViewerSheet(
        title: l10n.rawInventoryScaleImage,
        subtitle: Text(
          '${entry.rawMaterialName}${l10n.separatorDot}'
          '${l10n.rawWorkflowBatch(entry.id)}',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
        ),
        imageUrl: url,
        // Receiving data is locked once the vehicle is released.
        onEdit: entry.vehicleExitedAt == null
            ? () => _openWeightSheet(context, entry)
            : null,
      ),
    );
  }
}

class _StorageSheet extends StatefulWidget {
  final RawMaterialEntry entry;

  const _StorageSheet({required this.entry});

  @override
  State<_StorageSheet> createState() => _StorageSheetState();
}

class _StorageSheetState extends State<_StorageSheet> {
  final _lotController = TextEditingController();
  final _expiryController = TextEditingController();
  int? _warehouseId;
  LookupOption? _storageSilo;
  bool _loadingSilos = false;
  String? _siloLookupError;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Prefill with the already recorded values so the same sheet can be
    // used to edit storage (warehouse/lot/expiry) instead of starting blank.
    _warehouseId = widget.entry.warehouseId;
    final lotNo = widget.entry.lotNo?.trim();
    if (lotNo != null && lotNo.isNotEmpty) {
      _lotController.text = lotNo;
    }
    final expiryDate = widget.entry.expiryDate;
    if (expiryDate != null) {
      _expiryController.text =
          '${expiryDate.year.toString().padLeft(4, '0')}-'
          '${expiryDate.month.toString().padLeft(2, '0')}-'
          '${expiryDate.day.toString().padLeft(2, '0')}';
    }
    if (widget.entry.handlingMode == RawMaterialHandlingMode.bulk) {
      _loadingSilos = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fetchStorageSilos();
      });
    }
  }

  @override
  void dispose() {
    _lotController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<RawMaterialInventoryCubit>();
    return BlocBuilder<RawMaterialInventoryCubit, RawMaterialInventoryState>(
      builder: (context, state) {
        final isSubmitting =
            state is RawMaterialInventoryWorking &&
            state.action == RawMaterialInventoryAction.recordingStorage &&
            state.activeBatchId == widget.entry.id;
        final bulk = widget.entry.handlingMode == RawMaterialHandlingMode.bulk;
        final warehousesUnavailable =
            bulk &&
            !_loadingSilos &&
            _siloLookupError == null &&
            cubit.storageSilos.isEmpty;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16.w,
            14.h,
            16.w,
            16.h + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PernitSheetHeader(
                  title: l10n.rawReceivingRecordStorage,
                  canClose: !isSubmitting,
                  subtitle: Text(widget.entry.rawMaterialName),
                ),
                SizedBox(height: 12.h),
                if (!bulk)
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    // Only preselect the recorded warehouse when it is in the
                    // loaded lookup list; the field value itself is kept for
                    // submit either way.
                    initialValue:
                        _warehouseId != null &&
                            cubit.storageWarehouses.any(
                              (warehouse) => warehouse.id == _warehouseId,
                            )
                        ? _warehouseId
                        : null,
                    decoration: InputDecoration(
                      labelText: l10n.entryWarehouse,
                      prefixIcon: const Icon(Icons.warehouse_outlined),
                    ),
                    items: [
                      for (final warehouse in cubit.storageWarehouses)
                        DropdownMenuItem(
                          value: warehouse.id,
                          child: Text(
                            warehouse.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: isSubmitting
                        ? null
                        : (value) => setState(() {
                            _warehouseId = value;
                            _error = null;
                          }),
                  ),
                if (bulk) ...[
                  DropdownButtonFormField<LookupOption>(
                    isExpanded: true,
                    initialValue: _storageSilo,
                    decoration: InputDecoration(
                      labelText: l10n.rawReceivingStorageSilo,
                      prefixIcon: const Icon(Icons.storage_outlined),
                      helperText: _storageSilo?.subtitle,
                      suffixIcon: _loadingSilos
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                    ),
                    hint: Text(
                      _loadingSilos
                          ? l10n.commonLoading
                          : cubit.storageSilos.isEmpty
                          ? l10n.commonNoResults
                          : l10n.rawReceivingStorageSiloHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    items: [
                      for (final silo in cubit.storageSilos)
                        DropdownMenuItem(
                          value: silo,
                          child: Text(
                            [silo.label, ?silo.subtitle].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    selectedItemBuilder: (_) => [
                      for (final silo in cubit.storageSilos)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            silo.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged:
                        isSubmitting ||
                            _loadingSilos ||
                            _siloLookupError != null
                        ? null
                        : (value) => setState(() {
                            _storageSilo = value;
                            _error = null;
                          }),
                  ),
                  if (_siloLookupError != null || warehousesUnavailable)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _siloLookupError ?? l10n.rawReceivingNoStorageSilos,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: PernitColors.danger),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: _loadingSilos
                                ? null
                                : _fetchStorageSilos,
                            icon: const Icon(Icons.refresh),
                            label: Text(l10n.commonRetry),
                          ),
                        ),
                      ],
                    ),
                ],
                SizedBox(height: 10.h),
                TextField(
                  controller: _lotController,
                  enabled: !isSubmitting,
                  decoration: InputDecoration(
                    labelText: l10n.entryLotNo,
                    prefixIcon: const Icon(Icons.numbers_outlined),
                  ),
                  onChanged: (_) => setState(() => _error = null),
                ),
                SizedBox(height: 10.h),
                StockDateField(
                  controller: _expiryController,
                  label: l10n.entryExpiryDate,
                  enabled: !isSubmitting,
                ),
                if (_error != null) ...[
                  SizedBox(height: 7.h),
                  Text(
                    _error!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: PernitColors.danger),
                  ),
                ],
                SizedBox(height: 14.h),
                PernitButton(
                  label: l10n.rawReceivingRecordStorage,
                  icon: Icons.warehouse_outlined,
                  isLoading: isSubmitting,
                  onPressed:
                      isSubmitting ||
                          _loadingSilos ||
                          warehousesUnavailable ||
                          _siloLookupError != null
                      ? null
                      : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final expiryText = _expiryController.text.trim();
    final expiryDate = expiryText.isEmpty
        ? null
        : DateTime.tryParse(expiryText);
    final bulk = widget.entry.handlingMode == RawMaterialHandlingMode.bulk;
    final warehouseId = bulk
        ? int.tryParse(_storageSilo?.metadata['warehouseId'] ?? '')
        : _warehouseId;
    if (bulk && warehouseId == null) {
      setState(() => _error = l10n.rawReceivingSiloRequired);
      return;
    }
    if (warehouseId == null || _lotController.text.trim().isEmpty) {
      setState(() => _error = l10n.entryRequiredFields);
      return;
    }
    if (expiryText.isNotEmpty && expiryDate == null) {
      setState(() => _error = l10n.entryInvalidDate);
      return;
    }
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.rawReceivingRecordStorage,
      message: l10n.rawReceivingStorageConfirm,
      cancelLabel: l10n.screenCancelAction,
      confirmLabel: l10n.commonConfirm,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final succeeded = await context
        .read<RawMaterialInventoryCubit>()
        .recordStorage(
          RawMaterialStorageDraft(
            batchId: widget.entry.id,
            warehouseId: warehouseId,
            storageSiloId: _storageSilo?.id,
            supplierLotNo: _lotController.text.trim(),
            expiryDate: expiryDate,
          ),
        );
    if (succeeded && mounted) {
      Navigator.of(context).pop(true);
    } else if (mounted) {
      final state = context.read<RawMaterialInventoryCubit>().state;
      if (state is RawMaterialInventoryError) {
        setState(
          () => _error = FailureMessageLocalizer.messageForFailure(
            l10n,
            state.failure,
          ),
        );
      }
    }
  }

  Future<void> _fetchStorageSilos() async {
    setState(() {
      _storageSilo = null;
      _loadingSilos = true;
      _siloLookupError = null;
    });
    final loaded = await context
        .read<RawMaterialInventoryCubit>()
        .loadStorageSilos(batchId: widget.entry.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _loadingSilos = false;
      if (loaded &&
          _storageSilo == null &&
          widget.entry.storageSiloId != null) {
        for (final silo
            in context.read<RawMaterialInventoryCubit>().storageSilos) {
          if (silo.id == widget.entry.storageSiloId) {
            _storageSilo = silo;
            break;
          }
        }
      }
      if (!loaded) {
        final state = context.read<RawMaterialInventoryCubit>().state;
        _siloLookupError = state is RawMaterialInventoryError
            ? FailureMessageLocalizer.messageForFailure(
                AppLocalizations.of(context)!,
                state.failure,
              )
            : AppLocalizations.of(context)!.failureUnknown;
      }
    });
  }
}

class _ActualWeightSheet extends StatefulWidget {
  final RawMaterialEntry entry;

  const _ActualWeightSheet({required this.entry});

  @override
  State<_ActualWeightSheet> createState() => _ActualWeightSheetState();
}

class _ActualWeightSheetState extends State<_ActualWeightSheet> {
  final _weightController = TextEditingController();
  final _imagePicker = ImagePicker();
  XFile? _scaleImage;
  Uint8List? _scaleImageBytes;
  double? _actualWeight;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Prefill when re-editing an already recorded weight.
    final measured =
        widget.entry.measuredQuantityKg ?? widget.entry.measuredQuantity;
    if (measured != null && measured > 0) {
      _weightController.text = _scaleNumber(measured);
      _actualWeight = measured;
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<RawMaterialInventoryCubit, RawMaterialInventoryState>(
      builder: (context, state) {
        final isSubmitting =
            state is RawMaterialInventoryWorking &&
            state.action == RawMaterialInventoryAction.recordingWeight &&
            state.activeBatchId == widget.entry.id;
        final variance = _actualWeight == null
            ? null
            : _actualWeight! - widget.entry.quantityFromSupplier;

        return Padding(
          padding: EdgeInsets.fromLTRB(
            16.w,
            14.h,
            16.w,
            16.h + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PernitSheetHeader(
                  title: l10n.rawInventoryActualWeight,
                  canClose: !isSubmitting,
                  subtitle: Text(
                    '${widget.entry.rawMaterialName}${l10n.separatorDot}'
                    '${l10n.rawWorkflowBatch(widget.entry.id)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: PernitColors.textMuted,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                _SupplierWeightTile(entry: widget.entry),
                Text(
                  widget.entry.partiallyRejected ? l10n.qcHint : l10n.qcTol,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (widget.entry.partiallyRejected &&
                    variance != null &&
                    variance < 0)
                  Text(
                    '${l10n.qcQty}   ${_scaleNumber(-variance)} ${widget.entry.oneTon == 1 ? l10n.ton : l10n.bulkRawSaleKg}',
                    style: TextStyle(
                      color: PernitColors.amberDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (state is RawMaterialInventoryError &&
                    state.activeBatchId == widget.entry.id)
                  Text(
                    FailureMessageLocalizer.messageForFailure(
                      l10n,
                      state.failure,
                    ),
                    style: TextStyle(color: PernitColors.danger),
                  ),
                SizedBox(height: 10.h),
                TextField(
                  controller: _weightController,
                  enabled: !isSubmitting,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,6}'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _actualWeight = double.tryParse(value.trim());
                      _error = null;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: l10n.rawInventoryActualWeight,
                    prefixIcon: const Icon(Icons.scale_outlined),
                    suffixText: widget.entry.unitName,
                  ),
                ),
                if (variance != null && !widget.entry.partiallyRejected) ...[
                  SizedBox(height: 6.h),
                  Text(
                    l10n.rawInventoryVariance(
                      '${variance >= 0 ? '+' : ''}'
                      '${variance.toStringAsFixed(3)} '
                      '${widget.entry.unitName ?? ''}',
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: variance.abs() > 0
                          ? PernitColors.warning
                          : PernitColors.textMuted,
                    ),
                  ),
                ],
                SizedBox(height: 10.h),
                _ScaleImagePicker(
                  image: _scaleImage,
                  bytes: _scaleImageBytes,
                  enabled: !isSubmitting,
                  onPick: _chooseImageSource,
                ),
                if (_error != null) ...[
                  SizedBox(height: 7.h),
                  Text(
                    _error!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: PernitColors.danger),
                  ),
                ],
                SizedBox(height: 14.h),
                PernitButton(
                  label: l10n.rawInventoryEnterStock,
                  icon: Icons.inventory_2_outlined,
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

  Future<void> _chooseImageSource() async {
    final l10n = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.rawInventoryTakePhoto),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.rawInventoryChoosePhoto),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) {
      return;
    }
    final image = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );
    if (image == null || !mounted) {
      return;
    }
    final bytes = await image.readAsBytes();
    if (!mounted) {
      return;
    }
    setState(() {
      _scaleImage = image;
      _scaleImageBytes = bytes;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final actualWeight = double.tryParse(_weightController.text.trim());
    if (actualWeight == null || actualWeight <= 0) {
      setState(() => _error = l10n.rawInventoryWeightRequired);
      return;
    }
    if (!widget.entry.acceptsWeight(actualWeight)) {
      setState(
        () =>
            _error = widget.entry.partiallyRejected ? l10n.qcAbove : l10n.qcTol,
      );
      return;
    }
    if (_scaleImage == null) {
      setState(() => _error = l10n.rawInventoryImageRequired);
      return;
    }
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.rawInventoryActualWeight,
      message: [
        l10n.rawInventoryConfirm,
        '${l10n.qcActual}  ${_scaleNumber(actualWeight)} ${widget.entry.oneTon == 1 ? l10n.ton : l10n.bulkRawSaleKg}',
        if (widget.entry.partiallyRejected)
          '${l10n.qcQty}  ${_scaleNumber(widget.entry.quantityFromSupplier - actualWeight)} ${widget.entry.oneTon == 1 ? l10n.ton : l10n.bulkRawSaleKg}',
      ].join('\n'),
      cancelLabel: l10n.screenCancelAction,
      confirmLabel: l10n.commonConfirm,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final succeeded = await context
        .read<RawMaterialInventoryCubit>()
        .recordActualWeight(
          batchId: widget.entry.id,
          measuredQuantity: actualWeight,
          measuredImagePath: _scaleImage!.path,
        );
    if (succeeded && mounted) {
      Navigator.of(context).pop(true);
    }
  }
}

class _SupplierWeightTile extends StatelessWidget {
  final RawMaterialEntry entry;

  const _SupplierWeightTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: PernitColors.background,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Expanded(child: Text(l10n.rawWorkflowSupplierWeight)),
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Text(
              '${entry.quantityFromSupplier} ${entry.unitName ?? ''}',
            ),
          ),
        ],
      ),
    );
  }
}

class _ScaleImagePicker extends StatelessWidget {
  final XFile? image;
  final Uint8List? bytes;
  final bool enabled;
  final VoidCallback onPick;

  const _ScaleImagePicker({
    required this.image,
    required this.bytes,
    required this.enabled,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (bytes != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tapping the photo opens it nicely full-screen in the sheet.
          InkWell(
            onTap: enabled
                ? () => _openScaleImageViewerSheet(
                    context,
                    bytes: bytes!,
                    subtitle: image?.name,
                    onEdit: onPick,
                  )
                : null,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 190.h,
              decoration: BoxDecoration(
                color: PernitColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: PernitColors.success),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.memory(
                bytes!,
                cacheWidth:
                    (MediaQuery.sizeOf(context).width *
                            MediaQuery.devicePixelRatioOf(context))
                        .ceil(),
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Center(
                  child: Text(
                    l10n.bulkRawSalePhotoError,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          // Simple line under the photo, per the system design, to edit it.
          const Divider(height: 1, color: PernitColors.borderMuted),
          InkWell(
            onTap: enabled ? onPick : null,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Row(
                children: [
                  const Icon(Icons.edit_outlined, size: 18),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      image?.name ?? l10n.rawInventoryScaleImage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: PernitColors.textMuted,
                      ),
                    ),
                  ),
                  Text(
                    l10n.bulkRawSaleChangePhoto,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: PernitColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return InkWell(
      onTap: enabled ? onPick : null,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: PernitColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: image == null ? PernitColors.warning : PernitColors.success,
          ),
        ),
        child: Row(
          children: [
            if (bytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.memory(
                  bytes!,
                  width: 52.r,
                  height: 52.r,
                  cacheWidth: (52.r * MediaQuery.devicePixelRatioOf(context))
                      .ceil(),
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                width: 52.r,
                height: 52.r,
                decoration: BoxDecoration(
                  color: PernitColors.background,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: const Icon(Icons.add_a_photo_outlined),
              ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.rawInventoryScaleImage),
                  Text(
                    image?.name ?? l10n.rawInventoryScaleImageHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: PernitColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

/// Opens a picked scale photo full-screen inside a bottom sheet so it can be
/// inspected properly (zoom/pan), with a simple edit row underneath it.
Future<void> _openScaleImageViewerSheet(
  BuildContext context, {
  required Uint8List bytes,
  String? title,
  String? subtitle,
  VoidCallback? onEdit,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => _ScaleImageViewerSheet(
      title: title ?? l10n.rawInventoryScaleImage,
      subtitle: subtitle == null ? null : Text(subtitle),
      imageBytes: bytes,
      onEdit: onEdit,
    ),
  );
}

class _ScaleImageViewerSheet extends StatelessWidget {
  final String title;
  final Widget? subtitle;
  final Uint8List? imageBytes;
  final String? imageUrl;
  final VoidCallback? onEdit;

  const _ScaleImageViewerSheet({
    required this.title,
    this.subtitle,
    this.imageBytes,
    this.imageUrl,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final subtitleWidget = subtitle;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        14.h,
        16.w,
        16.h + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PernitSheetHeader(title: title, subtitle: subtitleWidget),
            SizedBox(height: 12.h),
            Container(
              height: 320.h,
              decoration: BoxDecoration(
                color: PernitColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: PernitColors.borderMuted),
              ),
              clipBehavior: Clip.antiAlias,
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4,
                child: Center(
                  child: imageBytes != null
                      ? Image.memory(
                          imageBytes!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => _imageError(context),
                        )
                      : Image.network(
                          imageUrl ?? '',
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (_, _, _) => _imageError(context),
                        ),
                ),
              ),
            ),
            if (onEdit != null) ...[
              SizedBox(height: 12.h),
              const Divider(height: 1, color: PernitColors.borderMuted),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.commonEdit),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).pop();
                  onEdit!();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _imageError(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.broken_image_outlined),
          SizedBox(height: 8.h),
          Text(l10n.bulkRawSalePhotoError, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _InventoryEmptyState extends StatelessWidget {
  final String message;

  const _InventoryEmptyState({required this.message});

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

String _stockItemLabel(RawMaterialStockItem item) {
  return '${item.rawMaterialName} - ${item.warehouseName}';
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

class _StorageSilosTab extends StatefulWidget {
  const _StorageSilosTab();
  @override
  State<_StorageSilosTab> createState() => _StorageSilosTabState();
}

class _StorageSilosTabState extends State<_StorageSilosTab> {
  late Future<ApiResult<List<LookupOption>>> result;
  @override
  void initState() {
    super.initState();
    result = context.read<RawMaterialInventoryCubit>().fetchSiloBalances();
  }

  Future<void> refresh() async {
    setState(() {
      result = context.read<RawMaterialInventoryCubit>().fetchSiloBalances();
    });
    await result;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return FutureBuilder(
      future: result,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final response = snapshot.data;
        if (response is! ApiSuccess<List<LookupOption>>) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (response is ApiFailure<List<LookupOption>>)
                  Text(
                    FailureMessageLocalizer.messageForFailure(
                      l,
                      response.failure,
                    ),
                  ),
                TextButton.icon(
                  onPressed: refresh,
                  icon: const Icon(Icons.refresh),
                  label: Text(l.commonRetry),
                ),
              ],
            ),
          );
        }
        final list = response.data;
        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(14),
            itemCount: list.isEmpty ? 1 : list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) => list.isEmpty
                ? Center(child: Text(l.rawSilosEmpty))
                : RawSiloCard(item: list[index], onSaved: refresh),
          ),
        );
      },
    );
  }
}

class RawSiloCard extends StatelessWidget {
  final LookupOption item;
  final Future<void> Function()? onSaved;
  const RawSiloCard({super.key, required this.item, this.onSaved});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final available = double.tryParse(item.availableQuantity ?? '');
    final layers = item.layers;
    return Material(
      color: PernitColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onSaved != null &&
                    hasPermission('erpsystem.change_inventoryrawmaterial'))
                  TextButton.icon(
                    onPressed: () async {
                      if (await editPlanOrStorage(context, item.id) &&
                          context.mounted) {
                        await onSaved!();
                      }
                    },
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(l.screenEditAction),
                  ),
              ],
            ),
            if (item.subtitle != null) Text(item.subtitle!),
            const SizedBox(height: 8),
            SiloVisual.storage(
              material: layers.isEmpty ? '—' : layers.first.material,
              stockKg: double.tryParse(item.metadata['physical'] ?? ''),
              capacityKg: double.tryParse(item.metadata['capacity'] ?? ''),
              layersData: [
                for (final row in layers)
                  SiloStockLayer(
                    id: row.id,
                    silo: item.id,
                    sourceType: 'receipt',
                    receiptBatchCode: row.batch,
                    receivedQuantityKg: row.kg,
                    availableQuantityKg: row.kg,

                    isLegacy: false,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(l.prodAvailable)),
                Text(
                  available == null
                      ? '—'
                      : '${formatSiloTons(available)} ${l.ton}',
                  style: TextStyle(
                    color: PernitColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (layers.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(l.siloStockLayers),
                children: [
                  for (final layer in layers)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${layer.batch ?? ''} #${layer.id}',
                        textDirection: ui.TextDirection.ltr,
                      ),
                      subtitle: Text(
                        [
                          if (layer.isExpired)
                            l.productionExpired
                          else if (!layer.eligible)
                            l.rawLayerBlocked,
                          if (layer.expiry != null)
                            '${l.entryExpiryDate} ${layer.expiry}',
                        ].join(' • '),
                        style: TextStyle(
                          color: layer.eligible ? null : PernitColors.danger,
                        ),
                      ),
                      trailing: Text('${formatSiloTons(layer.kg)} ${l.ton}'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

String _scaleNumber(double v) =>
    v.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');

List<RawMaterialStockItem> _visibleStock(
  RawMaterialInventoryState state,
  String searchQuery,
  Set<int> selectedWarehouses,
  Set<String> selectedSuppliers,
) {
  final query = searchQuery.trim().toLowerCase();
  final allowedMaterialIdsBySupplier = selectedSuppliers.isEmpty
      ? null
      : {
          for (final e in state.entries)
            if (selectedSuppliers.contains((e.supplierName ?? '').trim()))
              e.rawMaterialId,
        };

  return state.stockItems.where((item) {
    if (query.isNotEmpty) {
      final matchesName = item.rawMaterialName.toLowerCase().contains(query);
      final matchesWarehouse = item.warehouseName.toLowerCase().contains(query);
      if (!matchesName && !matchesWarehouse) return false;
    }
    if (allowedMaterialIdsBySupplier != null &&
        !allowedMaterialIdsBySupplier.contains(item.rawMaterialId)) {
      return false;
    }
    if (selectedWarehouses.isNotEmpty &&
        !selectedWarehouses.contains(item.warehouseId)) {
      return false;
    }
    return true;
  }).toList();
}
