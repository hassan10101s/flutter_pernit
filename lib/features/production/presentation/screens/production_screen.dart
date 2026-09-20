import 'package:flutter/material.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/routes.dart';
import '../../../../design_system/cards/pernit_menu_card.dart';
import '../../../../design_system/widgets/pernit_panel_header.dart';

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
          icon: Icons.inventory_2_outlined,
          title: l10n.productionMaterialsTitle,
          subtitle: l10n.productionNoMaterials,
          onTap: () => Navigator.pushNamed(context, Routes.productionMaterials),
        ),
        verticalSpace(12),
        PernitMenuCard(
          icon: Icons.play_circle_outlined,
          title: l10n.productionCurrentTitle,
          subtitle: l10n.productionCurrentEmpty,
          onTap: () => Navigator.pushNamed(context, Routes.productionCurrent),
        ),
        verticalSpace(12),
        PernitMenuCard(
          icon: Icons.tune_outlined,
          title: l10n.productionStatusTitle,
          subtitle: l10n.productionReserveMaterials,
          onTap: () => Navigator.pushNamed(context, Routes.productionStatus),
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
          icon: Icons.precision_manufacturing_rounded,
          title: l10n.prodLinesTitle,
          subtitle: l10n.prodLinesSubtitle,
          onTap: () => Navigator.pushNamed(context, Routes.productionLines),
        ),
      ],
    );
  }
}
