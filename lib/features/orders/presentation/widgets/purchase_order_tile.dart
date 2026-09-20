import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/permissions.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../../design_system/widgets/pernit_action_icon_button.dart';
import '../../domain/entities/purchase_order.dart';
import '../bloc/purchase_list_cubit.dart';
import 'helpers.dart';
import 'entity_card.dart';

class PurchaseOrderTile extends StatelessWidget {
  final PurchaseOrder order;

  const PurchaseOrderTile({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseListCubit>();
    return EntityCard(
      title: order.supplierName,
      subtitle: dateText(order.expectedDate),
      leading: Icons.shopping_cart_outlined,
      trailing: [
        if (!order.isClosed && hasPermission(Permissions.changePurchaseOrder))
          PernitActionIconButton(
            tooltip: l10n.screenEditAction,
            onPressed: () async {
              final changed = await Navigator.pushNamed(
                context,
                Routes.purchaseOrderForm,
                arguments: order.id,
              );
              if (changed == true && context.mounted) {
                cubit.load();
              }
            },
            icon: Icons.edit_outlined,
          ),
        if (hasPermission(Permissions.deletePurchaseOrder))
          PernitActionIconButton(
            tooltip: l10n.screenDeleteAction,
            onPressed: () async {
              if (await confirm(context, l10n.purchaseOrderDeleteConfirm)) {
                if (context.mounted) await cubit.delete(order.id);
              }
            },
            icon: Icons.delete_outline,
          ),
      ],
      onTap: () async {
        final changed = await Navigator.pushNamed(
          context,
          Routes.purchaseOrderDetail,
          arguments: order.id,
        );
        if (changed == true && context.mounted) {
          cubit.load();
        }
      },
    );
  }
}
