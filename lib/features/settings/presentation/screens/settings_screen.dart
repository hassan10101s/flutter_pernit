import 'package:flutter/material.dart';
import 'quality_limits_screen.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/constants/permissions.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/routes.dart';
import '../../../../design_system/cards/pernit_menu_card.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../../design_system/widgets/pernit_panel_header.dart';
import '../widgets/settings_basics_section.dart';
import '../widgets/settings_units_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PernitPanelHeader(
          icon: Icons.settings_outlined,
          title: l10n.settingsTitle,
          subtitle: l10n.settingsSubtitle,
        ),
        verticalSpace(16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: PernitColors.primarySurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: PernitColors.primary.withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.admin_panel_settings_outlined,
                color: PernitColors.primary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.settingsAdminOnlyNote,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PernitColors.textMuted,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        verticalSpace(12),
        PernitMenuCard(
          icon: Icons.inventory_2_outlined,
          title: l10n.catalogProductsTitle,
          subtitle: l10n.catalogProductsSubtitle,
          onTap: () => Navigator.pushNamed(context, Routes.products),
        ),
        verticalSpace(10),
        PernitMenuCard(
          icon: Icons.functions_rounded,
          title: l10n.catalogFormulasTitle,
          subtitle: l10n.catalogFormulasSubtitle,
          onTap: () => Navigator.pushNamed(context, Routes.formulas),
        ),
        if (canSeeLimits(true) || canSeeLimits(false)) ...[
          verticalSpace(10),
          PernitMenuCard(
            icon: Icons.tune_rounded,
            title: Localizations.localeOf(context).languageCode == 'ar'
                ? 'اختبارات وحدود الجودة'
                : 'Quality specifications',
            subtitle: l10n.settingsAnalysisParameters,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const QualityLimitsScreen(),
              ),
            ),
          ),
        ],
        if (hasPermission(Permissions.addInventoryRawMaterial)) ...[
          verticalSpace(10),
          PernitMenuCard(
            icon: Icons.warehouse_outlined,
            title: l10n.rawStorageSiloCreate,
            subtitle: l10n.rawStorageSiloPurpose,
            onTap: () =>
                Navigator.pushNamed(context, Routes.rawStorageSiloForm),
          ),
        ],
        if (hasPermission(Permissions.viewProductionSilo)) ...[
          verticalSpace(10),
          PernitMenuCard(
            icon: Icons.factory_outlined,
            title: l10n.productionSiloSettingsTitle,
            subtitle: l10n.productionSiloPurpose,
            onTap: () => Navigator.pushNamed(context, Routes.productionSilos),
          ),
        ],
        verticalSpace(16),
        const SettingsUnitsSection(),
        verticalSpace(16),
        const SettingsBasicsSection(),
      ],
    );
  }
}
