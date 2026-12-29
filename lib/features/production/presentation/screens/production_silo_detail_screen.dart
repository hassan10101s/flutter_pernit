import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/permissions.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../domain/entities/production_silo.dart';
import '../bloc/production_silo_detail_cubit.dart';
import '../bloc/production_silo_cubit.dart';
import '../bloc/production_silo_detail_state.dart';
import '../production_workflow_presentation.dart';
import 'production_silo_form_screen.dart';
import 'widgets/silo_action_buttons.dart';
import 'widgets/silo_movements_widget.dart';
import 'widgets/silo_return_dialog.dart';
import 'widgets/silo_stock_layers_widget.dart';
import 'widgets/silo_transfer_dialog.dart';
import 'widgets/silo_visual.dart';

class ProductionSiloDetailScreen extends StatefulWidget {
  final int siloId;

  final bool showHistory;
  final bool showWithdraw;

  const ProductionSiloDetailScreen({
    super.key,
    required this.siloId,
    this.showHistory = false,
    this.showWithdraw = false,
  });

  @override
  State<ProductionSiloDetailScreen> createState() =>
      _ProductionSiloDetailScreenState();
}

class _ProductionSiloDetailScreenState
    extends State<ProductionSiloDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductionSiloDetailCubit>()..load(widget.siloId),
      child: _DetailView(
        siloId: widget.siloId,
        showHistory: widget.showHistory,
        showWithdraw: widget.showWithdraw,
      ),
    );
  }
}

class _DetailView extends StatefulWidget {
  final int siloId;

  final bool showHistory;
  final bool showWithdraw;

  const _DetailView({
    required this.siloId,
    required this.showHistory,
    required this.showWithdraw,
  });

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView>
    with SingleTickerProviderStateMixin {
  bool _openingLoad = false;
  late final TabController _tabController;
  late bool _showWithdraw;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.showHistory ? 2 : 0,
    );
    _showWithdraw = widget.showWithdraw;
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
        } else if (state is ProductionSiloDetailLoaded &&
            state.failure != null) {
          PernitFeedback.error(
            context,
            FailureMessageLocalizer.messageForFailure(l10n, state.failure!),
          );
        }
      },
      builder: (context, state) {
        return switch (state) {
          ProductionSiloDetailInitial() ||
          ProductionSiloDetailLoading() => Scaffold(
            appBar: AppBar(title: Text(l10n.silosTitle)),
            body: const Center(child: CircularProgressIndicator()),
          ),
          ProductionSiloDetailFailure(:final failure) => Scaffold(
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
                    onPressed: () => context
                        .read<ProductionSiloDetailCubit>()
                        .load(widget.siloId),
                  ),
                ],
              ),
            ),
          ),
          final ProductionSiloDetailLoaded loaded => _buildLoaded(
            context,
            l10n,
            loaded,
          ),
        };
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    AppLocalizations l10n,
    ProductionSiloDetailLoaded state,
  ) {
    final silo = state.silo;
    final cubit = context.read<ProductionSiloDetailCubit>();
    final canViewOrder = hasSiloPermission(Permissions.viewProductionOrder);
    final canFill = hasSiloPermission(Permissions.fillProductionSilo);
    final canConsume =
        silo.availableForProductionKg > 0 &&
        canViewOrder &&
        hasSiloPermission(Permissions.consumeProductionSilo);
    final canTransfer = hasSiloPermission(Permissions.transferProductionSilo);
    final canReturn = hasSiloPermission(Permissions.returnProductionSilo);
    final canWithdraw =
        !state.submitting &&
        (silo.totalQuantityKg ?? 0) > 0 &&
        (canConsume || canTransfer || canReturn);

    Future<void> openOrders(SiloOrderAction action) async {
      await openSiloOrderPicker(context, silo, action);
      if (context.mounted) await cubit.load(silo.id);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(silo.name),
        actions: [
          if (hasSiloPermission("erpsystem.change_productionsilo"))
            IconButton(
              tooltip: l10n.siloEdit,
              onPressed: state.submitting
                  ? null
                  : () async {
                      final updated = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (_) => sl<ProductionSiloCubit>(),
                            child: ProductionSiloFormScreen(silo: silo),
                          ),
                        ),
                      );
                      if (updated == true && context.mounted) {
                        cubit.load(silo.id);
                      }
                    },
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: l10n.commonRetry,
            onPressed: state.submitting ? null : () => cubit.load(silo.id),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.siloOverview),
            Tab(text: l10n.siloStockLayers),
            Tab(text: l10n.siloHistory),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OverviewTab(
            silo: silo,
            actions: SiloActionButtons(
              onFill: state.submitting || !canFill || _openingLoad
                  ? null
                  : () async {
                      if (_openingLoad) return;
                      setState(() => _openingLoad = true);
                      try {
                        final loaded = await openStandaloneSiloLoad(
                          context,
                          silo,
                        );
                        if (loaded && context.mounted) {
                          await cubit.load(silo.id);
                        }
                      } finally {
                        if (mounted) setState(() => _openingLoad = false);
                      }
                    },
              onWithdraw: canWithdraw
                  ? () => setState(() => _showWithdraw = !_showWithdraw)
                  : null,
              onHistory: () => _tabController.animateTo(2),
            ),
            withdrawalOptions: [
              if (_showWithdraw && canWithdraw) ...[
                if (canConsume)
                  OutlinedButton.icon(
                    onPressed: () => openOrders(SiloOrderAction.consume),
                    icon: const Icon(Icons.factory_outlined),
                    label: Text(l10n.productionConsumptionAction),
                  ),
                if (canTransfer)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _onTransfer(context, cubit, silo.id, state.submitting),
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: Text(l10n.productionTransferSilo),
                  ),
                if (canReturn)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _onReturn(context, cubit, silo.id, state.submitting),
                    icon: const Icon(Icons.warehouse_outlined),
                    label: Text(l10n.siloReturnWarehouse),
                  ),
              ],
            ],
          ),
          SiloStockLayersWidget(layers: state.layers),
          if (state.historyFailure case final failure?)
            PernitErrorView(
              message: FailureMessageLocalizer.messageForFailure(l10n, failure),
              actionLabel: l10n.commonRetry,
              onRetry: () => cubit.load(silo.id),
            )
          else
            SiloMovementsWidget(movements: state.movements),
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
      inputUnit: s is ProductionSiloDetailLoaded ? s.silo.inputUnit : "ton",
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
      inputUnit: s is ProductionSiloDetailLoaded ? s.silo.inputUnit : "ton",
      searchWarehouses: (q) => cubit.searchWarehouses(q),
      submitting: submitting,
    );
    if (result == null || !context.mounted) return;
    final failure = await cubit.returnToWarehouse(siloId, result);
    if (failure == null && context.mounted) {
      PernitFeedback.success(context, l10n.productionActionSuccess);
    }
  }
}

class _OverviewTab extends StatelessWidget {
  final ProductionSilo silo;
  final Widget actions;
  final List<Widget> withdrawalOptions;

  const _OverviewTab({
    required this.silo,
    required this.actions,
    required this.withdrawalOptions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        SiloVisual(silo: silo),
        const SizedBox(height: 12),
        actions,
        if (withdrawalOptions.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...withdrawalOptions,
        ],
        const SizedBox(height: 16),
        _InfoRow(label: l10n.siloCode, value: silo.code),
        _InfoRow(
          label: l10n.siloProductionLineId,
          value: [
            silo.productionLineName ?? silo.productionLine.toString(),
            if (silo.isShared) l10n.sharedSilo,
          ].join(" • "),
        ),
        _InfoRow(
          label: l10n.siloWarehouseId,
          value: silo.warehouseName ?? silo.productionWipWarehouse.toString(),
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
