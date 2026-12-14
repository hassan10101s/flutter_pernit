import 'package:flutter/material.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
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
  final Set<String> tappableStepCodes;
  final ValueChanged<String>? onStepTap;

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
    this.tappableStepCodes = const {},
    this.onStepTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(16),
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
              const PernitIconDisc(
                Icons.inventory_2_outlined,
                color: PernitColors.primary,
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
          if (entry.partiallyRejected)
            Text(
              entry.isInStock
                  ? "${l10n.qcQty} • ${_quantity(entry.rejectedQuantity ?? 0, entry.oneTon == 1 ? l10n.ton : l10n.bulkRawSaleKg)}"
                  : l10n.qcHint,
              style: TextStyle(color: PernitColors.amberDark),
            ),
          if (entry.metadata?.qcHistory.lastOrNull?.qcStatus ==
              'accepted_with_follow_up')
            Text(
              "${l10n.rawQualityFollowUp} • ${entry.metadata!.qcHistory.last.comments ?? ''}",
              style: TextStyle(color: PernitColors.amberDark),
            ),
          SizedBox(height: 14.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 620 ? 4 : 2;
              return Wrap(
                spacing: 12,
                runSpacing: 10,
                children:
                    [
                          _WorkflowFact(
                            icon: Icons.person_outline_rounded,
                            label: l10n.entryDriver,
                            value: entry.driverName ?? '-',
                          ),
                          _WorkflowFact(
                            icon: Icons.scale_outlined,
                            label: l10n.rawWorkflowSupplierWeight,
                            value: _quantity(
                              entry.quantityFromSupplier,
                              switch (entry.unitName?.trim().toLowerCase()) {
                                'ton' || 'tonne' || 'tonne (ton)' => l10n.ton,
                                'kg' || 'kilogram (kg)' => l10n.bulkRawSaleKg,
                                _ => entry.unitName,
                              },
                            ),
                          ),
                          _WorkflowFact(
                            icon: Icons.warehouse_outlined,
                            label: l10n.rawWorkflowWarehouse,
                            value: entry.warehouseName ?? '-',
                          ),
                          if (entry.storageSiloName case final silo?) ...[
                            _WorkflowFact(
                              icon: Icons.storage_outlined,
                              label: l10n.rawReceivingStorageSilo,
                              value: silo,
                            ),
                          ],
                          _WorkflowFact(
                            icon: Icons.local_shipping_outlined,
                            label: entry.supplierName ?? '-',
                            value: entry.vehicleNo ?? '-',
                          ),
                        ]
                        .map(
                          (fact) => SizedBox(
                            width:
                                (constraints.maxWidth - 12 * (columns - 1)) /
                                columns,
                            child: fact,
                          ),
                        )
                        .toList(),
              );
            },
          ),
          if (workflow != null && workflow!.steps.isNotEmpty) ...[
            SizedBox(height: 14.h),
            _WorkflowSteps(
              workflow: workflow!,
              tappableStepCodes: tappableStepCodes,
              onStepTap: onStepTap,
            ),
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
  final Set<String> tappableStepCodes;
  final ValueChanged<String>? onStepTap;

  const _WorkflowSteps({
    required this.workflow,
    required this.tappableStepCodes,
    this.onStepTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nextStep = workflow.nextIncompleteStep;
    final nextVisibleStep = _order.indexOf(nextStep ?? '');
    final visibleOrder = workflow.status == 'rejected'
        ? _order.take(4).toList(growable: false)
        : nextVisibleStep == -1
        ? _order
        : _order.take(nextVisibleStep + 1).toList(growable: false);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < visibleOrder.length; index++) ...[
            _WorkflowStepTile(
              icon: _icon(visibleOrder[index]),
              label: _label(l10n, visibleOrder[index]),
              detail: _detail(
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
        'storage' => l10n.rawReceivingStorageSuccess,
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

  const _WorkflowStepTile({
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
          if (actorName != null && actorName.isNotEmpty)
            _WorkflowActorName(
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

class _WorkflowActorName extends StatelessWidget {
  final String name;
  final TextStyle? style;

  const _WorkflowActorName({required this.name, this.style});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final text = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout(maxWidth: constraints.maxWidth);
      final needsAbbreviation = text.didExceedMaxLines;
      text.dispose();
      final names = name.split(RegExp(r'\s+'));
      final label = needsAbbreviation && names.length > 1
          ? '${names.first} ${String.fromCharCode(names[1].runes.first)}…'
          : name;
      return Tooltip(
        message: name,
        excludeFromSemantics: true,
        child: Text(
          label,
          semanticsLabel: name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: style,
        ),
      );
    },
  );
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
    return Row(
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
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: PernitColors.textMuted),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: PernitColors.textStrong),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
