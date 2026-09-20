import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../domain/entities/order_lookup.dart';
import '../../domain/entities/purchase_order_detail.dart';
import '../../domain/entities/purchase_order_detail_draft.dart';
import '../bloc/purchase_detail_cubit.dart';
import 'helpers.dart';

class PurchaseDetailSheet extends StatefulWidget {
  final int orderId;
  final PurchaseOrderDetail? detail;

  const PurchaseDetailSheet({super.key, required this.orderId, this.detail});

  @override
  State<PurchaseDetailSheet> createState() => _PurchaseDetailSheetState();
}

class _PurchaseDetailSheetState extends State<PurchaseDetailSheet> {
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  OrderLookup? _rawMaterial;
  OrderLookup? _unit;

  @override
  void initState() {
    super.initState();
    final detail = widget.detail;
    if (detail != null) {
      _rawMaterial = OrderLookup(
        id: detail.rawMaterialId,
        label: detail.rawMaterialName,
      );
      _unit = OrderLookup(id: detail.unitId, label: detail.unitName);
      _quantityController.text = detail.quantity;
      _priceController.text = detail.priceUnit ?? '';
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.detail != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        12.h,
        16.w,
        16.h + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PernitSheetHeader(
              title: isEdit ? l10n.purchaseOrderDetailEdit : l10n.purchaseOrderDetailCreate,
            ),
            PernitLookupAutocompleteField<int>(
              fetchItems: (query) async {
                final items = await context
                    .read<PurchaseDetailCubit>()
                    .searchRawMaterials(query);
                return items.map(lookupItem).toList(growable: false);
              },
              selectedItem: _rawMaterial == null ? null : lookupItem(_rawMaterial!),
              onSelected: (item) => setState(
                () => _rawMaterial = OrderLookup(id: item.value, label: item.label),
              ),
              onCleared: () => setState(() => _rawMaterial = null),
              labelText: l10n.purchaseOrderDetailRawMaterial,
              hintText: l10n.purchaseOrderDetailRawMaterialHint,
              emptyText: l10n.commonNoResults,
              errorText: l10n.failureUnknown,
              loadingText: l10n.commonLoading,
              retryText: l10n.commonRetry,
            ),
            SizedBox(height: 12.h),
            PernitLookupAutocompleteField<int>(
              fetchItems: (query) async {
                final items = await context
                    .read<PurchaseDetailCubit>()
                    .searchUnits(query);
                return items.map(lookupItem).toList(growable: false);
              },
              selectedItem: _unit == null ? null : lookupItem(_unit!),
              onSelected: (item) => setState(
                () => _unit = OrderLookup(id: item.value, label: item.label),
              ),
              onCleared: () => setState(() => _unit = null),
              labelText: l10n.purchaseOrderDetailUnit,
              hintText: l10n.purchaseOrderDetailUnitHint,
              emptyText: l10n.commonNoResults,
              errorText: l10n.failureUnknown,
              loadingText: l10n.commonLoading,
              retryText: l10n.commonRetry,
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _quantityController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
              ],
              decoration: InputDecoration(
                labelText: l10n.purchaseOrderDetailQuantity,
                hintText: l10n.purchaseOrderDetailQuantityHint,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
              ],
              decoration: InputDecoration(
                labelText: l10n.purchaseOrderDetailPriceUnit,
                hintText: l10n.purchaseOrderDetailPriceUnitHint,
              ),
            ),
            SizedBox(height: 18.h),
            PernitButton(
              label: l10n.screenSaveAction,
              icon: Icons.save_outlined,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final rawMaterial = _rawMaterial;
    final unit = _unit;
    if (rawMaterial == null || unit == null || _quantityController.text.trim().isEmpty) {
      showText(context, AppLocalizations.of(context)!.commonFieldRequired, tone: PernitFeedbackTone.error);
      return;
    }
    final ok = await context.read<PurchaseDetailCubit>().save(
      detailId: widget.detail?.id,
      draft: PurchaseOrderDetailDraft(
        purchaseOrderId: widget.orderId,
        rawMaterialId: rawMaterial.id,
        unitId: unit.id,
        quantity: _quantityController.text,
        priceUnit: _priceController.text,
      ),
    );
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }
}

Future<void> showPurchaseDetailSheet(
  BuildContext context, {
  required int orderId,
  PurchaseOrderDetail? detail,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: context.read<PurchaseDetailCubit>(),
      child: PurchaseDetailSheet(orderId: orderId, detail: detail),
    ),
  );
}
