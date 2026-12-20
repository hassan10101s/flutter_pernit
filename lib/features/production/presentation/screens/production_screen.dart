import 'package:flutter/material.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/routes.dart';
import '../../../../design_system/cards/pernit_menu_card.dart';
import '../../../../design_system/widgets/pernit_panel_header.dart';
import '../production_workflow_presentation.dart';
import 'widgets/silo_action_buttons.dart';

class ProductionScreen extends StatelessWidget {
  const ProductionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PernitPanelHeader(
          icon: Icons.factory_outlined,
          title: l10n.menuProduction,
          subtitle: l10n.productionScreensSubtitle,
        ),
        verticalSpace(16),
        PernitMenuCard(
          icon: Icons.list_alt_outlined,
          title: l10n.productionOrdersTitle,
          subtitle: l10n.productionOrdersSubtitle,
          onTap: () => Navigator.pushNamed(context, Routes.productionOrders),
        ),
        verticalSpace(12),
        PernitMenuCard(
          icon: Icons.play_circle_outlined,
          title: l10n.productionCurrentTitle,
          subtitle: l10n.productionActiveHint,
          onTap: () => Navigator.pushNamed(context, Routes.productionCurrent),
        ),
        verticalSpace(12),
        PernitMenuCard(
          icon: Icons.storage_rounded,
          title: l10n.silosTitle,
          subtitle: l10n.silosSubtitle,
          onTap: () => Navigator.pushNamed(context, Routes.productionSilos),
        ),
        verticalSpace(12),
        PernitMenuCard(
          icon: Icons.warehouse_outlined,
          title: l10n.packTitle,
          subtitle: l10n.packHint,
          onTap: () => Navigator.pushNamed(context, Routes.packingSilos),
        ),
        verticalSpace(12),
        if (hasSiloPermission('erpsystem.view_reworklot')) ...[
          PernitMenuCard(
            icon: Icons.recycling,
            title: l10n.prodReworkStock,
            subtitle: l10n.prodReworkHint,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MaterialOriginScreen(returned: false),
              ),
            ),
          ),
          verticalSpace(12),
        ],
        if (hasSiloPermission('erpsystem.view_inventoryproduct')) ...[
          PernitMenuCard(
            icon: Icons.assignment_return_outlined,
            title: l10n.prodReturnedStock,
            subtitle: l10n.prodReturnedHint,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MaterialOriginScreen(returned: true),
              ),
            ),
          ),
          verticalSpace(12),
        ],
        PernitMenuCard(
          icon: Icons.precision_manufacturing_rounded,
          title: l10n.prodLinesTitle,
          subtitle: l10n.prodLinesSubtitle,
          onTap: () => Navigator.pushNamed(context, Routes.productionLines),
        ),
      ],
    );
  }
}
