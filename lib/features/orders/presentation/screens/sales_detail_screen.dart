import 'package:flutter/material.dart';

import '../../../../core/helpers/display_decimal.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/permissions.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../../design_system/widgets/pernit_action_icon_button.dart';
import '../../../../design_system/widgets/pernit_floating_action_button.dart';
import '../../domain/entities/sales_order_detail.dart';
import '../bloc/sales_detail_cubit.dart';
import '../bloc/order_details_state.dart';
import '../widgets/helpers.dart';
import '../widgets/entity_card.dart';
import '../widgets/orders_list_body.dart';
import '../widgets/sales_detail_sheet.dart';

class SalesDetailScreen extends StatelessWidget {
  final int orderId;

  const SalesDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SalesDetailCubit>()..load(orderId),
      child: _SalesDetailView(orderId: orderId),
    );
  }
}

class _SalesDetailView extends StatelessWidget {
  final int orderId;

  const _SalesDetailView({required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SalesDetailCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.salesOrdersTitle)),
      floatingActionButton: hasPermission(Permissions.addSalesOrderDetail)
          ? PernitFloatingActionButton(
              heroTag: 'sales-detail-create',
              tooltip: l10n.salesOrderDetailCreate,
              onPressed: () => showSalesDetailSheet(context, orderId: orderId),
              icon: Icons.add_rounded,
            )
          : null,
      body: BlocConsumer<SalesDetailCubit, OrderDetailsState<SalesOrderDetail>>(
        listener: (context, state) {
          if (state.failure != null) {
            showFailure(context, state.failure!);
          }
        },
        builder: (context, state) => DetailsBody<SalesOrderDetail>(
          state: state,
          emptyText: l10n.salesOrderDetailNoItems,
          onRefresh: () => cubit.load(orderId),
          onLoadMore: cubit.loadMore,
          itemBuilder: (detail) =>
              _SalesDetailTile(detail: detail, orderId: orderId),
        ),
      ),
    );
  }
}

class _SalesDetailTile extends StatelessWidget {
  final SalesOrderDetail detail;
  final int orderId;

  const _SalesDetailTile({required this.detail, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SalesDetailCubit>();
    return EntityCard(
      title: detail.productName,
      subtitle:
          '${l10n.salesOrderDetailQuantity}: ${displayCompactDecimal(detail.quantity)} ${l10n.ton}',
      leading: Icons.inventory_outlined,
      footer: [
        SmallInfo(
          '${l10n.salesOrderLoadedQuantity}: ${displayCompactDecimal(detail.loadedQuantity)} ${l10n.ton}',
        ),
        if (detail.priceUnit != null)
          SmallInfo(
            '${l10n.salesInvoiceUnitPrice}: ${displayCompactDecimal(detail.priceUnit!)}',
          ),
      ],
      trailing: [
        if (hasPermission(Permissions.changeSalesOrderDetail))
          PernitActionIconButton(
            tooltip: l10n.screenEditAction,
            onPressed: () =>
                showSalesDetailSheet(context, orderId: orderId, detail: detail),
            icon: Icons.edit_outlined,
          ),
        if (hasPermission(Permissions.deleteSalesOrderDetail))
          PernitActionIconButton(
            tooltip: l10n.screenDeleteAction,
            onPressed: () async {
              if (await confirm(context, l10n.salesOrderDetailDeleteConfirm)) {
                await cubit.delete(detail.id);
              }
            },
            icon: Icons.delete_outline,
          ),
      ],
    );
  }
}
