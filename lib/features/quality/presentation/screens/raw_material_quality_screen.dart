import '../../../settings/presentation/screens/quality_limits_screen.dart';
import '../inspection_report.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../../raw_material_entry/domain/entities/raw_material_entry.dart';
import '../../../raw_material_entry/domain/entities/raw_material_workflow.dart';
import '../../../raw_material_entry/presentation/bloc/raw_material_quality_cubit.dart';
import '../../../raw_material_entry/presentation/bloc/raw_material_quality_state.dart';
import '../../../raw_material_entry/presentation/widgets/raw_material_analysis_sheet.dart';
import '../../../raw_material_entry/presentation/widgets/raw_material_entry_status_filter_bar.dart';
import '../../../raw_material_entry/presentation/widgets/raw_material_workflow_card.dart';

class RawMaterialQualityScreen extends StatelessWidget {
  const RawMaterialQualityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RawMaterialQualityCubit>()..load(),
      child: const _QualityWorkflowView(),
    );
  }
}

class _QualityWorkflowView extends StatefulWidget {
  const _QualityWorkflowView();

  @override
  State<_QualityWorkflowView> createState() => _QualityWorkflowViewState();
}

class _QualityWorkflowViewState extends State<_QualityWorkflowView> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<RawMaterialQualityCubit, RawMaterialQualityState>(
      listener: (context, state) {
        if (state is RawMaterialQualityError) {
          final message = FailureMessageLocalizer.messageForFailure(
            l10n,
            state.failure,
          );
          PernitFeedback.error(context, message);
        }
      },
      builder: (context, state) {
        final cubit = context.read<RawMaterialQualityCubit>();
        return ColoredBox(
          color: PernitColors.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _queueLabel(l10n, state),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: PernitColors.textMuted,
                        ),
                      ),
                    ),
                    if (canSeeLimits(true) || canSeeLimits(false))
                      IconButton(
                        tooltip: l10n.settingsAnalysisParameters,
                        icon: const Icon(Icons.tune_rounded),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const QualityLimitsScreen(initialRaw: true),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: RawMaterialDateFilterChips(
                  selectedDatePreset: cubit.datePreset,
                  onDatePresetSelected: cubit.selectDatePreset,
                  onCustomDateSelected: () => _selectCustomDate(context, cubit),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: RefreshIndicator(
                    onRefresh: cubit.load,
                    child:
                        state is RawMaterialQualityLoading &&
                            state.entries.isEmpty &&
                            state.samples.isEmpty
                        ? const _QualityLoadingList()
                        : _StrictQualityQueue(state: state, cubit: cubit),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _queueLabel(AppLocalizations l10n, RawMaterialQualityState state) {
    return l10n.rawQualitySamplingCount(
      state.entries.where((entry) => !entry.isQcDone).length,
    );
  }

  Future<void> _selectCustomDate(
    BuildContext context,
    RawMaterialQualityCubit cubit,
  ) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(
        start: now.subtract(const Duration(days: 7)),
        end: now,
      ),
    );
    if (range != null && context.mounted) {
      await cubit.selectCustomDateRange(range.start, range.end);
    }
  }
}

class _StrictQualityQueue extends StatelessWidget {
  final RawMaterialQualityState state;
  final RawMaterialQualityCubit cubit;

  const _StrictQualityQueue({required this.state, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Show every batch matching the date filter, including ones whose
    // quality decision is already completed (rendered read-only below).
    final entries = state.entries;
    if (entries.isEmpty) {
      return _EmptyQualityState(message: l10n.rawQualitySamplingEmpty);
    }
    return ListView.separated(
      padding: EdgeInsets.only(bottom: 16.h),
      itemCount: entries.length + (state.hasNextPage ? 1 : 0),
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        if (index == entries.length) {
          return Center(
            child: PernitButton(
              label: l10n.rawWorkflowLoadMore,
              icon: Icons.expand_more_rounded,
              fullWidth: false,
              isLoading: state is RawMaterialQualityLoadingMore,
              onPressed: state is RawMaterialQualityLoadingMore
                  ? null
                  : cubit.loadMoreEntries,
            ),
          );
        }
        return _StrictQualityCard(
          entry: entries[index],
          samples: state.samples
              .where((sample) => sample.batchId == entries[index].id)
              .toList(growable: false),
          state: state,
          cubit: cubit,
        );
      },
    );
  }
}

class _StrictQualityCard extends StatelessWidget {
  final RawMaterialEntry entry;
  final List<RawMaterialSample> samples;
  final RawMaterialQualityState state;
  final RawMaterialQualityCubit cubit;

  const _StrictQualityCard({
    required this.entry,
    required this.samples,
    required this.state,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasSample = samples.isNotEmpty || entry.isSampled;
    final testsComplete = entry.isLabDone;
    final workflow = cubit.workflowFor(entry.id);
    final sampleAction = workflow?.action('create_lab_sample');
    final decisionAction = workflow?.action('issue_quality_decision');
    final workflowAction = !hasSample
        ? sampleAction
        : testsComplete
        ? decisionAction
        : null;
    final workflowAllowsAction = workflowAction?.allowed == true;
    final qcDone = entry.isQcDone;
    final rejected = entry.status == RawMaterialEntryStatus.rejected;
    // A completed decision can still be edited (like lab analyses) until
    // the batch is posted to stock or the vehicle is released.
    final canEditDecision =
        qcDone &&
        !entry.isInStock &&
        entry.measuredAt == null &&
        entry.vehicleExitedAt == null;
    final actionLabel = qcDone
        ? canEditDecision
              ? l10n.rawQualityEditDecision
              : null
        : !hasSample
        ? l10n.rawQualityTakeAnotherSample
        : testsComplete
        ? l10n.rawQualityDecisionTitle
        : l10n.rawQualityAnalysisTab;
    final statusLabel = qcDone
        ? rejected
              ? l10n.rawQualityRejected
              : l10n.rawQualityCompleted
        : !hasSample
        ? l10n.rawQualitySamplingTab
        : testsComplete
        ? l10n.rawQualityReviewAnalysis
        : l10n.rawQualitySampleCount(samples.length);
    final isWorking =
        state is RawMaterialQualityWorking && state.activeBatchId == entry.id;
    return Column(
      children: [
        RawMaterialWorkflowCard(
          entry: entry,
          workflow: workflow,
          statusLabel: statusLabel,
          statusTone: qcDone
              ? rejected
                    ? PernitStatusBadgeTone.danger
                    : PernitStatusBadgeTone.success
              : PernitStatusBadgeTone.pending,
          actionLabel: actionLabel,
          actionIcon: qcDone
              ? canEditDecision
                    ? Icons.edit_outlined
                    : null
              : !hasSample
              ? Icons.colorize_outlined
              : testsComplete
              ? Icons.fact_check_outlined
              : Icons.science_outlined,
          isWorking: isWorking,
          blockers: qcDone || workflowAction?.allowed != false
              ? const []
              : workflowAction?.allowed == false
              ? workflowAction!.blockers
                    .map(
                      (blocker) =>
                          FailureMessageLocalizer.messageForServerCode(
                            l10n,
                            blocker.code,
                          ) ??
                          blocker.message,
                    )
                    .toList(growable: false)
              : const [],
          tappableStepCodes: {
            // Completed batches stay read-only, except that their analyses can
            // still be opened from the laboratory step to review them.
            if (!isWorking &&
                !qcDone &&
                (hasSample || sampleAction?.allowed == true))
              'sample',
            if (!isWorking && hasSample) 'laboratory_tests',
            if (!isWorking &&
                testsComplete &&
                ((!qcDone && decisionAction?.allowed == true) ||
                    canEditDecision))
              'quality_acceptance',
          },
          onAction:
              isWorking ||
                  (qcDone && !canEditDecision) ||
                  (!qcDone && !hasSample && !workflowAllowsAction) ||
                  (!qcDone && testsComplete && !workflowAllowsAction)
              ? null
              : () async {
                  if (qcDone) {
                    await _openStrictDecision(context);
                    return;
                  }
                  if (!hasSample) {
                    await _takeSample(context);
                    return;
                  }
                  if (!testsComplete) {
                    final pendingSample = samples.firstWhere(
                      (sample) => !sample.isCompleted,
                      orElse: () => samples.first,
                    );
                    await _openStrictAnalysis(context, pendingSample);
                    return;
                  }
                  await _openStrictDecision(context);
                },
          onStepTap: isWorking
              ? null
              : (stepCode) async {
                  switch (stepCode) {
                    case 'sample':
                      if (hasSample) {
                        await _confirmAdditionalSample(context);
                      } else if (sampleAction?.allowed == true) {
                        await _takeSample(context);
                      } else {
                        final blockerMessages = [
                          for (final blocker
                              in sampleAction?.blockers ?? const [])
                            FailureMessageLocalizer.messageForServerCode(
                                  l10n,
                                  blocker.code,
                                ) ??
                                blocker.message,
                        ].where((message) => message.trim().isNotEmpty);
                        PernitFeedback.error(
                          context,
                          blockerMessages.isEmpty
                              ? l10n.failureForbidden
                              : blockerMessages.join('\n'),
                        );
                      }
                    case 'laboratory_tests':
                      if (hasSample) {
                        await _openSampleAnalysisPicker(context);
                      }
                    case 'quality_acceptance':
                      if (testsComplete &&
                          ((!qcDone && decisionAction?.allowed == true) ||
                              canEditDecision)) {
                        await _openStrictDecision(context);
                      }
                  }
                },
        ),
        if (qcDone)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: InspectionButton(id: entry.id, raw: true),
          ),
      ],
    );
  }

  Future<void> _takeSample(BuildContext context) async {
    final succeeded = await cubit.takeSample(entry.id);
    if (succeeded && context.mounted) {
      PernitFeedback.success(
        context,
        AppLocalizations.of(context)!.rawQualitySampleSuccess,
      );
    }
  }

  Future<void> _confirmAdditionalSample(BuildContext context) async {
    final batchSamples = await cubit.loadSamplesForBatch(entry.id);
    if (batchSamples == null || !context.mounted) return;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (_) =>
          _AdditionalSampleConfirmationSheet(sampleCount: batchSamples.length),
    );
    if (confirmed == true && context.mounted) {
      await _takeSample(context);
    }
  }

  Future<void> _openSampleAnalysisPicker(BuildContext context) async {
    final availableSamples = await cubit.loadSamplesForBatch(entry.id);
    if (availableSamples == null ||
        availableSamples.isEmpty ||
        !context.mounted) {
      return;
    }
    final selectedSample = availableSamples.length == 1
        ? availableSamples.single
        : await showModalBottomSheet<RawMaterialSample>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: PernitColors.surface,
            builder: (_) => _SampleAnalysisPicker(samples: availableSamples),
          );
    if (selectedSample != null && context.mounted) {
      await _openStrictAnalysis(context, selectedSample);
    }
  }

  Future<void> _openStrictAnalysis(
    BuildContext context,
    RawMaterialSample sample,
  ) async {
    final opened = await cubit.openAnalysis(
      sampleId: sample.id,
      batchId: sample.batchId,
    );
    if (!opened || !context.mounted || cubit.state.workspace == null) return;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: BlocBuilder<RawMaterialQualityCubit, RawMaterialQualityState>(
          builder: (sheetContext, sheetState) {
            final workspace = sheetState.workspace;
            if (workspace == null) return const SizedBox.shrink();
            return RawMaterialAnalysisSheet(
              workspace: workspace,
              isWorking:
                  sheetState is RawMaterialQualityWorking &&
                  sheetState.action == RawMaterialQualityAction.savingAnalysis,
              onSave: cubit.submitAnalysis,
            );
          },
        ),
      ),
    );
    cubit.closeWorkspace();
    if (!context.mounted) return;
    if (saved == true) {
      PernitFeedback.success(
        context,
        AppLocalizations.of(context)!.rawAnalysisSaveSuccess,
      );
      await cubit.load();
    }
  }

  Future<void> _openStrictDecision(BuildContext context) async {
    final opened = await cubit.openDecision(entry.id);
    if (!opened || !context.mounted) return;
    final succeeded = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _QualityDecisionSheet(entry: entry),
      ),
    );
    cubit.closeWorkspace();
    if (!context.mounted) return;
    if (succeeded == true) {
      PernitFeedback.success(
        context,
        AppLocalizations.of(context)!.rawQualityDecisionSuccess,
      );
    }
  }
}

class _AdditionalSampleConfirmationSheet extends StatelessWidget {
  final int sampleCount;

  const _AdditionalSampleConfirmationSheet({required this.sampleCount});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PernitSheetHeader(title: l10n.rawQualityTakeAnotherSamplePrompt),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Text(
                l10n.rawQualitySampleCountConfirmation(sampleCount),
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: PernitColors.textMuted),
              ),
            ),
            PernitButton(
              label: l10n.rawQualityTakeAnotherSample,
              icon: Icons.science_outlined,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            SizedBox(height: 8.h),
            PernitButton(
              label: l10n.screenCancelAction,
              variant: PernitButtonVariant.outlined,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleAnalysisPicker extends StatelessWidget {
  final List<RawMaterialSample> samples;

  const _SampleAnalysisPicker({required this.samples});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PernitSheetHeader(title: l10n.rawQualityAnalysisTab),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: samples.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final sample = samples[index];
                    final sampleNumber = sample.sampleNumber?.trim();
                    final takenByName = sample.takenByName?.trim();
                    return ListTile(
                      title: Text(
                        l10n.rawAnalysisSampleNumber(
                          sampleNumber == null || sampleNumber.isEmpty
                              ? l10n.rawWorkflowBatch(sample.id)
                              : sampleNumber,
                        ),
                      ),
                      subtitle: Text(
                        [
                          sample.isCompleted
                              ? l10n.rawQualityEditAnalysis
                              : l10n.rawQualityAnalysisTab,
                          if (takenByName != null && takenByName.isNotEmpty)
                            l10n.cardStepperBy(takenByName),
                        ].join(' • '),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).pop(sample),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QualityDecisionSheet extends StatefulWidget {
  final RawMaterialEntry entry;

  const _QualityDecisionSheet({required this.entry});

  @override
  State<_QualityDecisionSheet> createState() => _QualityDecisionSheetState();
}

class _QualityDecisionSheetState extends State<_QualityDecisionSheet> {
  final _commentsController = TextEditingController();

  QcRecord? get _currentRecord => widget.entry.metadata?.qcHistory.lastOrNull;

  RawMaterialQualityDecision? get _currentDecision {
    final status = _currentRecord?.qcStatus;
    for (final decision in RawMaterialQualityDecision.values) {
      if (decision.apiValue == status) return decision;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    // Editing an existing decision (like editing lab analyses): start from
    // the comments recorded with the last decision.
    final comments = _currentRecord?.comments?.trim();
    if (comments != null && comments.isNotEmpty) {
      _commentsController.text = comments;
    }
  }

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: BlocBuilder<RawMaterialQualityCubit, RawMaterialQualityState>(
        builder: (context, state) {
          final isWorking =
              state is RawMaterialQualityWorking &&
              state.action == RawMaterialQualityAction.savingDecision;
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.92,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 6.h),
                    child: PernitSheetHeader(
                      title: widget.entry.isQcDone
                          ? l10n.rawQualityEditDecision
                          : l10n.rawQualityDecisionTitle,
                      canClose: !isWorking,
                      subtitle: Text(
                        widget.entry.rawMaterialName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: PernitColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                      children: [
                        for (final workspace in state.reviewWorkspaces) ...[
                          _SampleResultsReview(workspace: workspace),
                          SizedBox(height: 8.h),
                        ],
                        if (_currentDecision case final currentDecision?) ...[
                          Text(
                            _decisionLabel(l10n, currentDecision),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: PernitColors.textMuted),
                          ),
                          SizedBox(height: 8.h),
                        ],
                        TextField(
                          controller: _commentsController,
                          enabled: !isWorking,
                          maxLines: 3,
                          maxLength: 1000,
                          decoration: InputDecoration(
                            hintText: l10n.rawQualityDecisionHint,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: PernitButton(
                                    label: l10n.rawQualityAccept,
                                    icon: Icons.check_rounded,
                                    isLoading: isWorking,
                                    onPressed: isWorking
                                        ? null
                                        : () => _confirm(
                                            RawMaterialQualityDecision.accepted,
                                          ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: PernitButton(
                                    label: l10n.rawQualityFollowUp,
                                    icon: Icons.forward_rounded,
                                    variant: PernitButtonVariant.outlined,
                                    tone: PernitButtonTone.primary,
                                    onPressed: isWorking
                                        ? null
                                        : () => _confirm(
                                            RawMaterialQualityDecision
                                                .acceptedWithFollowUp,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Row(
                              children: [
                                Expanded(
                                  child: PernitButton(
                                    label: l10n.rawQualityPartialReject,
                                    icon: Icons.remove_circle_outline_rounded,
                                    variant: PernitButtonVariant.outlined,
                                    tone: PernitButtonTone.danger,
                                    onPressed: isWorking
                                        ? null
                                        : () => _confirm(
                                            RawMaterialQualityDecision
                                                .partialRejected,
                                          ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: PernitButton(
                                    label: l10n.rawQualityReject,
                                    icon: Icons.close_rounded,
                                    variant: PernitButtonVariant.outlined,
                                    tone: PernitButtonTone.danger,
                                    onPressed: isWorking
                                        ? null
                                        : () => _confirm(
                                            RawMaterialQualityDecision.rejected,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _decisionLabel(
    AppLocalizations l10n,
    RawMaterialQualityDecision decision,
  ) => switch (decision) {
    RawMaterialQualityDecision.accepted => l10n.rawQualityAccept,
    RawMaterialQualityDecision.acceptedWithFollowUp => l10n.rawQualityFollowUp,
    RawMaterialQualityDecision.partialRejected => l10n.rawQualityPartialReject,
    RawMaterialQualityDecision.rejected => l10n.rawQualityReject,
  };

  Future<void> _confirm(RawMaterialQualityDecision decision) async {
    final l10n = AppLocalizations.of(context)!;
    String message;
    bool danger;
    switch (decision) {
      case RawMaterialQualityDecision.accepted:
        message = l10n.rawQualityAcceptConfirm;
        danger = false;
      case RawMaterialQualityDecision.rejected:
        message = l10n.rawQualityRejectConfirm;
        danger = true;
      case RawMaterialQualityDecision.partialRejected:
        message = l10n.rawQualityPartialRejectConfirm;
        danger = true;
      case RawMaterialQualityDecision.acceptedWithFollowUp:
        message = l10n.rawQualityFollowUpConfirm;
        danger = false;
    }
    if (decision == RawMaterialQualityDecision.acceptedWithFollowUp &&
        _commentsController.text.trim().isEmpty) {
      PernitFeedback.warning(context, l10n.qcNote);
      return;
    }
    if (decision == RawMaterialQualityDecision.partialRejected) {
      message = l10n.qcHint;
    }
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.rawQualityDecisionTitle,
      message: message,
      cancelLabel: l10n.screenCancelAction,
      confirmLabel: l10n.commonConfirm,
      danger: danger,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final succeeded = await context
        .read<RawMaterialQualityCubit>()
        .submitDecision(
          decision: decision,
          comments: _commentsController.text.trim().isEmpty
              ? null
              : _commentsController.text.trim(),
        );
    if (succeeded && mounted) {
      Navigator.of(context).pop(true);
    }
  }
}

class _SampleResultsReview extends StatelessWidget {
  final RawMaterialAnalysisWorkspace workspace;

  const _SampleResultsReview({required this.workspace});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chemical = workspace.chemicalParameters
        .where((parameter) => parameter.value != null)
        .toList(growable: false);
    final physical = workspace.physicalParameters
        .where((parameter) => parameter.value?.isNotEmpty == true)
        .toList(growable: false);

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
          Text(
            l10n.rawAnalysisSampleNumber(
              workspace.sample.sampleNumber ??
                  l10n.entryIdPrefix(workspace.sample.id.toString()),
            ),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          SizedBox(height: 5.h),
          for (final parameter in chemical)
            _ResultRow(
              name: parameter.name,
              value: '${parameter.value} ${parameter.unit ?? ''}',
              accepted: parameter.isWithinRange,
            ),
          for (final parameter in physical)
            _ResultRow(name: parameter.name, value: parameter.value!),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String name;
  final String value;
  final bool? accepted;

  const _ResultRow({required this.name, required this.value, this.accepted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          Expanded(child: Text(name)),
          Directionality(textDirection: TextDirection.ltr, child: Text(value)),
          if (accepted != null) ...[
            SizedBox(width: 5.w),
            Icon(
              accepted! ? Icons.check_circle_outline : Icons.error_outline,
              size: 18.r,
              color: accepted! ? PernitColors.success : PernitColors.danger,
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyQualityState extends StatelessWidget {
  final String message;

  const _EmptyQualityState({required this.message});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Container(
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
        ),
      ],
    );
  }
}

class _QualityLoadingList extends StatelessWidget {
  const _QualityLoadingList();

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
