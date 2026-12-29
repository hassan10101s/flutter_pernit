import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import '../../../../core/domain/entities/workflow_info.dart';
import '../../../../design_system/widgets/pernit_workflow_card.dart';
import '../../../../design_system/widgets/pernit_workflow_steps.dart';
import '../../data/datasources/production_sample_actions.dart';
import '../../../settings/presentation/screens/quality_limits_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../auth/presentation/bloc/auth_session_cubit.dart';
import '../../../auth/presentation/bloc/auth_session_state.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_bottom_segmented_bar.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_segmented_control.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../domain/entities/production_analysis_parameter_lookup.dart';
import '../../domain/entities/production_lab_sample.dart';
import '../../domain/entities/production_lab_result.dart';
import '../../domain/entities/production_order_lookup.dart';
import '../../domain/entities/production_quality_batch.dart';
import '../../domain/entities/production_quality_check.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/constants/permissions.dart';
import '../bloc/production_quality_cubit.dart';
import '../bloc/production_quality_state.dart';

part 'production_sample_queue.dart';
part 'production_review_queue.dart';

enum _SampleFilter { needsSample, sampled }

enum _DecisionFilter { pending, history }

enum _DecisionStatusFilter { all, release, accepted, rejected, quarantine }

class ProductionQualityScreen extends StatelessWidget {
  const ProductionQualityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductionQualityCubit>()..loadAll(),
      child: const _SampleQueue(),
    );
  }
}

class _ProductionQualityView extends StatefulWidget {
  const _ProductionQualityView();

  @override
  State<_ProductionQualityView> createState() => _ProductionQualityViewState();
}

class _ProductionQualityViewState extends State<_ProductionQualityView> {
  var _selectedTab = 0;
  var _sampleFilter = _SampleFilter.needsSample;
  var _decisionFilter = _DecisionFilter.pending;
  var _decisionStatusFilter = _DecisionStatusFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<ProductionQualityCubit, ProductionQualityState>(
      listener: (context, state) {
        if (state.failure != null) {
          final message = FailureMessageLocalizer.messageForFailure(
            l10n,
            state.failure!,
          );
          PernitFeedback.error(context, message);
        }
      },
      builder: (context, state) {
        if (state is ProductionQualityInitial ||
            (state is ProductionQualityLoading &&
                state.samples.isEmpty &&
                state.results.isEmpty &&
                state.checks.isEmpty)) {
          return const ColoredBox(
            color: PernitColors.background,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final pendingBatches = _pendingSampleBatches(state);
        final pendingSampleCount = pendingBatches.length;
        final pendingDecisionCount = _pendingDecisionBatches(state).length;

        return ColoredBox(
          color: PernitColors.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (canSeeLimits(false))
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    icon: const Icon(Icons.tune_rounded),
                    label: Text(l10n.settingsAnalysisParameters),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const QualityLimitsScreen(),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                  child: switch (_selectedTab) {
                    0 => _SamplesTab(
                      state: state,
                      selectedFilter: _sampleFilter,
                      onFilterChanged: (filter) {
                        setState(() => _sampleFilter = filter);
                      },
                    ),
                    1 => _ResultsTab(state: state),
                    _ => _ChecksTab(
                      state: state,
                      selectedFilter: _decisionFilter,
                      selectedStatusFilter: _decisionStatusFilter,
                      onFilterChanged: (filter) {
                        setState(() => _decisionFilter = filter);
                      },
                      onStatusFilterChanged: (filter) {
                        setState(() => _decisionStatusFilter = filter);
                      },
                    ),
                  },
                ),
              ),
              PernitBottomSegmentedBar(
                selectedIndex: _selectedTab,
                onSelected: (index) => setState(() => _selectedTab = index),
                items: [
                  PernitBottomSegmentedBarItem(
                    icon: Icons.colorize_outlined,
                    label: l10n.prodQualitySamplesTab,
                    badgeCount: pendingSampleCount,
                  ),
                  PernitBottomSegmentedBarItem(
                    icon: Icons.science_outlined,
                    label: l10n.prodQualityResultsTab,
                  ),
                  PernitBottomSegmentedBarItem(
                    icon: Icons.fact_check_outlined,
                    label: l10n.prodQualityChecksTab,
                    badgeCount: pendingDecisionCount,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

List<ProductionQualityBatch> _pendingSampleBatches(
  ProductionQualityState state,
) {
  return state.productionBatches
      .where((batch) => batch.sampleStatus == 'needs_sample')
      .toList(growable: false);
}

List<ProductionQualityBatch> _pendingDecisionBatches(
  ProductionQualityState state,
) {
  return state.productionBatches
      .where((batch) => batch.sampleStatus == 'completed')
      .toList(growable: false);
}

PernitLookupItem<int> _lookupItemFromOrder(ProductionOrderLookup order) {
  final parts = <String>[];
  if (order.formulaName != null && order.formulaName!.isNotEmpty) {
    parts.add(order.formulaName!);
  }
  if (order.totalTons != null && order.totalTons!.isNotEmpty) {
    parts.add('${order.totalTons} t');
  }
  return PernitLookupItem<int>(
    value: order.id,
    label: order.orderNo,
    subtitle: parts.isNotEmpty ? parts.join(' | ') : order.status,
  );
}

String? _decisionStatusValue(_DecisionStatusFilter filter) {
  return switch (filter) {
    _DecisionStatusFilter.all => null,
    _DecisionStatusFilter.release => 'release',
    _DecisionStatusFilter.accepted => 'accepted',
    _DecisionStatusFilter.rejected => 'rejected',
    _DecisionStatusFilter.quarantine => 'quarantine',
  };
}

class _SamplesTab extends StatelessWidget {
  final ProductionQualityState state;
  final _SampleFilter selectedFilter;
  final ValueChanged<_SampleFilter> onFilterChanged;

  const _SamplesTab({
    required this.state,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProductionQualityCubit>();
    final pendingBatches = _pendingSampleBatches(state);
    final sampledCount = state.samples.length;

    if (state.isLoadingSamples && state.samples.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => cubit.loadSampleQueue(),
      child: ListView(
        padding: EdgeInsets.only(top: 8.h),
        children: [
          _SampleFilterBar(
            selected: selectedFilter,
            needsSampleCount: pendingBatches.length,
            sampledCount: sampledCount,
            onSelected: onFilterChanged,
          ),
          SizedBox(height: 12.h),
          if (selectedFilter == _SampleFilter.needsSample)
            if (pendingBatches.isNotEmpty)
              for (final batch in pendingBatches)
                _sampleRequest(cubit, state, batch)
            else
              _EmptyState(message: l10n.prodQualityNoBatchesNeedSample)
          else if (state.samples.isEmpty)
            _EmptyState(message: l10n.prodQualitySamplesEmpty)
          else ...[
            if (_hasPermission(Permissions.addLabSampleOfProduct))
              Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: PernitButton(
                  label: l10n.prodQualityCreateSample,
                  icon: Icons.add_circle_outline,
                  isLoading: state.isCreatingSample,
                  onPressed: state.isCreatingSample
                      ? null
                      : () => _showCreateSampleSheet(context),
                ),
              ),
            for (final sample in state.samples)
              _sampleActions(context, cubit, l10n, sample),
            if (state.samplesHasMore)
              Center(
                child: PernitButton(
                  label: l10n.rawWorkflowLoadMore,
                  icon: Icons.expand_more_rounded,
                  fullWidth: false,
                  isLoading: state.isLoadingSamples,
                  onPressed: state.isLoadingSamples
                      ? null
                      : cubit.loadMoreSamples,
                ),
              ),
          ],
        ],
      ),
    );
  }

  void _showCreateSampleSheet(
    BuildContext context, {
    ProductionOrderLookup? initialOrder,
  }) {
    // الورقة تُبنى بسياق مسار جديد خارج شجرة BlocProvider، لذا نمرّر
    // الكيوبت نفسه صراحة بدل قراءته من سياق الورقة (وإلا ProviderNotFound).
    final cubit = context.read<ProductionQualityCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: CreateSampleSheet(
          initialOrder: initialOrder,
          onCreated: (orderId) {
            if (!context.mounted) return;
            cubit.createSample(productionOrderId: orderId);
          },
        ),
      ),
    );
  }
}

class _SampleFilterBar extends StatelessWidget {
  final _SampleFilter selected;
  final int needsSampleCount;
  final int sampledCount;
  final ValueChanged<_SampleFilter> onSelected;

  const _SampleFilterBar({
    required this.selected,
    required this.needsSampleCount,
    required this.sampledCount,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PernitSegmentedControl<_SampleFilter>(
      value: selected,
      onChanged: onSelected,
      items: [
        PernitSegmentedControlItem(
          value: _SampleFilter.needsSample,
          icon: Icons.pending_actions_outlined,
          label: l10n.prodQualityNeedsSampleFilter,
          badgeCount: needsSampleCount,
        ),
        PernitSegmentedControlItem(
          value: _SampleFilter.sampled,
          icon: Icons.colorize_outlined,
          label: l10n.prodQualitySampledFilter,
          badgeCount: sampledCount,
        ),
      ],
    );
  }
}

/// بطاقة دفعة إنتاج فعلية بانتظار أخذ عينة.
class _PendingBatchCard extends StatelessWidget {
  final ProductionQualityBatch batch;
  final bool isLoading;
  final VoidCallback? onCreateSample;

  const _PendingBatchCard({
    required this.batch,
    required this.isLoading,
    required this.onCreateSample,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.r),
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
              const Icon(
                Icons.inventory_2_outlined,
                color: PernitColors.primary,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    batch.batchCode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                ),
              ),
              PernitStatusBadge(
                label: l10n.prodQualityStatusPending,
                tone: PernitStatusBadgeTone.pending,
              ),
            ],
          ),
          SizedBox(height: 6.h),
          if (batch.productName?.trim().isNotEmpty ?? false)
            Text(
              batch.productName!.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: PernitColors.textMuted),
            ),
          if (batch.productionOrderCode?.trim().isNotEmpty ?? false)
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                l10n.prodQualityBatchOrder(batch.productionOrderCode!.trim()),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: PernitColors.textMuted),
              ),
            ),
          if (batch.totalBags > 0)
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                l10n.prodQualityBatchBags('${batch.totalBags}'),
                style: text.bodySmall?.copyWith(color: PernitColors.textMuted),
              ),
            ),
          SizedBox(height: 10.h),
          PernitButton(
            label: l10n.prodQualityCreateSampleAction,
            icon: Icons.colorize_outlined,
            isLoading: isLoading,
            onPressed: isLoading ? null : onCreateSample,
          ),
        ],
      ),
    );
  }
}

class _ResultsTab extends StatelessWidget {
  final ProductionQualityState state;

  const _ResultsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProductionQualityCubit>();

    if (state.isLoadingResults && state.results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => cubit.loadResults(),
      child: ListView(
        padding: EdgeInsets.only(top: 8.h),
        children: [
          if (_hasPermission(Permissions.addLabResultProduct) ||
              _hasPermission(Permissions.addPhysicalLabResultProduct))
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: PernitButton(
                label: l10n.prodQualityCreateResult,
                icon: Icons.add_circle_outline,
                isLoading: state.isCreatingResult,
                onPressed: state.isCreatingResult
                    ? null
                    : () => _showCreateResultSheet(context),
              ),
            ),
          if (state.results.isEmpty)
            _EmptyState(message: l10n.prodQualityResultsEmpty)
          else ...[
            for (final result in state.results) _ResultCard(result: result),
            if (state.resultsHasMore)
              Center(
                child: PernitButton(
                  label: l10n.rawWorkflowLoadMore,
                  icon: Icons.expand_more_rounded,
                  fullWidth: false,
                  isLoading: state.isLoadingResults,
                  onPressed: state.isLoadingResults
                      ? null
                      : cubit.loadMoreResults,
                ),
              ),
          ],
        ],
      ),
    );
  }

  void _showCreateResultSheet(BuildContext context) =>
      _showProductionResultSheet(context);
}

void _showProductionResultSheet(
  BuildContext context, {
  ProductionLabSample? initialSample,
}) {
  // الورقة تُبنى بسياق مسار جديد خارج شجرة BlocProvider، لذا نمرّر
  // الكيوبت نفسه صراحة بدل قراءته من سياق الورقة (وإلا ProviderNotFound).
  final cubit = context.read<ProductionQualityCubit>();
  final currentSamples = cubit.state.samples;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: CreateResultSheet(
        loadedSamples: [
          ?initialSample,
          ...currentSamples,
        ],
        initialSample: initialSample,
        onCreated: (sampleId, parameterId, isPhysical, value) {
          if (!context.mounted) return;
          cubit.createResult(
            sampleId: sampleId,
            parameterId: parameterId,
            isPhysical: isPhysical,
            value: value,
          );
        },
      ),
    ),
  );
}

class _ChecksTab extends StatelessWidget {
  final ProductionQualityState state;
  final _DecisionFilter selectedFilter;
  final _DecisionStatusFilter selectedStatusFilter;
  final ValueChanged<_DecisionFilter> onFilterChanged;
  final ValueChanged<_DecisionStatusFilter> onStatusFilterChanged;

  const _ChecksTab({
    required this.state,
    required this.selectedFilter,
    required this.selectedStatusFilter,
    required this.onFilterChanged,
    required this.onStatusFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProductionQualityCubit>();
    final pendingSamples = _pendingDecisionBatches(state);
    final visibleChecks = selectedStatusFilter == _DecisionStatusFilter.all
        ? state.checks
        : state.checks
              .where(
                (check) =>
                    check.status == _decisionStatusValue(selectedStatusFilter),
              )
              .toList(growable: false);

    if (state.isLoadingChecks && state.checks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => cubit.loadChecks(),
      child: ListView(
        padding: EdgeInsets.only(top: 8.h),
        children: [
          _DecisionFilterBar(
            selected: selectedFilter,
            pendingCount: pendingSamples.length,
            historyCount: state.checks.length,
            onSelected: onFilterChanged,
          ),
          SizedBox(height: 12.h),
          if (selectedFilter == _DecisionFilter.pending)
            if (pendingSamples.isEmpty)
              _EmptyState(message: l10n.prodQualityPendingDecisionsEmpty)
            else
              for (final batch in pendingSamples)
                _PendingDecisionBatchCard(batch: batch)
          else if (state.checks.isEmpty)
            _EmptyState(message: l10n.prodQualityChecksEmpty)
          else ...[
            _DecisionStatusFilterField(
              value: selectedStatusFilter,
              onChanged: onStatusFilterChanged,
            ),
            SizedBox(height: 12.h),
            if (visibleChecks.isEmpty)
              _EmptyState(message: l10n.commonNoResults)
            else
              for (final check in visibleChecks) _CheckCard(check: check),
            if (state.checksHasMore)
              Center(
                child: PernitButton(
                  label: l10n.rawWorkflowLoadMore,
                  icon: Icons.expand_more_rounded,
                  fullWidth: false,
                  isLoading: state.isLoadingChecks,
                  onPressed: state.isLoadingChecks
                      ? null
                      : cubit.loadMoreChecks,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _DecisionFilterBar extends StatelessWidget {
  final _DecisionFilter selected;
  final int pendingCount;
  final int historyCount;
  final ValueChanged<_DecisionFilter> onSelected;

  const _DecisionFilterBar({
    required this.selected,
    required this.pendingCount,
    required this.historyCount,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PernitSegmentedControl<_DecisionFilter>(
      value: selected,
      onChanged: onSelected,
      items: [
        PernitSegmentedControlItem(
          value: _DecisionFilter.pending,
          icon: Icons.pending_actions_outlined,
          label: l10n.prodQualityDecisionPendingFilter,
          badgeCount: pendingCount,
        ),
        PernitSegmentedControlItem(
          value: _DecisionFilter.history,
          icon: Icons.history_rounded,
          label: l10n.prodQualityDecisionHistoryFilter,
          badgeCount: historyCount,
        ),
      ],
    );
  }
}

class _DecisionStatusFilterField extends StatelessWidget {
  final _DecisionStatusFilter value;
  final ValueChanged<_DecisionStatusFilter> onChanged;

  const _DecisionStatusFilterField({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DropdownButtonFormField<_DecisionStatusFilter>(
      isExpanded: true,
      initialValue: value,
      items: [
        DropdownMenuItem(
          value: _DecisionStatusFilter.all,
          child: Text(l10n.commonAllStatuses, overflow: TextOverflow.ellipsis),
        ),
        DropdownMenuItem(
          value: _DecisionStatusFilter.release,
          child: Text(
            l10n.prodQualityStatusRelease,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem(
          value: _DecisionStatusFilter.accepted,
          child: Text(
            l10n.prodQualityStatusAccepted,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem(
          value: _DecisionStatusFilter.rejected,
          child: Text(
            l10n.prodQualityStatusRejected,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem(
          value: _DecisionStatusFilter.quarantine,
          child: Text(
            l10n.prodQualityStatusQuarantine,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
      decoration: InputDecoration(
        labelText: l10n.prodQualityDecisionStatusFilter,
        prefixIcon: const Icon(Icons.filter_list_rounded),
      ),
      onChanged: (next) {
        if (next != null) {
          onChanged(next);
        }
      },
    );
  }
}

class _PendingDecisionBatchCard extends StatelessWidget {
  final ProductionQualityBatch batch;

  const _PendingDecisionBatchCard({required this.batch});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.r),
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
              const Icon(
                Icons.fact_check_outlined,
                color: PernitColors.primary,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    batch.batchCode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              _StatusBadge(status: "completed", l10n: l10n),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            l10n.prodQualityDecisionWaitingSubtitle,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
          ),
          if (batch.productName != null) Text(batch.productName!),
          if (batch.totalBags > 0)
            Text(l10n.prodQualityBatchBags('${batch.totalBags}')),
          if (batch.productionOrderCode != null)
            Text(batch.productionOrderCode!),
          SizedBox(height: 10.h),
          PernitButton(
            label: l10n.qualityOpenWorkspace,
            icon: Icons.fact_check_outlined,
            onPressed: batch.productionOrderId <= 0
                ? null
                : () async {
                    final cubit = context.read<ProductionQualityCubit>();
                    await Navigator.pushNamed(
                      context,
                      Routes.productQualityWorkspace,
                      arguments: (batch.productionOrderId, batch.id),
                    );
                    if (context.mounted) await cubit.loadAll();
                  },
          ),
        ],
      ),
    );
  }
}

class _SampleCard extends StatelessWidget {
  final ProductionLabSample sample;
  final VoidCallback? onComplete;
  final VoidCallback? onRecordResult;

  const _SampleCard({
    required this.sample,
    this.onComplete,
    this.onRecordResult,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.r),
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
              Expanded(
                child: Text(
                  sample.batchCode ??
                      sample.productionOrderCode ??
                      l10n.entryIdPrefix(sample.id.toString()),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              _StatusBadge(status: sample.status, l10n: l10n),
            ],
          ),
          SizedBox(height: 6.h),
          if (sample.quantityTaken != null) ...[
            Text(
              '${l10n.prodQualityQuantityTaken}: ${sample.quantityTaken}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
            ),
          ],
          if (onRecordResult != null) ...[
            SizedBox(height: 10.h),
            PernitButton(
              label: l10n.prodQualityCreateResult,
              icon: Icons.science_outlined,
              onPressed: onRecordResult,
            ),
          ],
          if (onComplete != null) ...[
            SizedBox(height: 10.h),
            PernitButton(
              label: l10n.prodQualityCompleteSample,
              icon: Icons.task_alt_outlined,
              onPressed: onComplete,
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ProductionLabResult result;

  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.r),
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
              Expanded(
                child: Text(
                  result.parameterName ??
                      '${result.isPhysical ? l10n.qualityPhysicalResult : l10n.qualityChemicalResult} #${result.parameterId}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (result.isWithinRange)
                Icon(
                  Icons.check_circle,
                  color: PernitColors.success,
                  size: 18.r,
                )
              else
                Icon(
                  Icons.error_outline,
                  color: PernitColors.danger,
                  size: 18.r,
                ),
            ],
          ),
          SizedBox(height: 4.h),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              result.value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            result.sampleNo ?? l10n.prodQualitySampleLabel(result.sampleId),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _CheckCard extends StatelessWidget {
  final ProductionQualityCheck check;

  const _CheckCard({required this.check});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.r),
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
              Expanded(
                child: Text(
                  l10n.prodQualityCheckLabel(check.id),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              _StatusBadge(status: check.status, l10n: l10n),
            ],
          ),
          if (check.receivedProductId > 0 &&
              _hasPermission(Permissions.viewProductQualityDecision))
            TextButton.icon(
              key: ValueKey('review-decision-${check.id}'),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(
                l10n.localeName.startsWith('ar')
                    ? 'عرض قرار الجودة'
                    : 'View quality decision',
              ),
              onPressed: () => Navigator.pushNamed(
                context,
                Routes.productQualityWorkspace,
                arguments: check.receivedProductId,
              ),
            ),
          if (check.productionOrderCode != null) ...[
            SizedBox(height: 4.h),
            Text(
              check.productionOrderCode!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
            ),
          ],
          if (check.checkedByName != null) ...[
            SizedBox(height: 4.h),
            Text(
              check.checkedByName!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
            ),
          ],
          if (check.comments != null && check.comments!.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(check.comments!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class CreateSampleSheet extends StatefulWidget {
  final ProductionOrderLookup? initialOrder;
  final ValueChanged<int> onCreated;

  const CreateSampleSheet({
    super.key,
    this.initialOrder,
    required this.onCreated,
  });

  @override
  State<CreateSampleSheet> createState() => _CreateSampleSheetState();
}

class _CreateSampleSheetState extends State<CreateSampleSheet> {
  int? _selectedOrderId;
  PernitLookupItem<int>? _selectedOrderItem;

  @override
  void initState() {
    super.initState();
    final initialOrder = widget.initialOrder;
    if (initialOrder != null) {
      _selectedOrderId = initialOrder.id;
      _selectedOrderItem = _lookupItemFromOrder(initialOrder);
    }
  }

  Future<List<PernitLookupItem<int>>> _fetchOrders(String query) async {
    final cubit = context.read<ProductionQualityCubit>();
    final orders = await cubit.searchProductionOrders(search: query);
    return orders.where(_running).map(_lookupItemFromOrder).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PernitSheetHeader(title: l10n.prodQualityCreateSample),
                SizedBox(height: 16.h),
                PernitLookupAutocompleteField<int>(
                  fetchItems: _fetchOrders,
                  selectedItem: _selectedOrderItem,
                  onSelected: (item) {
                    setState(() {
                      _selectedOrderId = item.value;
                      _selectedOrderItem = item;
                    });
                  },
                  onCleared: () {
                    setState(() {
                      _selectedOrderId = null;
                      _selectedOrderItem = null;
                    });
                  },
                  labelText: l10n.prodQualityProductionOrder,
                  hintText: l10n.prodQualityProductionOrderHint,
                  emptyText: l10n.prodQualityNoOrders,
                  errorText: l10n.failureUnknown,
                  loadingText: l10n.rawWorkflowRefresh,
                  retryText: l10n.failureRetry,
                ),
                SizedBox(height: 20.h),
                PernitButton(
                  label: l10n.prodQualityCreateSampleAction,
                  onPressed: _selectedOrderId == null
                      ? null
                      : () {
                          widget.onCreated(_selectedOrderId!);
                          Navigator.of(context).pop();
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

bool _hasPermission(String permission) {
  if (!sl.isRegistered<AuthSessionCubit>()) return true;
  final state = sl<AuthSessionCubit>().state;
  return state is AuthSessionAuthenticated &&
      state.session.user.hasPermission(permission);
}

class CreateResultSheet extends StatefulWidget {
  final List<ProductionLabSample> loadedSamples;
  final ProductionLabSample? initialSample;
  final void Function(
    int sampleId,
    int parameterId,
    bool isPhysical,
    String value,
  )
  onCreated;

  const CreateResultSheet({
    super.key,
    required this.loadedSamples,
    this.initialSample,
    required this.onCreated,
  });

  @override
  State<CreateResultSheet> createState() => _CreateResultSheetState();
}

class _CreateResultSheetState extends State<CreateResultSheet> {
  final _valueController = TextEditingController();
  int _sampleResolveRequestId = 0;
  int? _selectedSampleId;
  int? _selectedParameterId;
  bool _selectedParameterIsPhysical = false;
  int? _selectedSampleProductId;
  PernitLookupItem<int>? _selectedSampleItem;
  PernitLookupItem<String>? _selectedParameterItem;
  bool _isResolvingProduct = false;

  @override
  void initState() {
    super.initState();
    final sample = widget.initialSample;
    if (sample != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onSampleSelected(
            PernitLookupItem<int>(
              value: sample.id,
              label:
                  sample.batchCode ??
                  sample.productionOrderCode ??
                  '#${sample.id}',
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  Future<List<PernitLookupItem<int>>> _fetchSamples(String query) async {
    final cubit = context.read<ProductionQualityCubit>();
    if (widget.initialSample == null) {
      while (cubit.state.samplesHasMore && !cubit.state.isLoadingSamples) {
        final previousPage = cubit.state.samplesPage;
        await cubit.loadMoreSamples();
        if (!mounted || cubit.isClosed) return [];
        if (cubit.state.samplesPage <= previousPage) break;
      }
    }
    final loaded = cubit.state.samples.isEmpty
        ? widget.loadedSamples
        : cubit.state.samples;
    final filtered = loaded.where((s) {
      if (s.status != 'pending') return false;
      final code =
          '${s.batchCode ?? ""} ${s.productionOrderCode ?? ""} #${s.id}';
      return code.toLowerCase().contains(query.toLowerCase());
    }).toList();
    return filtered
        .map(
          (s) => PernitLookupItem<int>(
            value: s.id,
            label: s.batchCode ?? s.productionOrderCode ?? '#${s.id}',
            subtitle:
                '${s.status} | ${s.createdAt.toString().substring(0, 10)}',
          ),
        )
        .toList();
  }

  Future<List<PernitLookupItem<String>>> _fetchParameters(String query) async {
    final cubit = context.read<ProductionQualityCubit>();
    final allParams = cubit.state.analysisParameters;
    var filtered = allParams;
    if (_selectedSampleProductId != null) {
      filtered = allParams
          .where((p) => p.productId == _selectedSampleProductId)
          .toList();
    }
    final matched = filtered.where((p) {
      return p.parameterName.toLowerCase().contains(query.toLowerCase());
    }).toList();
    return matched
        .map(
          (ProductionAnalysisParameterLookup p) => PernitLookupItem<String>(
            value: '${p.isPhysical ? 'p' : 'c'}:${p.id}',
            label: p.parameterName,
            subtitle:
                '${p.isPhysical ? AppLocalizations.of(context)!.qualityPhysicalResult : AppLocalizations.of(context)!.qualityChemicalResult} • ${p.productId}',
          ),
        )
        .toList();
  }

  void _onSampleSelected(PernitLookupItem<int> item) async {
    final requestId = ++_sampleResolveRequestId;
    final sample =
        context
            .read<ProductionQualityCubit>()
            .state
            .samples
            .where((s) => s.id == item.value)
            .firstOrNull ??
        widget.loadedSamples.where((s) => s.id == item.value).firstOrNull;

    setState(() {
      _selectedSampleId = item.value;
      _selectedParameterId = null;
      _selectedSampleProductId = null;
      _selectedSampleItem = item;
      _selectedParameterItem = null;
      _isResolvingProduct = true;
    });

    if (sample == null) {
      if (!mounted || requestId != _sampleResolveRequestId) return;
      setState(() => _isResolvingProduct = false);
      return;
    }

    final cubit = context.read<ProductionQualityCubit>();
    final productId =
        sample.productId ??
        await cubit.resolveOrderProductId(sample.productionOrderId);

    if (!mounted || requestId != _sampleResolveRequestId) return;

    setState(() {
      _selectedSampleProductId = productId;
      _isResolvingProduct = false;
    });
  }

  bool get _canSubmit =>
      _selectedSampleId != null &&
      _selectedSampleProductId != null &&
      _selectedParameterId != null &&
      _valueController.text.trim().isNotEmpty &&
      !_isResolvingProduct;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProductionQualityCubit>();
    final productResolved = _selectedSampleProductId != null;
    final hasMatchingParams =
        productResolved &&
        cubit.state.analysisParameters.any(
          (p) => p.productId == _selectedSampleProductId,
        );
    final productResolveFailed =
        _selectedSampleId != null && !_isResolvingProduct && !productResolved;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PernitSheetHeader(title: l10n.prodQualityCreateResult),
                SizedBox(height: 16.h),
                if (widget.initialSample case final sample?)
                  Text(
                    [
                      sample.batchCode ?? sample.productionOrderCode,
                      l10n.prodQualitySampleLabel(sample.id),
                    ].whereType<String>().join(' • '),
                  )
                else
                  PernitLookupAutocompleteField<int>(
                    fetchItems: _fetchSamples,
                    selectedItem: _selectedSampleItem,
                    onSelected: _onSampleSelected,
                    onCleared: () {
                      _sampleResolveRequestId++;
                      setState(() {
                        _selectedSampleId = null;
                        _selectedParameterId = null;
                        _selectedParameterIsPhysical = false;
                        _selectedSampleProductId = null;
                        _selectedSampleItem = null;
                        _selectedParameterItem = null;
                        _isResolvingProduct = false;
                      });
                    },
                    labelText: l10n.prodQualitySampleLabelSelect,
                    hintText: l10n.prodQualitySampleSearchHint,
                    emptyText: l10n.prodQualityNoSamples,
                    errorText: l10n.failureUnknown,
                    loadingText: l10n.rawWorkflowRefresh,
                    retryText: l10n.failureRetry,
                  ),
                SizedBox(height: 12.h),
                if (_isResolvingProduct)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 14.r,
                          height: 14.r,
                          child: CircularProgressIndicator(strokeWidth: 2.r),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          l10n.prodQualityResolvingProduct,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                if (productResolveFailed)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Text(
                      l10n.prodQualityNoParametersForProduct,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: PernitColors.danger,
                      ),
                    ),
                  ),
                if (productResolved && !hasMatchingParams)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Text(
                      l10n.prodQualityNoParametersForProduct,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: PernitColors.danger,
                      ),
                    ),
                  ),
                if (productResolved && hasMatchingParams)
                  PernitLookupAutocompleteField<String>(
                    fetchItems: _fetchParameters,
                    selectedItem: _selectedParameterItem,
                    onSelected: (item) {
                      final parts = item.value.split(':');
                      setState(() {
                        _selectedParameterId = int.tryParse(parts.last);
                        _selectedParameterIsPhysical = parts.first == 'p';
                        _selectedParameterItem = item;
                      });
                    },
                    onCleared: () {
                      setState(() {
                        _selectedParameterId = null;
                        _selectedParameterIsPhysical = false;
                        _selectedParameterItem = null;
                      });
                    },
                    labelText: l10n.prodQualityParameter,
                    hintText: l10n.prodQualityParameterHint,
                    emptyText: l10n.prodQualityNoParameters,
                    errorText: l10n.failureUnknown,
                    loadingText: l10n.rawWorkflowRefresh,
                    retryText: l10n.failureRetry,
                  ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _valueController,
                  decoration: InputDecoration(
                    labelText: l10n.prodQualityMeasuredValue,
                    hintText: l10n.prodQualityMeasuredValueHint,
                  ),
                ),
                SizedBox(height: 20.h),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _valueController,
                  builder: (context, value, child) => PernitButton(
                    label: l10n.prodQualityCreateResultAction,
                    onPressed: _canSubmit
                        ? () {
                            widget.onCreated(
                              _selectedSampleId!,
                              _selectedParameterId!,
                              _selectedParameterIsPhysical,
                              _valueController.text.trim(),
                            );
                            Navigator.of(context).pop();
                          }
                        : null,
                  ),
                ),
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
  final AppLocalizations l10n;

  const _StatusBadge({required this.status, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final tone = switch (status) {
      'completed' || 'accepted' || 'release' => PernitStatusBadgeTone.success,
      'rejected' || 'invalid' => PernitStatusBadgeTone.danger,
      'quarantine' ||
      'partial_rejected' ||
      'accepted_with_follow_up' => PernitStatusBadgeTone.pending,
      _ => PernitStatusBadgeTone.pending,
    };

    final label = switch (status) {
      'pending' => l10n.prodQualityStatusPending,
      'completed' => l10n.prodQualityStatusCompleted,
      'invalid' => l10n.prodQualityStatusInvalid,
      'accepted' => l10n.prodQualityStatusAccepted,
      'rejected' => l10n.prodQualityStatusRejected,
      'release' => l10n.prodQualityStatusRelease,
      'quarantine' => l10n.prodQualityStatusQuarantine,
      'partial_rejected' => l10n.qualityDecisionPartial,
      'accepted_with_follow_up' => l10n.qualityDecisionFollowUp,
      _ => status,
    };

    return PernitStatusBadge(label: label, tone: tone);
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        children: [
          Icon(
            Icons.task_alt_rounded,
            size: 38.r,
            color: PernitColors.textMuted,
          ),
          SizedBox(height: 8.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: PernitColors.textMuted),
          ),
        ],
      ),
    );
  }
}

Widget _sampleRequest(
  ProductionQualityCubit cubit,
  ProductionQualityState state,
  ProductionQualityBatch batch,
) => _PendingBatchCard(
  batch: batch,
  isLoading:
      state.isCreatingSample &&
      state.creatingSampleOrderId == batch.productionOrderId,
  onCreateSample:
      state.isCreatingSample ||
          !_hasPermission(Permissions.addLabSampleOfProduct)
      ? null
      : () => cubit.createSample(
          productionOrderId: batch.productionOrderId,
          finishedGoodsBatchId: batch.id,
        ),
);

Widget _sampleActions(
  BuildContext context,
  ProductionQualityCubit cubit,
  AppLocalizations l10n,
  ProductionLabSample sample,
) => _SampleCard(
  sample: sample,
  onRecordResult:
      sample.status == 'pending' &&
          (_hasPermission(Permissions.addLabResultProduct) ||
              _hasPermission(Permissions.addPhysicalLabResultProduct))
      ? () => _showProductionResultSheet(context, initialSample: sample)
      : null,
  onComplete:
      sample.status == 'pending' &&
          _hasPermission(Permissions.changeLabSampleOfProduct)
      ? () async {
          final completed = await cubit.completeSample(sample.id);
          if (completed && context.mounted) {
            PernitFeedback.success(
              context,
              l10n.prodQualityCompleteSampleSuccess,
            );
          }
        }
      : null,
);
