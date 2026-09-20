import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../domain/entities/production_silo.dart';
import '../bloc/production_silo_detail_cubit.dart';
import '../bloc/production_silo_detail_state.dart';
import 'widgets/silo_movements_widget.dart';
import 'widgets/silo_adjust_stock_dialog.dart';
import 'widgets/silo_return_dialog.dart';
import 'widgets/silo_stock_layers_widget.dart';
import 'widgets/silo_transfer_dialog.dart';

class ProductionSiloDetailScreen extends StatefulWidget {
  final int siloId;

  const ProductionSiloDetailScreen({super.key, required this.siloId});

  @override
  State<ProductionSiloDetailScreen> createState() =>
      _ProductionSiloDetailScreenState();
}

class _ProductionSiloDetailScreenState
    extends State<ProductionSiloDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<ProductionSiloDetailCubit>()..load(widget.siloId),
      child: _DetailView(siloId: widget.siloId),
    );
  }
}

class _DetailView extends StatefulWidget {
  final int siloId;

  const _DetailView({required this.siloId});

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ProductionSiloDetailCubit, ProductionSiloDetailState>(
      listener: (context, state) {
        if (state is ProductionSiloDetailFailure) {
          PernitFeedback.error(
            context,
            FailureMessageLocalizer.messageForFailure(l10n, state.failure),
          );
        } else if (state is ProductionSiloDetailLoaded && state.failure != null) {
          PernitFeedback.error(
            context,
            FailureMessageLocalizer.messageForFailure(l10n, state.failure!),
          );
        }
      },
      builder: (context, state) {
        return switch (state) {
          ProductionSiloDetailInitial() ||
          ProductionSiloDetailLoading() =>
            Scaffold(
              appBar: AppBar(title: Text(l10n.silosTitle)),
              body: const Center(child: CircularProgressIndicator()),
            ),
          ProductionSiloDetailFailure(:final failure) =>
            Scaffold(
              appBar: AppBar(title: Text(l10n.silosTitle)),
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      FailureMessageLocalizer.messageForFailure(l10n, failure),
                    ),
                    const SizedBox(height: 16),
                    PernitButton(
                      label: l10n.commonRetry,
                      fullWidth: false,
                      onPressed: () =>
                          context.read<ProductionSiloDetailCubit>().load(
                            widget.siloId,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ProductionSiloDetailLoaded(
            :final silo,
            :final layers,
            :final movements,
            :final layersHasMore,
            :final movementsHasMore,
            :final layersLoading,
            :final movementsLoading,
            :final submitting,
          ) =>
            _buildLoaded(context, l10n, silo, layers, movements,
                layersHasMore, movementsHasMore, layersLoading,
                movementsLoading, submitting),
        };
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    AppLocalizations l10n,
    ProductionSilo silo,
    List<SiloStockLayer> layers,
    List<SiloMovement> movements,
    bool layersHasMore,
    bool movementsHasMore,
    bool layersLoading,
    bool movementsLoading,
    bool submitting,
  ) {
    final cubit = context.read<ProductionSiloDetailCubit>();
    return Scaffold(
      appBar: AppBar(
        title: Text(silo.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.siloOverview),
            Tab(text: l10n.siloStockLayers),
            Tab(text: l10n.siloMovements),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OverviewTab(
            silo: silo,
            submitting: submitting,
            onTransfer: () => _onTransfer(context, cubit, silo.id, submitting),
            onReturn: () => _onReturn(context, cubit, silo.id, submitting),
            onAdjust: () => _onAdjustStock(context, cubit, silo.id,
                silo.totalQuantityKg ?? 0, submitting),
          ),
          SiloStockLayersWidget(
            layers: layers,
            hasMore: layersHasMore,
            loading: layersLoading,
            onLoadMore: () => cubit.loadMoreLayers(silo.id),
          ),
          SiloMovementsWidget(
            movements: movements,
            hasMore: movementsHasMore,
            loading: movementsLoading,
            onLoadMore: () => cubit.loadMoreMovements(silo.id),
          ),
        ],
      ),
    );
  }

  Future<void> _onTransfer(
    BuildContext context,
    ProductionSiloDetailCubit cubit,
    int siloId,
    bool submitting,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final s = cubit.state;
    final qtyKg = s is ProductionSiloDetailLoaded
        ? s.silo.totalQuantityKg ?? 0
        : 0.0;
    final result = await showSiloTransferDialog(
      context,
      siloId: siloId,
      currentQuantityKg: qtyKg,
      searchSilos: (q) => cubit.searchSilos(q),
      submitting: submitting,
    );
    if (result == null || !context.mounted) return;
    final failure = await cubit.transfer(siloId, result);
    if (failure == null && context.mounted) {
      PernitFeedback.success(context, l10n.productionActionSuccess);
    }
  }

  Future<void> _onReturn(
    BuildContext context,
    ProductionSiloDetailCubit cubit,
    int siloId,
    bool submitting,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final s = cubit.state;
    final qtyKg = s is ProductionSiloDetailLoaded
        ? s.silo.totalQuantityKg ?? 0
        : 0.0;
    final result = await showSiloReturnDialog(
      context,
      siloId: siloId,
      currentQuantityKg: qtyKg,
      searchWarehouses: (q) => cubit.searchWarehouses(q),
      submitting: submitting,
    );
    if (result == null || !context.mounted) return;
    final failure = await cubit.returnToWarehouse(siloId, result);
    if (failure == null && context.mounted) {
      PernitFeedback.success(context, l10n.productionActionSuccess);
    }
  }

  Future<void> _onAdjustStock(
    BuildContext context,
    ProductionSiloDetailCubit cubit,
    int siloId,
    double currentQuantityKg,
    bool submitting,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showSiloAdjustStockDialog(
      context,
      currentQuantityKg: currentQuantityKg,
      submitting: submitting,
    );
    if (result == null || !context.mounted) return;
    final failure = await cubit.adjustStock(siloId, result);
    if (failure == null && context.mounted) {
      PernitFeedback.success(context, l10n.productionActionSuccess);
    }
  }
}

class _OverviewTab extends StatelessWidget {
  final ProductionSilo silo;
  final bool submitting;
  final VoidCallback onTransfer;
  final VoidCallback onReturn;
  final VoidCallback onAdjust;

  const _OverviewTab({
    required this.silo,
    required this.submitting,
    required this.onTransfer,
    required this.onReturn,
    required this.onAdjust,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        _InfoRow(label: l10n.siloCode, value: silo.code),
        _InfoRow(label: l10n.siloName, value: silo.name),
        _InfoRow(
          label: l10n.siloQuantity,
          value: '${silo.totalQuantityTon?.toStringAsFixed(2) ?? '0'} ${l10n.ton}',
        ),
        _InfoRow(
          label: l10n.siloQuantityKg,
          value: '${silo.totalQuantityKg?.toStringAsFixed(2) ?? '0'} kg',
        ),
        _InfoRow(label: l10n.siloProductionLineId, value: silo.productionLine.toString()),
        _InfoRow(label: l10n.siloWarehouseId, value: silo.productionWipWarehouse.toString()),
        SizedBox(height: 24.h),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: submitting ? null : onTransfer,
                icon: const Icon(Icons.swap_horiz_rounded),
                label: Text(l10n.productionTransferSilo),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: submitting ? null : onReturn,
                icon: const Icon(Icons.warehouse_rounded),
                label: Text(l10n.commonReturn),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: submitting ? null : onAdjust,
            icon: const Icon(Icons.tune_rounded),
            label: Text(l10n.productionAdjustStock),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140.w,
            child: Text(
              label,
              style: const TextStyle(
                color: PernitColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
