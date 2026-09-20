import 'dart:ui' as ui;

import 'package:flutter/material.dart';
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
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_bottom_segmented_bar.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../domain/entities/inventory_workflow.dart';
import '../../domain/entities/raw_material_entry_lookup.dart';
import '../bloc/product_inventory_cubit.dart';
import '../bloc/product_inventory_state.dart';
import '../widgets/inventory_pdf_fab.dart';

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
            _ProductInventoryHeader(state: state),
            Expanded(
              child: Stack(
                children: [
                  RefreshIndicator(
                    onRefresh: cubit.load,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child:
                          state is ProductInventoryLoading &&
                              state.productStock.isEmpty
                          ? const _ProductInventoryLoadingList()
                          : switch (_selectedTab) {
                              0 => _ProductStockTab(state: state),
                              1 => _ProductReceiveTab(
                                state: state,
                                cubit: cubit,
                              ),
                              _ => _ProductManualMovementTab(
                                state: state,
                                cubit: cubit,
                              ),
                            },
                    ),
                  ),
                  if (_selectedTab == 0)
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
            _ProductBottomBar(
              selectedIndex: _selectedTab,
              onSelected: (index) => setState(() => _selectedTab = index),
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
    final rows = state.productStock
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
        isRtl: true,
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
          icon: Icons.swap_horiz_rounded,
          label: l10n.productInventoryManualMovementTab,
        ),
      ],
    );
  }
}

class _ProductInventoryHeader extends StatelessWidget {
  final ProductInventoryState state;

  const _ProductInventoryHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final loadedStr = state.lastLoadedAt != null
        ? DateFormat('HH:mm').format(state.lastLoadedAt!)
        : null;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.stockWasTruncated)
            Text(
              l10n.inventoryTruncatedWarning(state.stockTotalCount),
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: PernitColors.warning),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.rawInventoryProductCount(state.stockTotalCount),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
              ),
              if (loadedStr != null)
                Text(
                  '${l10n.inventoryLastLoaded}: $loadedStr',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: PernitColors.textSubtle,
                  ),
                ),
            ],
          ),
        ],
      ),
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

  const _ProductStockTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (state.productStock.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [_ProductEmptyState(message: l10n.rawInventoryProductEmpty)],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 76.h),
      itemBuilder: (context, index) {
        return _ProductStockCard(item: state.productStock[index]);
      },
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemCount: state.productStock.length,
    );
  }
}

class _ProductStockCard extends StatelessWidget {
  final ProductStockItem item;

  const _ProductStockCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: () => _openProductMovementHistorySheet(context, item),
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.all(11.r),
        decoration: BoxDecoration(
          color: PernitColors.surface,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: PernitColors.borderMuted),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.inventory_outlined,
                  color: PernitColors.primary,
                ),
                SizedBox(width: 9.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.productName),
                      Text(
                        item.warehouseName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: PernitColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Text(
                    '${item.availableQuantity.toStringAsFixed(3)} ${item.unitName ?? ''}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PernitColors.success,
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
                _DetailChip(
                  label:
                      '${l10n.inventoryTotal}: ${item.quantity.toStringAsFixed(3)}',
                ),
                _DetailChip(
                  label:
                      '${l10n.inventoryAvailable}: ${item.availableQuantity.toStringAsFixed(3)}',
                  color: PernitColors.success,
                ),
                _DetailChip(
                  label:
                      '${l10n.inventoryReserved}: ${item.reservedQuantity.toStringAsFixed(3)}',
                  color: PernitColors.warning,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductReceiveTab extends StatelessWidget {
  final ProductInventoryState state;
  final ProductInventoryCubit cubit;

  const _ProductReceiveTab({required this.state, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (state.receiveCandidates.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [_ProductEmptyState(message: l10n.productReceiveEmpty)],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        if (index == state.receiveCandidates.length) {
          return Center(
            child: PernitButton(
              label: l10n.rawWorkflowLoadMore,
              icon: Icons.expand_more_rounded,
              fullWidth: false,
              onPressed: cubit.loadMoreReceiveCandidates,
            ),
          );
        }
        final candidate = state.receiveCandidates[index];
        final isLoading =
            state is ProductInventoryWorking &&
            state.action == ProductInventoryAction.loadingReceiveDetail &&
            state.activeReceiveCandidateId == candidate.qualityCheckId;
        return _ProductionReceiveCandidateCard(
          candidate: candidate,
          isLoading: isLoading,
          onAction: () => _openProductionReceiveSheet(context, candidate),
        );
      },
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemCount:
          state.receiveCandidates.length + (state.receiveHasNextPage ? 1 : 0),
    );
  }
}

class _ProductionReceiveCandidateCard extends StatelessWidget {
  final ProductionStockReceiveCandidate candidate;
  final bool isLoading;
  final VoidCallback onAction;

  const _ProductionReceiveCandidateCard({
    required this.candidate,
    required this.isLoading,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final createdAt = candidate.createdAt == null
        ? null
        : DateFormat('yyyy-MM-dd HH:mm').format(candidate.createdAt!);
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                color: PernitColors.primary,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Text(
                    candidate.productionOrderCode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              PernitStatusBadge(
                label: _qualityStatusLabel(l10n, candidate.status),
                tone: PernitStatusBadgeTone.success,
              ),
            ],
          ),
          if (createdAt != null) ...[
            SizedBox(height: 6.h),
            Text(
              createdAt,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: PernitColors.textMuted),
            ),
          ],
          SizedBox(height: 10.h),
          PernitButton(
            label: l10n.productReceiveAction,
            icon: Icons.input_rounded,
            isLoading: isLoading,
            onPressed: isLoading ? null : onAction,
          ),
        ],
      ),
    );
  }
}

Future<void> _openProductionReceiveSheet(
  BuildContext context,
  ProductionStockReceiveCandidate candidate,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: context.read<ProductInventoryCubit>(),
      child: _ProductionReceiveSheet(candidate: candidate),
    ),
  );
}

class _ProductionReceiveSheet extends StatefulWidget {
  final ProductionStockReceiveCandidate candidate;

  const _ProductionReceiveSheet({required this.candidate});

  @override
  State<_ProductionReceiveSheet> createState() =>
      _ProductionReceiveSheetState();
}

class _ProductionReceiveSheetState extends State<_ProductionReceiveSheet> {
  int? _warehouseId;
  String? _error;

  @override
  void initState() {
    super.initState();
    context.read<ProductInventoryCubit>().loadReceiveDetail(widget.candidate);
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
      child: BlocBuilder<ProductInventoryCubit, ProductInventoryState>(
        builder: (context, state) {
          final detail =
              state.activeReceiveDetail?.qualityCheckId ==
                  widget.candidate.qualityCheckId
              ? state.activeReceiveDetail
              : null;
          final isLoading =
              state is ProductInventoryWorking &&
              state.action == ProductInventoryAction.loadingReceiveDetail &&
              state.activeReceiveCandidateId == widget.candidate.qualityCheckId;
          final isSubmitting =
              state is ProductInventoryWorking &&
              state.action == ProductInventoryAction.receivingProduction &&
              state.activeReceiveCandidateId == widget.candidate.qualityCheckId;
          _warehouseId ??= detail?.warehouseId;

          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PernitSheetHeader(
                  title: l10n.productInventoryReceiveTab,
                  canClose: !isSubmitting,
                ),
                if (isLoading || detail == null)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 18.h),
                    child: Column(
                      children: [
                        const CircularProgressIndicator(),
                        SizedBox(height: 10.h),
                        Text(l10n.productReceiveDetailLoading),
                      ],
                    ),
                  )
                else ...[
                  _ReceiveDetailSummary(detail: detail),
                  SizedBox(height: 10.h),
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    initialValue: _validDropdownValue(
                      _warehouseId,
                      state.warehouses.map((item) => item.id),
                    ),
                    items: [
                      for (final warehouse in _uniqueLookupOptions(
                        state.warehouses,
                      ))
                        DropdownMenuItem(
                          value: warehouse.id,
                          child: Text(
                            warehouse.label,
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
                    decoration: InputDecoration(
                      labelText: l10n.rawWorkflowWarehouse,
                      prefixIcon: const Icon(Icons.warehouse_outlined),
                    ),
                  ),
                  if (_error != null) ...[
                    SizedBox(height: 6.h),
                    Text(
                      _error!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: PernitColors.danger,
                      ),
                    ),
                  ],
                  SizedBox(height: 12.h),
                  PernitButton(
                    label: l10n.productReceiveAction,
                    icon: Icons.input_rounded,
                    isLoading: isSubmitting,
                    onPressed: isSubmitting ? null : () => _submit(detail),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _submit(ProductionStockReceiveDetail detail) async {
    final l10n = AppLocalizations.of(context)!;
    if (detail.remainingQuantity <= 0) {
      setState(() => _error = l10n.productReceiveAlreadyDone);
      return;
    }
    final warehouseId = _warehouseId;
    if (warehouseId == null || warehouseId <= 0) {
      setState(() => _error = l10n.productReceiveWarehouseMissing);
      return;
    }
    final quantityText = detail.remainingQuantity.toStringAsFixed(3);
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.productInventoryReceiveTab,
      message: l10n.productReceiveConfirm(quantityText),
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonConfirm,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final ok = await context
        .read<ProductInventoryCubit>()
        .receiveProductionFinishedGoods(
          ProductionFinishedGoodsReceiveDraft(
            productionOrderId: detail.productionOrderId,
            acceptedQuantity: detail.remainingQuantity,
            warehouseId: warehouseId,
          ),
        );
    if (ok && mounted) {
      Navigator.of(context).pop();
      PernitFeedback.success(context, l10n.productReceiveSuccess);
    }
  }
}

class _ReceiveDetailSummary extends StatelessWidget {
  final ProductionStockReceiveDetail detail;

  const _ReceiveDetailSummary({required this.detail});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: PernitColors.background,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Text(
              detail.productionOrderCode,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          SizedBox(height: 4.h),
          Text(detail.productName),
          SizedBox(height: 6.h),
          _DetailChip(
            label: l10n.productReceiveRemaining(
              detail.remainingQuantity.toStringAsFixed(3),
            ),
            color: PernitColors.success,
          ),
          if (detail.warehouseName != null) ...[
            SizedBox(height: 6.h),
            _DetailChip(
              label: '${l10n.rawWorkflowWarehouse}: ${detail.warehouseName}',
            ),
          ],
        ],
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
            borderRadius: BorderRadius.circular(8.r),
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
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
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
        borderRadius: BorderRadius.circular(8.r),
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
                _DetailChip(label: '${l10n.inventoryMovementTime}: $createdAt'),
              _DetailChip(
                label:
                    '${l10n.inventoryMovementUser}: ${movement.userName ?? '-'}',
              ),
              _DetailChip(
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

class _DetailChip extends StatelessWidget {
  final String label;
  final Color? color;

  const _DetailChip({required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: (color ?? PernitColors.textSubtle).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 9.sp,
          color: color ?? PernitColors.textSubtle,
        ),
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
        borderRadius: BorderRadius.circular(8.r),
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

String _qualityStatusLabel(AppLocalizations l10n, String status) {
  return switch (status) {
    'accepted' => l10n.prodQualityStatusAccepted,
    'release' => l10n.prodQualityStatusRelease,
    'rejected' => l10n.prodQualityStatusRejected,
    'quarantine' => l10n.prodQualityStatusQuarantine,
    'partial_rejected' => l10n.qualityDecisionPartial,
    'accepted_with_follow_up' => l10n.qualityDecisionFollowUp,
    _ => l10n.prodQualityStatusAccepted,
  };
}

List<LookupOption> _uniqueLookupOptions(List<LookupOption> items) {
  final seen = <int>{};
  final unique = <LookupOption>[];
  for (final item in items) {
    if (seen.add(item.id)) {
      unique.add(item);
    }
  }
  return unique;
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
