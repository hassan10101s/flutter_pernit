import 'package:flutter/material.dart';
import 'pernit_actor_name.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/domain/entities/workflow_info.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../tokens/pernit_colors.dart';

class PernitWorkflowSteps extends StatelessWidget {
  final List<String>? stages;
  final Map<String, String> details;
  static const _order = [
    'basic_information',
    'sample',
    'laboratory_tests',
    'quality_acceptance',
    'storage',
    'weight',
    'vehicle_release',
  ];

  final WorkflowInfo workflow;
  final Set<String> tappableStepCodes;
  final ValueChanged<String>? onStepTap;

  const PernitWorkflowSteps({
    super.key,
    this.stages,
    this.details = const {},
    required this.workflow,
    required this.tappableStepCodes,
    this.onStepTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nextStep = workflow.nextIncompleteStep;
    final nextVisibleStep = _order.indexOf(nextStep ?? '');
    final visibleOrder =
        stages ??
        (workflow.status == 'rejected'
            ? _order.take(4).toList(growable: false)
            : nextVisibleStep == -1
            ? _order
            : _order.take(nextVisibleStep + 1).toList(growable: false));
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < visibleOrder.length; index++) ...[
            _WorkflowStepTile(
              key: ValueKey(visibleOrder[index]),
              reportMissing: stages != null,
              icon: _icon(visibleOrder[index]),
              label: _label(l10n, visibleOrder[index]),
              detail:
                  details[visibleOrder[index]] ??
                  _detail(
                    l10n,
                    visibleOrder[index],
                    workflow.step(visibleOrder[index]),
                  ),
              step: workflow.step(visibleOrder[index]),
              isRejected: workflow.status == 'rejected',
              onTap:
                  onStepTap == null ||
                      !tappableStepCodes.contains(visibleOrder[index])
                  ? null
                  : () => onStepTap!(visibleOrder[index]),
            ),
            if (index != visibleOrder.length - 1)
              Container(
                width: 18.w,
                height: 2,
                margin: EdgeInsets.only(top: 15.h),
                color: workflow.status == 'rejected'
                    ? PernitColors.danger
                    : workflow.step(visibleOrder[index])?.completed == true
                    ? PernitColors.success
                    : PernitColors.borderMuted,
              ),
          ],
        ],
      ),
    );
  }

  String _label(AppLocalizations l10n, String code) => switch (code) {
    'basic_information' => l10n.cardStepperArrived,
    'analysis_complete' => l10n.analysisApproval,
    'sample' => l10n.cardStepperSampled,
    'laboratory_tests' => l10n.cardStepperLab,
    'quality_acceptance' => l10n.cardStepperDecision,
    'storage' => l10n.rawReceivingRecordStorage,
    'weight' => l10n.rawReceivingRecordWeight,
    'vehicle_release' => l10n.cardStepperVehicleExit,
    _ => code,
  };

  IconData _icon(String code) => switch (code) {
    'basic_information' => Icons.local_shipping_outlined,
    'analysis_complete' => Icons.fact_check_outlined,
    'sample' => Icons.science_outlined,
    'laboratory_tests' => Icons.biotech_outlined,
    'quality_acceptance' => Icons.gavel_outlined,
    'storage' => Icons.warehouse_outlined,
    'weight' => Icons.scale_outlined,
    'vehicle_release' => Icons.exit_to_app_rounded,
    _ => Icons.more_horiz_rounded,
  };

  String _detail(AppLocalizations l10n, String code, WorkflowStep? step) {
    if (workflow.status == 'rejected' && code == 'quality_acceptance') {
      return l10n.rawQualityRejected;
    }
    if (step?.completed == true) {
      return switch (code) {
        'quality_acceptance' => l10n.cardStepperApproved,
        'storage' => l10n.rawWorkflowStorageRecorded,
        'weight' => l10n.rawWorkflowInventoryReceived,
        'vehicle_release' => l10n.rawReceivingComplete,
        _ => l10n.cardStepperCompleted,
      };
    }
    return switch (code) {
      'storage' => l10n.rawReceivingAwaitingStorage,
      'weight' => l10n.rawWorkflowAwaitingWeight,
      'vehicle_release' => l10n.rawReceivingAwaitingRelease,
      _ => l10n.cardStepperPending,
    };
  }
}

class _WorkflowStepTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String detail;
  final WorkflowStep? step;
  final bool isRejected;
  final VoidCallback? onTap;

  final bool reportMissing;

  const _WorkflowStepTile({
    required this.reportMissing,
    super.key,
    required this.icon,
    required this.label,
    required this.detail,
    required this.step,
    required this.isRejected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final completed = step?.completed == true;
    final timestamp = step?.at?.toLocal();
    final actorName = step?.actorName?.trim();
    final circleColor = isRejected
        ? PernitColors.danger
        : completed
        ? PernitColors.success
        : PernitColors.borderMuted;
    return SizedBox(
      width: 94.w,
      child: Column(
        children: [
          Material(
            color: isRejected || completed ? circleColor : PernitColors.surface,
            shape: CircleBorder(side: BorderSide(color: circleColor)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              splashColor: circleColor.withValues(alpha: 0.22),
              highlightColor: circleColor.withValues(alpha: 0.12),
              child: SizedBox(
                width: 32.r,
                height: 32.r,
                child: Icon(
                  icon,
                  size: 18.r,
                  color: isRejected || completed
                      ? PernitColors.textInverse
                      : PernitColors.textSubtle,
                ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isRejected
                  ? PernitColors.danger
                  : completed
                  ? PernitColors.success
                  : PernitColors.textSubtle,
            ),
          ),
          Text(
            detail,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 9.sp,
              color: isRejected
                  ? PernitColors.danger
                  : completed
                  ? PernitColors.textMuted
                  : PernitColors.textSubtle,
            ),
          ),
          if (timestamp != null)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${timestamp.year.toString().padLeft(4, '0')}-'
                '${timestamp.month.toString().padLeft(2, '0')}-'
                '${timestamp.day.toString().padLeft(2, '0')} '
                '${timestamp.hour.toString().padLeft(2, '0')}:'
                '${timestamp.minute.toString().padLeft(2, '0')}',
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 9.sp,
                  color: PernitColors.textMuted,
                ),
              ),
            ),
          if (reportMissing &&
              completed &&
              (timestamp == null || actorName == null || actorName.isEmpty))
            Text(
              AppLocalizations.of(context)!.qualityMissingLog,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 9.sp,
                color: PernitColors.textMuted,
              ),
            ),
          if (actorName != null && actorName.isNotEmpty)
            PernitActorName(
              name: actorName,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 9.sp,
                color: PernitColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}
