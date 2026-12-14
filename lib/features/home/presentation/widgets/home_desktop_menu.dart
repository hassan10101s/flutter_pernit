import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/tokens/pernit_font_weights.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/entities/home_menu_section.dart';

class HomeDesktopMenu extends StatelessWidget {
  final List<HomeMenuSection> sections;
  final int selectedIndex;
  final bool isLoggingOut;
  final String Function(HomeMenuSection section) labelForSection;
  final IconData Function(HomeMenuSection section) iconForSection;
  final ValueChanged<int> onSelected;
  final VoidCallback onLogout;

  const HomeDesktopMenu({
    super.key,
    required this.sections,
    required this.selectedIndex,
    required this.isLoggingOut,
    required this.labelForSection,
    required this.iconForSection,
    required this.onSelected,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: 276.w.clamp(244, 304).toDouble(),
      color: PernitColors.surface,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _MenuBrand(),
          verticalSpace(18),
          Expanded(
            child: ListView.separated(
              itemCount: sections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final section = sections[index];
                return _DesktopMenuItem(
                  icon: iconForSection(section),
                  label: labelForSection(section),
                  selected: index == selectedIndex,
                  onTap: () => onSelected(index),
                );
              },
            ),
          ),
          verticalSpace(12),
          _MenuLogoutButton(
            isLoggingOut: isLoggingOut,
            label: l10n.homeLogoutTooltip,
            onPressed: isLoggingOut ? null : onLogout,
          ),
        ],
      ),
    );
  }
}

class _MenuBrand extends StatelessWidget {
  const _MenuBrand();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PernitColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PernitColors.primary.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: PernitColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.grid_view_rounded,
              color: PernitColors.surface,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.appTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 17.sp.clamp(15, 19).toDouble(),
                color: PernitColors.primaryDark,
                fontWeight: PernitFontWeights.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DesktopMenuItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? PernitColors.primary : PernitColors.textMuted;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: PernitColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: selected
                  ? PernitColors.primarySurface
                  : PernitColors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? PernitColors.primary.withValues(alpha: 0.18)
                    : PernitColors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: foreground, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp.clamp(12, 16).toDouble(),
                      color: selected
                          ? PernitColors.textStrong
                          : PernitColors.textMuted,
                      fontWeight: PernitFontWeights.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuLogoutButton extends StatelessWidget {
  final bool isLoggingOut;
  final String label;
  final VoidCallback? onPressed;

  const _MenuLogoutButton({
    required this.isLoggingOut,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return PernitButton(
      label: label,
      icon: Icons.logout_rounded,
      isLoading: isLoggingOut,
      onPressed: onPressed,
      variant: PernitButtonVariant.outlined,
      tone: PernitButtonTone.danger,
      height: 44,
    );
  }
}
