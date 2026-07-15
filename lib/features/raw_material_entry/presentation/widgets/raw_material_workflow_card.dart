import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/domain/entities/workflow_info.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/tokens/pernit_font_weights.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/entities/raw_material_entry.dart';

class RawMaterialWorkflowCard extends StatelessWidget {
  final RawMaterialEntry entry;
  final String statusLabel;
  final PernitStatusBadgeTone statusTone;
  final String? actionLabel;
  final IconData? actionIcon;
  final bool isWorking;
  final VoidCallback? onAction;
  final List<String> blockers;
  final WorkflowInfo? workflow;

  const RawMaterialWorkflowCard({
    super.key,
    required this.entry,
    required this.statusLabel,
    required this.statusTone,
    this.actionLabel,
    this.actionIcon,
    this.isWorking = false,
    this.onAction,
    this.blockers = const [],
    this.workflow,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.borderMuted),
        boxShadow: const [
          BoxShadow(
            color: PernitColors.shadowMuted,
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  color: PernitColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: PernitColors.primary,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.rawMaterialName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: PernitFontWeights.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        entry.receiptBatchCode?.trim().isNotEmpty == true
                            ? entry.receiptBatchCode!
                            : l10n.rawWorkflowBatch(entry.id),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: PernitColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              PernitStatusBadge(label: statusLabel, tone: statusTone),
            ],
          ),
          SizedBox(height: 14.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: [
              _WorkflowFact(
                icon: Icons.scale_outlined,
                label: l10n.rawWorkflowSupplierWeight,
                value: _quantity(entry.quantityFromSupplier, entry.unitName),
              ),
              _WorkflowFact(
                icon: Icons.warehouse_outlined,
                label: l10n.rawWorkflowWarehouse,
                value: entry.warehouseName ?? '-',
              ),
              _WorkflowFact(
                icon: Icons.local_shipping_outlined,
                label: entry.supplierName ?? '-',
                value: entry.vehicleNo ?? '-',
              ),
            ],
          ),
          if (workflow != null && workflow!.steps.isNotEmpty) ...[
            SizedBox(height: 14.h),
            _WorkflowSteps(workflow: workflow!),
          ],
          if (actionLabel != null) ...[
            SizedBox(height: 14.h),
            if (blockers.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: PernitColors.warning.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: PernitColors.warning.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final blocker in blockers)
                      Text(
                        blocker,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: PernitColors.textStrong,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
            ],
            PernitButton(
              label: actionLabel!,
              icon: actionIcon,
              isLoading: isWorking,
              onPressed: isWorking ? null : onAction,
            ),
          ],
        ],
      ),
    );
  }

  String _quantity(double value, String? unit) {
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(3);
    return unit == null || unit.trim().isEmpty ? formatted : '$formatted $unit';
  }
}

class _WorkflowSteps extends StatelessWidget {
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

  const _WorkflowSteps({required this.workflow});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nextStep = workflow.nextIncompleteStep;
    final visibleOrder = workflow.status == 'rejected'
        ? _order.take(4).toList(growable: false)
        : nextStep == null
        ? _order
        : _order.take(_order.indexOf(nextStep) + 1).toList(growable: false);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < visibleOrder.length; index++) ...[
            _WorkflowStepTile(
              label: _label(l10n, visibleOrder[index]),
              step: workflow.step(visibleOrder[index]),
            ),
            if (index != visibleOrder.length - 1)
              Container(
                width: 18.w,
                height: 2,
                margin: EdgeInsets.only(top: 15.h),
                color: workflow.step(visibleOrder[index])?.completed == true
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
    'sample' => l10n.cardStepperSampled,
    'laboratory_tests' => l10n.cardStepperLab,
    'quality_acceptance' => l10n.cardStepperDecision,
    'storage' => l10n.rawReceivingRecordStorage,
    'weight' => l10n.rawReceivingRecordWeight,
    'vehicle_release' => l10n.rawReceivingReleaseVehicle,
    _ => code,
  };
}

class _WorkflowStepTile extends StatelessWidget {
  final String label;
  final WorkflowStep? step;

  const _WorkflowStepTile({required this.label, required this.step});

  @override
  Widget build(BuildContext context) {
    final completed = step?.completed == true;
    final timestamp = step?.at?.toLocal();
    final actorId = step?.actorId;
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 94.w,
      child: Column(
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: completed ? PernitColors.success : PernitColors.surface,
              border: Border.all(
                color: completed
                    ? PernitColors.success
                    : PernitColors.borderMuted,
              ),
            ),
            child: Icon(
              completed ? Icons.check_rounded : Icons.more_horiz_rounded,
              size: 18.r,
              color: completed
                  ? PernitColors.textInverse
                  : PernitColors.textSubtle,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: completed ? PernitColors.success : PernitColors.textSubtle,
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
          if (actorId != null)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                l10n.rawWorkflowActorId(actorId),
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 9.sp,
                  color: PernitColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WorkflowFact extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _WorkflowFact({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 120.w),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: PernitColors.background,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17.r, color: PernitColors.textMuted),
          SizedBox(width: 7.w),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PernitColors.textStrong,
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
