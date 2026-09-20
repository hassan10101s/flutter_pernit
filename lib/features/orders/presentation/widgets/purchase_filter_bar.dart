import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../domain/entities/purchase_order.dart';
import '../bloc/purchase_list_cubit.dart';
import '../bloc/orders_list_state.dart';
import 'helpers.dart';
import 'purchase_filter_sheet.dart';

class PurchaseFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const PurchaseFilterBar({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseListCubit>();
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              labelText: l10n.commonSearch,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        searchController.clear();
                        onSearchChanged('');
                      },
                      icon: const Icon(Icons.clear_rounded),
                    ),
            ),
          ),
          SizedBox(height: 8.h),
          BlocBuilder<PurchaseListCubit, OrdersListState<PurchaseOrder>>(
            builder: (context, _) {
              final query = cubit.query;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.purchaseOrderAll),
                      selected: query.isClosed == null,
                      onSelected: (_) => cubit.setClosed(null),
                    ),
                    SizedBox(width: 6.w),
                    ChoiceChip(
                      label: Text(l10n.purchaseOrderOpen),
                      selected: query.isClosed == false,
                      onSelected: (_) => cubit.setClosed(false),
                    ),
                    SizedBox(width: 6.w),
                    ChoiceChip(
                      label: Text(l10n.purchaseOrderClosed),
                      selected: query.isClosed == true,
                      onSelected: (_) => cubit.setClosed(true),
                    ),
                    for (final status in const [
                      'draft',
                      'ordered',
                      'received',
                      'cancelled',
                    ]) ...[
                      SizedBox(width: 6.w),
                      FilterChip(
                        label: Text(purchaseStatusLabel(l10n, status)),
                        selected: query.status == status,
                        onSelected: (selected) =>
                            cubit.setStatus(selected ? status : null),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          SizedBox(height: 6.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => showPurchaseAdvancedFilters(context),
              icon: const Icon(Icons.tune_rounded),
              label: Text(l10n.purchaseOrderAdvancedFilters),
            ),
          ),
        ],
      ),
    );
  }
}
