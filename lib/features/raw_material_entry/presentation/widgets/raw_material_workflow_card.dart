import '../../../../design_system/widgets/pernit_workflow_steps.dart';
import '../../../../design_system/widgets/pernit_workflow_card.dart';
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

    return PernitWorkflowCard(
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
                          PernitWorkflowFact(
                            icon: Icons.person_outline_rounded,
                            label: l10n.entryDriver,
                            value: entry.driverName ?? '-',
                          ),
                          PernitWorkflowFact(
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
                          PernitWorkflowFact(
                            icon: Icons.warehouse_outlined,
                            label: l10n.rawWorkflowWarehouse,
                            value: entry.warehouseName ?? '-',
                          ),
                          if (entry.storageSiloName case final silo?) ...[
                            PernitWorkflowFact(
                              icon: Icons.storage_outlined,
                              label: l10n.rawReceivingStorageSilo,
                              value: silo,
                            ),
                          ],
                          PernitWorkflowFact(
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
            PernitWorkflowSteps(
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

