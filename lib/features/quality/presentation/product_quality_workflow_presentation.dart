import 'inspection_report.dart';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/bloc/safe_cubit.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/localization/failure_message_localizer.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../design_system/feedback/pernit_feedback.dart';
import '../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../design_system/tokens/pernit_colors.dart';
import '../../../design_system/widgets/pernit_button.dart';
import '../../../design_system/widgets/pernit_error_view.dart';
import '../../../design_system/widgets/pernit_inline_empty.dart';
import '../../../design_system/widgets/pernit_loading_list.dart';
import '../../auth/presentation/bloc/auth_session_cubit.dart';
import '../../auth/presentation/bloc/auth_session_state.dart';
import '../../../core/constants/permissions.dart';
import '../domain/product_quality_workflow_domain.dart';

sealed class ProductQualityWorkflowState extends Equatable {
  final ProductQualityWorkspace? workspace;
  final bool loading;
  final bool submitting;
  final Failure? failure;

  const ProductQualityWorkflowState({
    this.workspace,
    this.loading = false,
    this.submitting = false,
    this.failure,
  });

  @override
  List<Object?> get props => [workspace, loading, submitting, failure];
}

final class ProductQualityWorkflowReady extends ProductQualityWorkflowState {
  const ProductQualityWorkflowReady({super.workspace});
}

final class ProductQualityWorkflowLoading extends ProductQualityWorkflowState {
  const ProductQualityWorkflowLoading({super.workspace}) : super(loading: true);
}

final class ProductQualityWorkflowSubmitting
    extends ProductQualityWorkflowState {
  const ProductQualityWorkflowSubmitting({required super.workspace})
    : super(submitting: true);
}

final class ProductQualityWorkflowFailure extends ProductQualityWorkflowState {
  const ProductQualityWorkflowFailure(Failure failure, {super.workspace})
    : super(failure: failure);
}

class ProductQualityWorkflowCubit
    extends SafeCubit<ProductQualityWorkflowState> {
  final ProductQualityWorkflowRepository _repository;
  final LoadProductQualityWorkspaceUseCase _load;

  ProductQualityWorkflowCubit(this._repository, this._load)
    : super(const ProductQualityWorkflowReady());

  Future<void> load(int orderId) async {
    safeEmit(ProductQualityWorkflowLoading(workspace: state.workspace));
    final result = await _load(orderId);
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(ProductQualityWorkflowReady(workspace: data));
      case ApiFailure(:final failure):
        safeEmit(
          ProductQualityWorkflowFailure(failure, workspace: state.workspace),
        );
    }
  }

  Future<bool> saveDecision(QualityDecisionDraft draft) async {
    final workspace = state.workspace;
    if (workspace == null) return false;
    safeEmit(ProductQualityWorkflowSubmitting(workspace: workspace));
    final scope = draft.lines.length == 1
        ? workspace.forBatch(draft.lines.single.batchId)
        : workspace;
    final current = scope.isRevision ? scope.currentDecision : null;
    final result = current == null
        ? await _repository.createDecision(draft)
        : await _repository.reviseDecision(
            decisionId: current.id,
            decisionVersion: current.currentRevision,
            lines: draft.lines,
            comments: draft.comments,
            exclusions: draft.exclusions,
          );
    return _refreshAfter(result, workspace.productionOrderId);
  }

  Future<bool> resolveHold(int lineId, String disposition) async {
    final workspace = state.workspace;
    if (workspace == null) return false;
    safeEmit(ProductQualityWorkflowSubmitting(workspace: workspace));
    return _refreshAfter(
      await _repository.resolveHold(lineId, disposition),
      workspace.productionOrderId,
    );
  }

  Future<bool> quarantine(int batchId) async {
    final workspace = state.workspace;
    if (workspace == null) return false;
    safeEmit(ProductQualityWorkflowSubmitting(workspace: workspace));
    return _refreshAfter(
      await _repository.quarantine(batchId),
      workspace.productionOrderId,
    );
  }

  Future<QualityBatchTrace?> trace(int batchId) async {
    final result = await _repository.loadTrace(batchId);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure(:final failure) => _traceFailure(failure),
    };
  }

  QualityBatchTrace? _traceFailure(Failure failure) {
    safeEmit(
      ProductQualityWorkflowFailure(failure, workspace: state.workspace),
    );
    return null;
  }

  Future<bool> _refreshAfter(ApiResult<Object?> result, int orderId) async {
    switch (result) {
      case ApiSuccess():
        await load(orderId);
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          ProductQualityWorkflowFailure(failure, workspace: state.workspace),
        );
        return false;
    }
  }
}

class ProductQualityWorkspaceScreen extends StatelessWidget {
  final int productionOrderId;

  final int? batchId;
  const ProductQualityWorkspaceScreen({
    this.batchId,
    super.key,
    required this.productionOrderId,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ProductQualityWorkflowCubit>()..load(productionOrderId),
    child: _ProductQualityWorkspaceView(batchId),
  );
}

class _ProductQualityWorkspaceView extends StatelessWidget {
  final int? batchId;
  const _ProductQualityWorkspaceView(this.batchId);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<
      ProductQualityWorkflowCubit,
      ProductQualityWorkflowState
    >(
      listener: (context, state) {
        final failure = state.failure;
        if (failure != null) {
          PernitFeedback.error(
            context,
            FailureMessageLocalizer.messageForFailure(l10n, failure),
          );
        }
      },
      builder: (context, state) {
        final workspace = state.workspace;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.qualityWorkspaceTitle)),
          body: workspace == null
              ? state.loading
                    ? const PernitLoadingList()
                    : PernitErrorView(
                        message: state.failure == null
                            ? l10n.failureUnknown
                            : FailureMessageLocalizer.messageForFailure(
                                l10n,
                                state.failure!,
                              ),
                        actionLabel: l10n.commonRetry,
                        onRetry: () => Navigator.of(context).maybePop(),
                      )
              : Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () => context
                          .read<ProductQualityWorkflowCubit>()
                          .load(workspace.productionOrderId),
                      child: ListView(
                        padding: EdgeInsets.all(16.r),
                        children: [
                          _WorkspaceHeader(workspace: workspace),
                          if (_hasPermission(
                                Permissions.viewProductQualityDecision,
                              ) &&
                              _hasPermission(Permissions.printInspectionReport))
                            for (final decision in workspace.decisions)
                              for (final revision in decision.revisions.where(
                                (r) =>
                                    r.revisionNumber ==
                                    decision.currentRevision,
                              ))
                                for (final line in revision.lines.where(
                                  (l) => l.batchId > 0,
                                ))
                                  Card(
                                    child: ListTile(
                                      title: Text(
                                        l10n.localeName.startsWith('ar')
                                            ? 'محضر الفحص'
                                            : 'Inspection report',
                                      ),
                                      subtitle: Text(
                                        line.batchCode.isEmpty
                                            ? '#${line.batchId}'
                                            : line.batchCode,
                                        textDirection: TextDirection.ltr,
                                      ),
                                      trailing: InspectionButton(
                                        id: line.batchId,
                                      ),
                                    ),
                                  ),
                          SizedBox(height: 16.h),
                          if (workspace.blockers.isNotEmpty ||
                              workspace.decisionLockedBySales)
                            _BlockersCard(workspace: workspace),
                          _SectionHeader(
                            icon: Icons.science_outlined,
                            title: l10n.qualityWorkspaceSamples,
                            subtitle: l10n.qualitySamplesSubtitle,
                          ),
                          if (workspace.samples.isEmpty)
                            PernitInlineEmpty(
                              icon: Icons.science_outlined,
                              message: l10n.qualityNoWorkspaceSamples,
                            )
                          else ...[
                            const SizedBox(height: 8),
                            for (final sample in workspace.samples)
                              _SampleCard(sample: sample),
                          ],
                          _SectionHeader(
                            icon: Icons.inventory_2_outlined,
                            title: l10n.qualityWorkspaceBatches,
                            subtitle: l10n.qualityBatchesSubtitle,
                          ),
                          if (workspace.batches.isEmpty)
                            PernitInlineEmpty(
                              icon: Icons.inventory_2_outlined,
                              message: l10n.qualityNoWorkspaceBatches,
                            )
                          else ...[
                            const SizedBox(height: 8),
                            for (final batch in workspace.batches.where(
                              (item) => batchId == null || item.id == batchId,
                            ))
                              _BatchCard(batch: batch),
                          ],
                          if (workspace.batches.isNotEmpty)
                            _DecisionForm(
                              workspace: workspace.forBatch(batchId),
                              batchId: batchId,
                              key: ValueKey((workspace, batchId)),
                            ),
                          if (workspace.decisions.isNotEmpty &&
                              _hasPermission(
                                Permissions.viewProductQualityDecision,
                              )) ...[
                            _SectionHeader(
                              icon: Icons.history_rounded,
                              title: l10n.qualityWorkspaceHistory,
                              subtitle: l10n.qualityHistorySubtitle,
                            ),
                            const SizedBox(height: 8),
                            for (final decision in workspace.decisions)
                              _DecisionHistoryCard(decision: decision),
                          ],
                          SizedBox(height: 32.h),
                        ],
                      ),
                    ),
                    if (state.submitting)
                      const Positioned.fill(
                        child: ColoredBox(
                          color: PernitColors.shadowStrong,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _WorkspaceHeader extends StatelessWidget {
  final ProductQualityWorkspace workspace;
  const _WorkspaceHeader({required this.workspace});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(16.r),
    decoration: BoxDecoration(
      color: PernitColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: PernitColors.borderMuted),
    ),
    child: Row(
      children: [
        const Icon(Icons.fact_check_outlined, color: PernitColors.primary),
        SizedBox(width: 12.w),
        Expanded(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              workspace.orderNo,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        PernitStatusBadge(
          label: workspace.currentDecision == null
              ? AppLocalizations.of(context)!.prodQualityStatusPending
              : _decisionLabel(
                  AppLocalizations.of(context)!,
                  workspace.currentDecision!.overallDecision,
                ),
          tone: workspace.currentDecision == null
              ? PernitStatusBadgeTone.pending
              : _decisionTone(workspace.currentDecision!.overallDecision),
        ),
      ],
    ),
  );
}

class _BlockersCard extends StatelessWidget {
  final ProductQualityWorkspace workspace;
  const _BlockersCard({required this.workspace});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: PernitColors.warningSurface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.warningBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.qualityBlockers,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (workspace.decisionLockedBySales)
            Text('• ${l10n.qualityDecisionLocked}'),
          for (final blocker in workspace.blockers)
            Text('• ${_blockerMessage(l10n, blocker)}'),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 20.h, bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: PernitColors.primary),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleCard extends StatelessWidget {
  final QualitySampleSnapshot sample;
  const _SampleCard({required this.sample});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: ExpansionTile(
        leading: Icon(
          sample.hasOutOfSpec ? Icons.error_outline : Icons.science_outlined,
          color: sample.hasOutOfSpec
              ? PernitColors.danger
              : PernitColors.success,
        ),
        title: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            sample.sampleNo.isEmpty
                ? l10n.prodQualitySampleLabel(sample.id)
                : sample.sampleNo,
          ),
        ),
        subtitle: Text(
          sample.hasOutOfSpec ? l10n.qualityOutOfSpec : l10n.qualityWithinSpec,
        ),
        children: [
          for (final result in sample.results)
            ListTile(
              dense: true,
              title: Text(result.parameterName),
              subtitle: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(result.value),
              ),
              trailing: result.isWithinRange == null
                  ? null
                  : Icon(
                      result.isWithinRange!
                          ? Icons.check_circle_outline
                          : Icons.cancel_outlined,
                      color: result.isWithinRange!
                          ? PernitColors.success
                          : PernitColors.danger,
                    ),
            ),
        ],
      ),
    );
  }
}

class _BatchCard extends StatelessWidget {
  final QualityFinishedBatch batch;
  const _BatchCard({required this.batch});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      batch.batchCode,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ),
                PernitStatusBadge(
                  label: switch (batch.qcStatus) {
                    'pending' => l10n.entryPendingFilter,
                    'passed' || 'accepted' => l10n.prodQualityStatusAccepted,
                    'rejected' => l10n.prodQualityStatusRejected,
                    _ => batch.qcStatus,
                  },
                  tone: batch.qcStatus == 'passed'
                      ? PernitStatusBadgeTone.success
                      : batch.qcStatus == 'rejected'
                      ? PernitStatusBadgeTone.danger
                      : PernitStatusBadgeTone.pending,
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Text('${batch.productName} • ${batch.packageName}'),
            Text(
              l10n.qualityBatchBagsSummary(
                batch.totalBags,
                batch.qualityHoldBags,
                batch.undecidedBags,
                batch.availableBags,
              ),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
            ),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                PernitButton(
                  label: l10n.qualityTrace,
                  icon: Icons.account_tree_outlined,
                  fullWidth: false,
                  height: 42,
                  variant: PernitButtonVariant.outlined,
                  onPressed: () => _showTrace(context, batch.id),
                ),
                if (batch.availableBags > 0 &&
                    _hasPermission(Permissions.quarantineFinishedGoodsBatch))
                  PernitButton(
                    label: l10n.qualityQuarantine,
                    icon: Icons.lock_outline,
                    fullWidth: false,
                    height: 42,
                    variant: PernitButtonVariant.outlined,
                    onPressed: () => _confirmQuarantine(context, batch.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTrace(BuildContext context, int batchId) async {
    final trace = await context.read<ProductQualityWorkflowCubit>().trace(
      batchId,
    );
    if (!context.mounted || trace == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _TraceDialog(trace: trace),
    );
  }

  Future<void> _confirmQuarantine(BuildContext context, int batchId) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.qualityQuarantine),
        content: Text(l10n.qualityQuarantineConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<ProductQualityWorkflowCubit>().quarantine(batchId);
    }
  }
}

class _DecisionForm extends StatefulWidget {
  final ProductQualityWorkspace workspace;
  final int? batchId;
  const _DecisionForm({super.key, required this.workspace, this.batchId});

  @override
  State<_DecisionForm> createState() => _DecisionFormState();
}

class _DecisionFormState extends State<_DecisionForm> {
  final _comments = TextEditingController();
  final _exclusions = <int, String>{};
  final Map<int, _EditableBatchDecision> _values = {};
  String _overallDecision = 'accepted';

  @override
  void initState() {
    super.initState();
    _resetValues();
  }

  @override
  void didUpdateWidget(covariant _DecisionForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workspace != widget.workspace) {
      _resetValues();
    }
  }

  void _resetValues() {
    final isRevision = widget.workspace.isRevision;
    _overallDecision = isRevision
        ? widget.workspace.currentDecision!.overallDecision
        : 'accepted';
    _exclusions.clear();
    _values
      ..clear()
      ..addEntries(
        widget.workspace
            .decisionBatches(widget.batchId)
            .map(
              (batch) => MapEntry(
                batch.id,
                _EditableBatchDecision(
                  batchId: batch.id,
                  affected: isRevision
                      ? batch.revisableBags
                      : batch.undecidedBags,
                ),
              ),
            ),
      );
  }

  @override
  void dispose() {
    _comments.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canSave =
        widget.workspace.canCreateDecision &&
        _values.isNotEmpty &&
        _hasPermission(Permissions.decideProductQuality);
    return Card(
      margin: EdgeInsets.only(top: 16.h),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              !widget.workspace.isRevision
                  ? l10n.qualityCreateDecision
                  : l10n.qualityReviseDecision,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (!widget.workspace.canCreateDecision)
              Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: Text(
                  l10n.qualityDecisionUnavailable,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
              )
            else if (_values.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 10.h),
                child: PernitInlineEmpty(
                  icon: Icons.check_circle_outline_rounded,
                  message: l10n.qualityNoDecisionBatches,
                ),
              )
            else ...[
              SizedBox(height: 12.h),
              if (widget.batchId == null)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue:
                      _decisionItems(
                        l10n,
                      ).any((v) => v.value == _overallDecision)
                      ? _overallDecision
                      : null,
                  decoration: InputDecoration(
                    labelText: l10n.qualityOverallDecision,
                  ),
                  items: _decisionItems(l10n),
                  onChanged: canSave && !widget.workspace.isRevision
                      ? (value) => setState(() => _overallDecision = value!)
                      : null,
                ),
              for (final batch in widget.workspace.batches)
                if (_values[batch.id] case final value?) ...[
                  SizedBox(height: 16.h),
                  _BatchDecisionFields(
                    batch: batch,
                    value: value,
                    enabled: canSave,
                    onChanged: () => setState(() {}),
                  ),
                ],
              SizedBox(height: 12.h),
              for (final sample in _relevantSamples.where(
                (s) => s.status == 'pending',
              ))
                TextFormField(
                  key: ValueKey((widget.workspace, sample.id)),
                  enabled: canSave,
                  decoration: InputDecoration(
                    labelText: sample.sampleNo,
                    helperText: l10n.prodPending,
                    helperMaxLines: 2,
                  ),
                  onChanged: (v) => _exclusions[sample.id] = v.trim(),
                ),
              TextField(
                controller: _comments,
                enabled: canSave,
                maxLines: 3,
                decoration: InputDecoration(labelText: l10n.qualityComments),
              ),
              SizedBox(height: 16.h),
              PernitButton(
                label: !widget.workspace.isRevision
                    ? l10n.qualityCreateDecision
                    : l10n.qualityReviseDecision,
                icon: Icons.save_outlined,
                onPressed: canSave ? _submit : null,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Iterable<QualitySampleSnapshot> get _relevantSamples {
    final selected = widget.workspace.samples.where(
      (sample) => sample.batchId != null && _values.containsKey(sample.batchId),
    );
    if (selected.isNotEmpty) return selected;
    if (widget.workspace.batches.length == 1) {
      return widget.workspace.samples.where((sample) => sample.batchId == null);
    }
    return selected;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_relevantSamples.any(
      (s) => s.status == 'pending' && (_exclusions[s.id] ?? '').isEmpty,
    )) {
      PernitFeedback.warning(context, l10n.prodPending);
      return;
    }
    final relevantSamples = _relevantSamples;
    final drafts = _values.values.map((item) => item.toDraft()).toList();
    final valid =
        drafts.isNotEmpty &&
        drafts.every((draft) => draft.isValid) &&
        drafts.every(
          (draft) =>
              !(draft.acceptedBags > 0 || draft.lineDecision == 'accepted') ||
              !relevantSamples.any(
                (sample) =>
                    sample.isCompleted &&
                    sample.hasOutOfSpec &&
                    (sample.batchId == null || sample.batchId == draft.batchId),
              ) ||
              draft.overrideReason.trim().isNotEmpty,
        );
    if (!valid) {
      PernitFeedback.warning(context, l10n.qualityDecisionValidation);
      return;
    }
    final saved = await context
        .read<ProductQualityWorkflowCubit>()
        .saveDecision(
          QualityDecisionDraft(
            productionOrderId: widget.workspace.productionOrderId,
            overallDecision: widget.batchId == null
                ? _overallDecision
                : drafts.single.lineDecision,
            lines: drafts,
            comments: _comments.text,
            exclusions: Map.of(_exclusions),
          ),
        );
    if (saved && mounted) {
      PernitFeedback.success(context, l10n.qualityDecisionSaved);
    }
  }
}

class _EditableBatchDecision {
  final int batchId;
  int affected;
  String decision = 'accepted';
  int accepted = 0;
  int rejected = 0;
  String rejectionReason = '';
  String disposition = 'hold';
  String overrideReason = '';

  _EditableBatchDecision({required this.batchId, required this.affected});

  QualityDecisionBatchDraft toDraft() => QualityDecisionBatchDraft(
    batchId: batchId,
    lineDecision: decision,
    affectedRemainingBags: affected,
    acceptedBags: decision == 'accepted'
        ? affected
        : decision == 'rejected'
        ? 0
        : accepted,
    rejectedBags: decision == 'rejected'
        ? affected
        : decision == 'accepted'
        ? 0
        : rejected,
    rejectionReason: rejectionReason,
    disposition: disposition,
    overrideReason: overrideReason,
  );
}

class _BatchDecisionFields extends StatelessWidget {
  final QualityFinishedBatch batch;
  final _EditableBatchDecision value;
  final bool enabled;
  final VoidCallback onChanged;

  const _BatchDecisionFields({
    required this.batch,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        border: Border.all(color: PernitColors.borderMuted),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              batch.batchCode,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          SizedBox(height: 8.h),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: value.decision,
            decoration: InputDecoration(labelText: l10n.qualityOverallDecision),
            items: _decisionItems(l10n),
            onChanged: enabled
                ? (next) {
                    value.decision = next!;
                    onChanged();
                  }
                : null,
          ),
          SizedBox(height: 8.h),
          TextFormField(
            initialValue: '${value.affected}',
            enabled: enabled,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.qualityAffectedBags),
            onChanged: (text) => value.affected = int.tryParse(text) ?? 0,
          ),
          if (value.decision == 'partial_rejected') ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: '${value.accepted}',
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.qualityAcceptedBags,
                    ),
                    onChanged: (text) =>
                        value.accepted = int.tryParse(text) ?? 0,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: TextFormField(
                    initialValue: '${value.rejected}',
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.qualityRejectedBags,
                    ),
                    onChanged: (text) =>
                        value.rejected = int.tryParse(text) ?? 0,
                  ),
                ),
              ],
            ),
          ],
          if (value.decision != 'accepted') ...[
            SizedBox(height: 8.h),
            TextFormField(
              enabled: enabled,
              decoration: InputDecoration(
                labelText: l10n.qualityRejectionReason,
              ),
              onChanged: (text) => value.rejectionReason = text,
            ),
            SizedBox(height: 8.h),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: value.disposition,
              decoration: InputDecoration(labelText: l10n.qualityDisposition),
              items: _dispositionItems(
                l10n,
                includeAccepted: false,
                includeHold: true,
              ),
              onChanged: enabled ? (next) => value.disposition = next! : null,
            ),
          ],
          SizedBox(height: 8.h),
          TextFormField(
            enabled: enabled,
            decoration: InputDecoration(labelText: l10n.qualityOverrideReason),
            onChanged: (text) => value.overrideReason = text,
          ),
        ],
      ),
    );
  }
}

class _DecisionHistoryCard extends StatelessWidget {
  final ProductQualityDecision decision;
  const _DecisionHistoryCard({required this.decision});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: ExpansionTile(
        title: Text(
          '${l10n.prodQualityCheckLabel(decision.id)} • ${_decisionLabel(l10n, decision.overallDecision)}',
        ),
        subtitle: Text(
          '${l10n.qualityRevisionLabel(decision.currentRevision)} • ${decision.checkedByName}',
        ),
        children: [
          for (final revision in decision.revisions)
            ListTile(
              title: Text(l10n.qualityRevisionLabel(revision.revisionNumber)),
              subtitle: Text(
                revision.lines
                    .map(
                      (line) =>
                          '${line.acceptedBags}/${line.rejectedBags} ${_dispositionLabel(l10n, line.disposition)}',
                    )
                    .join(' • '),
              ),
              trailing:
                  revision.lines.any((line) => line.isOnHold) &&
                      _hasPermission(Permissions.decideProductQuality)
                  ? IconButton(
                      tooltip: l10n.qualityResolveHold,
                      icon: const Icon(Icons.rule_folder_outlined),
                      onPressed: () => _resolveRevisionHolds(context, revision),
                    )
                  : null,
            ),
        ],
      ),
    );
  }

  Future<void> _resolveRevisionHolds(
    BuildContext context,
    QualityDecisionRevision revision,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final line = revision.lines.where((item) => item.isOnHold).firstOrNull;
    if (line == null) return;
    final disposition = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text(l10n.qualityResolveHold),
        children:
            _dispositionItems(l10n, includeAccepted: true, includeHold: false)
                .map(
                  (item) => SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, item.value),
                    child: item.child,
                  ),
                )
                .toList(growable: false),
      ),
    );
    if (disposition != null && context.mounted) {
      await context.read<ProductQualityWorkflowCubit>().resolveHold(
        line.id,
        disposition,
      );
    }
  }
}

class _TraceDialog extends StatelessWidget {
  final QualityBatchTrace trace;
  const _TraceDialog({required this.trace});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text('${l10n.qualityTrace} — ${trace.batchCode}'),
      content: SizedBox(
        width: 560.w,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${trace.product} • ${trace.status} • ${trace.qcStatus}'),
              Text(
                l10n.qualityBatchBagsSummary(
                  trace.totalBags,
                  0,
                  0,
                  trace.availableBags,
                ),
              ),
              _TraceSection(l10n.qualityTraceSources, trace.rawMaterialSources),
              _TraceSection(l10n.qualityTraceDecisions, trace.qualityDecisions),
              _TraceSection(
                l10n.qualityTraceAllocations,
                trace.customerAllocations,
              ),
              if (trace.error.isNotEmpty) Text(trace.error),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}

class _TraceSection extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> values;
  const _TraceSection(this.title, this.values);

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: Text('$title (${values.length})'),
    children: [
      for (final value in values)
        ListTile(
          dense: true,
          title: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(const JsonEncoder.withIndent('  ').convert(value)),
          ),
        ),
    ],
  );
}

List<DropdownMenuItem<String>> _decisionItems(AppLocalizations l10n) => [
  DropdownMenuItem(
    value: 'accepted',
    child: Text(l10n.qualityDecisionAccepted),
  ),
  DropdownMenuItem(
    value: 'partial_rejected',
    child: Text(l10n.qualityDecisionPartial),
  ),
  DropdownMenuItem(
    value: 'rejected',
    child: Text(l10n.qualityDecisionRejected),
  ),
];

List<DropdownMenuItem<String>> _dispositionItems(
  AppLocalizations l10n, {
  required bool includeAccepted,
  required bool includeHold,
}) => [
  if (includeAccepted)
    DropdownMenuItem(
      value: 'accepted',
      child: Text(l10n.qualityDispositionRelease),
    ),
  if (includeHold)
    DropdownMenuItem(value: 'hold', child: Text(l10n.qualityDispositionHold)),
  DropdownMenuItem(value: 'rework', child: Text(l10n.qualityDispositionRework)),
  DropdownMenuItem(value: 'repack', child: Text(l10n.qualityDispositionRepack)),
  DropdownMenuItem(
    value: 'waste_sale',
    child: Text(l10n.qualityDispositionWaste),
  ),
];

String _decisionLabel(AppLocalizations l10n, String value) => switch (value) {
  'accepted' => l10n.qualityDecisionAccepted,
  'partial_rejected' => l10n.qualityDecisionPartial,
  'rejected' => l10n.qualityDecisionRejected,
  'accepted_with_follow_up' => l10n.qualityDecisionFollowUp,
  _ => value,
};

String _dispositionLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'accepted' => l10n.qualityDispositionRelease,
      'hold' => l10n.qualityDispositionHold,
      'rework' => l10n.qualityDispositionRework,
      'repack' => l10n.qualityDispositionRepack,
      'waste_sale' => l10n.qualityDispositionWaste,
      _ => value,
    };

PernitStatusBadgeTone _decisionTone(String value) => switch (value) {
  'accepted' => PernitStatusBadgeTone.success,
  'partial_rejected' => PernitStatusBadgeTone.pending,
  'rejected' => PernitStatusBadgeTone.danger,
  'accepted_with_follow_up' => PernitStatusBadgeTone.pending,
  _ => PernitStatusBadgeTone.pending,
};

String _blockerMessage(AppLocalizations l10n, QualityWorkflowBlocker blocker) =>
    switch (blocker.code) {
      'quality.batch_not_on_hold' => l10n.qualityBlockerNoBatch,
      'quality.sample_result_required' => l10n.qualityBlockerSampleRequired,
      'quality.decision_locked_by_sales' => l10n.qualityBlockerSalesLock,
      _ => blocker.message,
    };

bool _hasPermission(String permission) {
  if (!sl.isRegistered<AuthSessionCubit>()) return true;
  final state = sl<AuthSessionCubit>().state;
  return state is AuthSessionAuthenticated &&
      state.session.user.hasPermission(permission);
}
