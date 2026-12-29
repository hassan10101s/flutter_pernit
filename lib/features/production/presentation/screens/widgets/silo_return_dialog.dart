import '../../../../../core/di/dependency_injection.dart';
import '../../../../../core/errors/api_result.dart';
import '../../../../raw_material_entry/domain/usecases/raw_material_workflow_use_cases.dart';
import 'package:flutter/material.dart';
import '../../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/localization/generated/app_localizations.dart';
import '../../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../production/domain/entities/production_lookup.dart';
import '../../../../../design_system/tokens/pernit_colors.dart';
import '../../../../../design_system/feedback/pernit_feedback.dart';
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
  int? storageSilo;
  XFile? weightImage;

  final route = ModalBottomSheetRoute<SiloWarehouseReturnDraft>(
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    modalBarrierColor: PernitColors.modalBarrier,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: PernitIconDisc(Icons.assignment_return_outlined),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    l10n.commonReturn,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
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
                        onSelected: (item) => setState(() {
                          warehouse = item.value;
                          storageSilo = null;
                        }),
                        onCleared: () => setState(() {
                          warehouse = null;
                          storageSilo = null;
                        }),
                      ),
                      if (warehouse != null)
                        PernitLookupAutocompleteField<int>(
                          key: ValueKey(warehouse!.id),
                          labelText:
                              Localizations.localeOf(context).languageCode ==
                                  'ar'
                              ? 'صومعة التخزين (للسائب فقط)'
                              : 'Storage silo (bulk only)',
                          hintText: l10n.rawReceivingStorageSiloHint,
                          emptyText: l10n.commonNoResults,
                          errorText: l10n.commonError,
                          loadingText: l10n.commonLoading,
                          retryText: l10n.commonRetry,
                          fetchItems: (query) async {
                            final result =
                                await sl<LoadRawMaterialStorageSilosUseCase>()(
                                  warehouse?.id,
                                );
                            if (result case ApiSuccess(:final data)) {
                              return data
                                  .where(
                                    (v) => v.label.toLowerCase().contains(
                                      query.toLowerCase(),
                                    ),
                                  )
                                  .map(
                                    (v) => PernitLookupItem<int>(
                                      value: v.id,
                                      label: v.label,
                                      subtitle: v.subtitle,
                                    ),
                                  )
                                  .toList();
                            }
                            throw StateError(l10n.commonError);
                          },
                          onSelected: (item) =>
                              setState(() => storageSilo = item.value),
                          onCleared: () => setState(() => storageSilo = null),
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
                          const DropdownMenuItem(
                            value: MassUnit.kg,
                            child: Text('kg'),
                          ),
                          DropdownMenuItem(
                            value: MassUnit.ton,
                            child: Text(l10n.ton),
                          ),
                        ],
                        onChanged: (v) =>
                            setState(() => unit = v ?? MassUnit.kg),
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
                        decoration: InputDecoration(
                          labelText: l10n.productionReason,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  children: [
                    TextButton(
                      onPressed: submitting
                          ? null
                          : () => Navigator.pop(dialogContext),
                      child: Text(l10n.commonCancel),
                    ),
                    FilledButton(
                      onPressed:
                          submitting || warehouse == null || weightImage == null
                          ? null
                          : () {
                              final qty = double.tryParse(quantity.text.trim());
                              if (warehouse == null ||
                                  qty == null ||
                                  !qty.isFinite ||
                                  qty <= 0) {
                                return;
                              }
                              final qtyKg = unit == MassUnit.ton
                                  ? qty * 1000
                                  : qty;
                              if (qtyKg > currentQuantityKg) {
                                PernitFeedback.error(
                                  context,
                                  l10n.productionAdjustExceedsAvailable,
                                );
                                return;
                              }
                              Navigator.pop(
                                dialogContext,
                                SiloWarehouseReturnDraft(
                                  warehouse: warehouse!.id,
                                  storageSilo: storageSilo,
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
              ],
            ),
          ),
        ),
      ),
    ),
  );
  final result = await Navigator.of(context).push(route);
  await route.completed;
  quantity.dispose();
  reason.dispose();
  return result;
}
