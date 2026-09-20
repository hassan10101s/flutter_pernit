import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../domain/entities/order_lookup.dart';
import '../../domain/entities/purchase_order_query.dart';
import '../bloc/purchase_list_cubit.dart';
import 'helpers.dart';

class PurchaseAdvancedFiltersSheet extends StatefulWidget {
  const PurchaseAdvancedFiltersSheet({super.key});

  @override
  State<PurchaseAdvancedFiltersSheet> createState() => _PurchaseAdvancedFiltersSheetState();
}

class _PurchaseAdvancedFiltersSheetState extends State<PurchaseAdvancedFiltersSheet> {
  final _createdAfter = TextEditingController();
  final _createdBefore = TextEditingController();
  final _expectedAfter = TextEditingController();
  final _expectedBefore = TextEditingController();
  OrderLookup? _supplier;
  String? _error;

  @override
  void initState() {
    super.initState();
    final query = context.read<PurchaseListCubit>().query;
    if (query.supplierId != null) {
      _supplier = OrderLookup(
        id: query.supplierId!,
        label: query.supplierId.toString(),
      );
    }
    _createdAfter.text = dateText(query.createdAfter);
    _createdBefore.text = dateText(query.createdBefore);
    _expectedAfter.text = dateText(query.expectedAfter);
    _expectedBefore.text = dateText(query.expectedBefore);
  }

  @override
  void dispose() {
    _createdAfter.dispose();
    _createdBefore.dispose();
    _expectedAfter.dispose();
    _expectedBefore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseListCubit>();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        14.h,
        16.w,
        16.h + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PernitSheetHeader(title: l10n.purchaseOrderAdvancedFilters),
            SizedBox(height: 12.h),
            PernitLookupAutocompleteField<int>(
              key: ValueKey(_supplier?.id),
              fetchItems: (query) async => (await cubit.searchSuppliers(
                query,
              )).map(lookupItem).toList(growable: false),
              selectedItem: _supplier == null ? null : lookupItem(_supplier!),
              onSelected: (item) => setState(() {
                _supplier = OrderLookup(id: item.value, label: item.label);
              }),
              onCleared: () => setState(() => _supplier = null),
              labelText: l10n.purchaseOrderSupplier,
              hintText: l10n.purchaseOrderSupplierHint,
              emptyText: l10n.commonNoResults,
              errorText: l10n.failureUnknown,
              loadingText: l10n.commonLoading,
              retryText: l10n.commonRetry,
            ),
            SizedBox(height: 10.h),
            _PurchaseDateFilterField(
              controller: _createdAfter,
              label: l10n.purchaseOrderCreatedAfter,
            ),
            SizedBox(height: 10.h),
            _PurchaseDateFilterField(
              controller: _createdBefore,
              label: l10n.purchaseOrderCreatedBefore,
            ),
            SizedBox(height: 10.h),
            _PurchaseDateFilterField(
              controller: _expectedAfter,
              label: l10n.purchaseOrderExpectedAfter,
            ),
            SizedBox(height: 10.h),
            _PurchaseDateFilterField(
              controller: _expectedBefore,
              label: l10n.purchaseOrderExpectedBefore,
            ),
            if (_error != null) ...[
              SizedBox(height: 8.h),
              Text(
                _error!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: PernitColors.danger),
              ),
            ],
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clear,
                    child: Text(l10n.purchaseOrderClearFilters),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: PernitButton(
                    label: l10n.commonFilter,
                    icon: Icons.filter_alt_outlined,
                    onPressed: _apply,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _apply() async {
    final dates = [
      readDate(_createdAfter.text),
      readDate(_createdBefore.text),
      readDate(_expectedAfter.text),
      readDate(_expectedBefore.text),
    ];
    final texts = [
      _createdAfter.text,
      _createdBefore.text,
      _expectedAfter.text,
      _expectedBefore.text,
    ];
    if ([
      for (var i = 0; i < texts.length; i++)
        if (texts[i].trim().isNotEmpty && dates[i] == null) i,
    ].isNotEmpty) {
      setState(() => _error = AppLocalizations.of(context)!.entryInvalidDate);
      return;
    }
    final cubit = context.read<PurchaseListCubit>();
    final current = cubit.query;
    await cubit.applyFilters(
      PurchaseOrderQuery(
        search: current.search,
        status: current.status,
        isClosed: current.isClosed,
        includeClosed: current.includeClosed,
        supplierId: _supplier?.id,
        createdAfter: dates[0],
        createdBefore: dates[1],
        expectedAfter: dates[2],
        expectedBefore: dates[3],
        ordering: current.ordering,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _clear() async {
    final cubit = context.read<PurchaseListCubit>();
    final current = cubit.query;
    await cubit.applyFilters(
      PurchaseOrderQuery(
        search: current.search,
        status: current.status,
        isClosed: current.isClosed,
        includeClosed: current.includeClosed,
        ordering: current.ordering,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }
}

class _PurchaseDateFilterField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const _PurchaseDateFilterField({
    required this.controller,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.datetime,
      decoration: InputDecoration(
        labelText: label,
        hintText: AppLocalizations.of(context)!.purchaseOrderExpectedDateHint,
        prefixIcon: const Icon(Icons.event_outlined),
      ),
    );
  }
}

Future<void> showPurchaseAdvancedFilters(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: context.read<PurchaseListCubit>(),
      child: const PurchaseAdvancedFiltersSheet(),
    ),
  );
}
