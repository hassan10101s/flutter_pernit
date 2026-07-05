import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/navigation_extensions.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/routes.dart';
import '../../../../design_system/cards/pernit_menu_card.dart';
import '../../../../design_system/widgets/pernit_panel_header.dart';

class QualityScreen extends StatelessWidget {
  const QualityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PernitPanelHeader(
            icon: Icons.verified_outlined,
            title: l10n.menuQuality,
            subtitle: l10n.qualityHubSubtitle,
          ),
          SizedBox(height: 16.h),
          PernitMenuCard(
            icon: Icons.inventory_2_outlined,
            title: l10n.qualityRawMaterialsTitle,
            subtitle: l10n.qualityRawMaterialsSubtitle,
            onTap: () => context.pushNamed(Routes.rawMaterialQuality),
          ),
          SizedBox(height: 16.h),
          PernitMenuCard(
            icon: Icons.factory_outlined,
            title: l10n.qualityProductionTitle,
            subtitle: l10n.qualityProductionSubtitle,
            onTap: () => context.pushNamed(Routes.productionQuality),
          ),
        ],
      ),
    );
  }
}
