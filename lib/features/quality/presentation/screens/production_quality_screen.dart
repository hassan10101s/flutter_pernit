import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_bottom_segmented_bar.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../domain/entities/production_analysis_parameter_lookup.dart';
import '../../domain/entities/production_lab_sample.dart';
import '../../domain/entities/production_lab_result.dart';
import '../../domain/entities/production_order_lookup.dart';
import '../../domain/entities/production_quality_check.dart';
import '../bloc/production_quality_cubit.dart';
import '../bloc/production_quality_state.dart';

class ProductionQualityScreen extends StatelessWidget {
  const ProductionQualityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductionQualityCubit>()..loadAll(),
      child: const _ProductionQualityView(),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<ProductionQualityCubit, ProductionQualityState>(
      listener: (context, state) {
        if (state.failure != null) {
          final message = FailureMessageLocalizer.messageFor(
            l10n,
            state.failure!.messageKey,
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

        return ColoredBox(
          color: PernitColors.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                  child: switch (_selectedTab) {
                    0 => _SamplesTab(state: state),
                    1 => _ResultsTab(state: state),
                    _ => _ChecksTab(state: state),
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
                  ),
                  PernitBottomSegmentedBarItem(
                    icon: Icons.science_outlined,
                    label: l10n.prodQualityResultsTab,
                  ),
                  PernitBottomSegmentedBarItem(
                    icon: Icons.fact_check_outlined,
                    label: l10n.prodQualityChecksTab,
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

class _SamplesTab extends StatelessWidget {
  final ProductionQualityState state;

  const _SamplesTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProductionQualityCubit>();

    if (state.isLoadingSamples && state.samples.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => cubit.loadSamples(),
      child: ListView(
        padding: EdgeInsets.only(top: 8.h),
        children: [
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
          if (state.samples.isEmpty)
            _EmptyState(message: l10n.prodQualitySamplesEmpty)
          else ...[
            for (final sample in state.samples) _SampleCard(sample: sample),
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

  void _showCreateSampleSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => CreateSampleSheet(
        onCreated: (orderId, quantityTaken) {
          if (!context.mounted) return;
          context.read<ProductionQualityCubit>().createSample(
            productionOrderId: orderId,
            quantityTaken: quantityTaken,
          );
        },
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

  void _showCreateResultSheet(BuildContext context) {
    final currentSamples = context.read<ProductionQualityCubit>().state.samples;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => CreateResultSheet(
        loadedSamples: currentSamples,
        onCreated: (sampleId, parameterId, value) {
          if (!context.mounted) return;
          context.read<ProductionQualityCubit>().createResult(
            sampleId: sampleId,
            parameterId: parameterId,
            value: value,
          );
        },
      ),
    );
  }
}

class _ChecksTab extends StatelessWidget {
  final ProductionQualityState state;

  const _ChecksTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProductionQualityCubit>();

    if (state.isLoadingChecks && state.checks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => cubit.loadChecks(),
      child: ListView(
        padding: EdgeInsets.only(top: 8.h),
        children: [
          if (state.checks.isEmpty)
            _EmptyState(message: l10n.prodQualityChecksEmpty)
          else ...[
            for (final check in state.checks) _CheckCard(check: check),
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

class _SampleCard extends StatelessWidget {
  final ProductionLabSample sample;

  const _SampleCard({required this.sample});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.r),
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
              Expanded(
                child: Text(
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
        borderRadius: BorderRadius.circular(8.r),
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
                      l10n.entryIdPrefix(result.id.toString()),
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
        borderRadius: BorderRadius.circular(8.r),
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
  final void Function(int orderId, String? quantityTaken) onCreated;

  const CreateSampleSheet({super.key, required this.onCreated});

  @override
  State<CreateSampleSheet> createState() => _CreateSampleSheetState();
}

class _CreateSampleSheetState extends State<CreateSampleSheet> {
  final _quantityController = TextEditingController();
  int? _selectedOrderId;
  PernitLookupItem<int>? _selectedOrderItem;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  Future<List<PernitLookupItem<int>>> _fetchOrders(String query) async {
    final cubit = context.read<ProductionQualityCubit>();
    final orders = await cubit.searchProductionOrders(search: query);
    return orders.map((ProductionOrderLookup o) {
      final parts = <String>[o.orderNo];
      if (o.formulaName != null && o.formulaName!.isNotEmpty) {
        parts.add(o.formulaName!);
      }
      if (o.totalTons != null && o.totalTons!.isNotEmpty) {
        parts.add('${o.totalTons} t');
      }
      return PernitLookupItem<int>(
        value: o.id,
        label: o.orderNo,
        subtitle: parts.length > 1 ? parts.sublist(1).join(' | ') : o.status,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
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
          SizedBox(height: 12.h),
          TextField(
            controller: _quantityController,
            decoration: InputDecoration(
              labelText: l10n.prodQualityQuantityTaken,
              hintText: l10n.prodQualityQuantityTakenHint,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
            ],
          ),
          SizedBox(height: 20.h),
          PernitButton(
            label: l10n.prodQualityCreateSampleAction,
            onPressed: _selectedOrderId == null
                ? null
                : () {
                    final quantity = _quantityController.text.trim();
                    widget.onCreated(
                      _selectedOrderId!,
                      quantity.isNotEmpty ? quantity : null,
                    );
                    Navigator.of(context).pop();
                  },
          ),
        ],
      ),
    );
  }
}

class CreateResultSheet extends StatefulWidget {
  final List<ProductionLabSample> loadedSamples;
  final void Function(int sampleId, int parameterId, String value) onCreated;

  const CreateResultSheet({
    super.key,
    required this.loadedSamples,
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
  int? _selectedSampleProductId;
  PernitLookupItem<int>? _selectedSampleItem;
  PernitLookupItem<int>? _selectedParameterItem;
  bool _isResolvingProduct = false;

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  Future<List<PernitLookupItem<int>>> _fetchSamples(String query) async {
    final filtered = widget.loadedSamples.where((s) {
      final code = s.productionOrderCode ?? '';
      return code.toLowerCase().contains(query.toLowerCase());
    }).toList();
    return filtered
        .map(
          (s) => PernitLookupItem<int>(
            value: s.id,
            label: s.productionOrderCode ?? '#${s.id}',
            subtitle:
                '${s.status} | ${s.createdAt.toString().substring(0, 10)}',
          ),
        )
        .toList();
  }

  Future<List<PernitLookupItem<int>>> _fetchParameters(String query) async {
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
          (ProductionAnalysisParameterLookup p) => PernitLookupItem<int>(
            value: p.id,
            label: p.parameterName,
            subtitle: p.productId.toString(),
          ),
        )
        .toList();
  }

  void _onSampleSelected(PernitLookupItem<int> item) async {
    final requestId = ++_sampleResolveRequestId;
    final sample = widget.loadedSamples
        .where((s) => s.id == item.value)
        .firstOrNull;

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
    final productId = await cubit.resolveOrderProductId(
      sample.productionOrderId,
    );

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

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PernitSheetHeader(title: l10n.prodQualityCreateResult),
          SizedBox(height: 16.h),
          PernitLookupAutocompleteField<int>(
            fetchItems: _fetchSamples,
            selectedItem: _selectedSampleItem,
            onSelected: _onSampleSelected,
            onCleared: () {
              _sampleResolveRequestId++;
              setState(() {
                _selectedSampleId = null;
                _selectedParameterId = null;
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
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: PernitColors.danger),
              ),
            ),
          if (productResolved && !hasMatchingParams)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Text(
                l10n.prodQualityNoParametersForProduct,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: PernitColors.danger),
              ),
            ),
          if (productResolved && hasMatchingParams)
            PernitLookupAutocompleteField<int>(
              fetchItems: _fetchParameters,
              selectedItem: _selectedParameterItem,
              onSelected: (item) {
                setState(() {
                  _selectedParameterId = item.value;
                  _selectedParameterItem = item;
                });
              },
              onCleared: () {
                setState(() {
                  _selectedParameterId = null;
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
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 20.h),
          PernitButton(
            label: l10n.prodQualityCreateResultAction,
            onPressed: _canSubmit
                ? () {
                    widget.onCreated(
                      _selectedSampleId!,
                      _selectedParameterId!,
                      _valueController.text.trim(),
                    );
                    Navigator.of(context).pop();
                  }
                : null,
          ),
        ],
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
      'quarantine' => PernitStatusBadgeTone.pending,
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
        borderRadius: BorderRadius.circular(8.r),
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
