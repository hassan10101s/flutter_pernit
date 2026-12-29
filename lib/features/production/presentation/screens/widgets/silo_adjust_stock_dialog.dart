import 'package:flutter/material.dart';
import '../../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/localization/generated/app_localizations.dart';
import '../../../../../design_system/widgets/pernit_segmented_control.dart';
import '../../../../production/domain/entities/production_silo.dart';

Future<SiloAdjustmentDraft?> showSiloAdjustStockDialog(
  BuildContext context, {
  required double currentQuantityKg,
  required bool submitting,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final quantity = TextEditingController();
  final reason = TextEditingController();
  var unit = MassUnit.kg;
  var type = AdjustmentType.increase;

  final result = await showDialog<SiloAdjustmentDraft>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        icon: const Center(child: PernitIconDisc(Icons.tune_rounded)),
        actionsOverflowButtonSpacing: 8,
        title: Text(l10n.productionAdjustStock),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${l10n.siloQuantityKg}: ${currentQuantityKg.toStringAsFixed(2)} kg',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 12.h),
              PernitSegmentedControl<AdjustmentType>(
                items: [
                  PernitSegmentedControlItem(
                    value: AdjustmentType.increase,
                    label: l10n.productionAdjustIncrease,
                    icon: Icons.add_circle_outline,
                  ),
                  PernitSegmentedControlItem(
                    value: AdjustmentType.decrease,
                    label: l10n.productionAdjustDecrease,
                    icon: Icons.remove_circle_outline,
                  ),
                ],
                value: type,
                onChanged: (v) => setState(() => type = v),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: quantity,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l10n.siloTransferQuantity,
                ),
              ),
              SizedBox(height: 12.h),
              DropdownButtonFormField<MassUnit>(
                initialValue: unit,
                decoration: const InputDecoration(labelText: 'Unit'),
                items: [
                  const DropdownMenuItem(value: MassUnit.kg, child: Text('kg')),
                  DropdownMenuItem(value: MassUnit.ton, child: Text(l10n.ton)),
                ],
                onChanged: (v) => setState(() => unit = v ?? MassUnit.kg),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: reason,
                decoration: InputDecoration(
                  labelText: l10n.productionReason,
                  hintText: l10n.productionAdjustReasonHint,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: submitting ? null : () => Navigator.pop(dialogContext),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: submitting
                ? null
                : () {
                    final qty = double.tryParse(quantity.text.trim());
                    if (qty == null || qty <= 0 || reason.text.trim().isEmpty) {
                      return;
                    }
                    Navigator.pop(
                      dialogContext,
                      SiloAdjustmentDraft(
                        type: type,
                        quantity: qty,
                        unit: unit,
                        reason: reason.text.trim(),
                      ),
                    );
                  },
            child: submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.commonSave),
          ),
        ],
      ),
    ),
  );
  quantity.dispose();
  reason.dispose();
  return result;
}
