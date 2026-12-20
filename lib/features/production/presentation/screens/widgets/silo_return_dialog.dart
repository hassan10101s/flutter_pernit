import 'package:flutter/material.dart';
import '../../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/localization/generated/app_localizations.dart';
import '../../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../production/domain/entities/production_lookup.dart';
import '../../../../production/domain/entities/production_silo.dart';

Future<SiloWarehouseReturnDraft?> showSiloReturnDialog(
  BuildContext context, {
  required int siloId,
  required double currentQuantityKg,
  String inputUnit = "ton",
  required Future<List<ProductionLookup>> Function(String query)
  searchWarehouses,
  required bool submitting,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final quantity = TextEditingController();
  final reason = TextEditingController();
  var unit = inputUnit == "kg" ? MassUnit.kg : MassUnit.ton;
  ProductionLookup? warehouse;
  XFile? weightImage;

  final result = await showDialog<SiloWarehouseReturnDraft>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        icon: const Center(
          child: PernitIconDisc(Icons.assignment_return_outlined),
        ),
        actionsOverflowButtonSpacing: 8,
        title: Text(l10n.commonReturn),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${l10n.siloQuantityKg}: ${currentQuantityKg.toStringAsFixed(2)} kg',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 12.h),
              PernitLookupAutocompleteField<ProductionLookup>(
                labelText: l10n.siloWarehouse,
                hintText: l10n.commonSearch,
                emptyText: l10n.commonNoResults,
                errorText: l10n.commonError,
                loadingText: l10n.commonLoading,
                retryText: l10n.commonRetry,
                fetchItems: (q) async {
                  final items = await searchWarehouses(q);
                  return items
                      .map(
                        (e) => PernitLookupItem(
                          value: e,
                          label: e.label,
                          subtitle: e.subtitle,
                        ),
                      )
                      .toList(growable: false);
                },
                onSelected: (item) => setState(() => warehouse = item.value),
                onCleared: () => setState(() => warehouse = null),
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
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.productionScaleImage),
                subtitle: Text(
                  weightImage?.name ?? l10n.productionSelectScaleImage,
                ),
                trailing: const Icon(Icons.camera_alt_outlined),
                onTap: () async {
                  final image = await ImagePicker().pickImage(
                    source: ImageSource.camera,
                    imageQuality: 85,
                  );
                  if (image != null && context.mounted) {
                    setState(() => weightImage = image);
                  }
                },
              ),
              TextField(
                controller: reason,
                decoration: InputDecoration(labelText: l10n.productionReason),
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
            onPressed: submitting || warehouse == null || weightImage == null
                ? null
                : () {
                    final qty = double.tryParse(quantity.text.trim());
                    if (warehouse == null ||
                        qty == null ||
                        !qty.isFinite ||
                        qty <= 0) {
                      return;
                    }
                    final qtyKg = unit == MassUnit.ton ? qty * 1000 : qty;
                    if (qtyKg > currentQuantityKg) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.productionAdjustExceedsAvailable),
                        ),
                      );
                      return;
                    }
                    Navigator.pop(
                      dialogContext,
                      SiloWarehouseReturnDraft(
                        warehouse: warehouse!.id,
                        weightImagePath: weightImage!.path,
                        quantity: qty,
                        unit: unit,
                        reason: reason.text.trim().isEmpty
                            ? null
                            : reason.text.trim(),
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
