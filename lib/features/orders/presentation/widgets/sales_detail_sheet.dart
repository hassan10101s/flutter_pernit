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
import '../../domain/entities/sales_order_detail.dart';
import '../../domain/entities/sales_order_detail_draft.dart';
import '../bloc/sales_detail_cubit.dart';
import 'helpers.dart';

class SalesDetailSheet extends StatefulWidget {
  final int orderId;
  final SalesOrderDetail? detail;

  const SalesDetailSheet({super.key, required this.orderId, this.detail});

  @override
  State<SalesDetailSheet> createState() => _SalesDetailSheetState();
}

class _SalesDetailSheetState extends State<SalesDetailSheet> {
  final _quantityController = TextEditingController();
  final _loadedController = TextEditingController();
  final _priceController = TextEditingController();
  OrderLookup? _product;

  @override
  void initState() {
    super.initState();
    final detail = widget.detail;
    if (detail != null) {
      _product = OrderLookup(id: detail.productId, label: detail.productName);
      _quantityController.text = detail.quantity;
      _loadedController.text = detail.loadedQuantity;
      _priceController.text = detail.priceUnit ?? '';
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _loadedController.dispose();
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
              title: isEdit ? l10n.salesOrderDetailEdit : l10n.salesOrderDetailCreate,
            ),
            PernitLookupAutocompleteField<int>(
              fetchItems: (query) async {
                final items = await context
                    .read<SalesDetailCubit>()
                    .searchProducts(query);
                return items.map(lookupItem).toList(growable: false);
              },
              selectedItem: _product == null ? null : lookupItem(_product!),
              onSelected: (item) => setState(
                () => _product = OrderLookup(id: item.value, label: item.label),
              ),
              onCleared: () => setState(() => _product = null),
              labelText: l10n.salesOrderDetailProduct,
              hintText: l10n.salesOrderDetailProductHint,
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
                labelText: l10n.salesOrderDetailQuantity,
                hintText: l10n.salesOrderDetailQuantityHint,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _loadedController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
              ],
              decoration: InputDecoration(
                labelText: l10n.salesOrderLoadedQuantity,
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
                labelText: l10n.salesOrderDetailPriceUnit,
                hintText: l10n.salesOrderDetailPriceUnitHint,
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
    final product = _product;
    if (product == null || _quantityController.text.trim().isEmpty) {
      showText(context, AppLocalizations.of(context)!.commonFieldRequired, tone: PernitFeedbackTone.error);
      return;
    }
    final ok = await context.read<SalesDetailCubit>().save(
      detailId: widget.detail?.id,
      draft: SalesOrderDetailDraft(
        salesOrderId: widget.orderId,
        productId: product.id,
        quantity: _quantityController.text,
        loadedQuantity: _loadedController.text,
        priceUnit: _priceController.text,
      ),
    );
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }
}

Future<void> showSalesDetailSheet(
  BuildContext context, {
  required int orderId,
  SalesOrderDetail? detail,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: context.read<SalesDetailCubit>(),
      child: SalesDetailSheet(orderId: orderId, detail: detail),
    ),
  );
}
