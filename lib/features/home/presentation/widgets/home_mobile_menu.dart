import 'package:flutter/material.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/tokens/pernit_font_weights.dart';
import '../../domain/entities/home_menu_section.dart';

class HomeMobileMenu extends StatelessWidget {
  final List<HomeMenuSection> sections;
  final int selectedIndex;
  final String Function(HomeMenuSection section) labelForSection;
  final IconData Function(HomeMenuSection section) iconForSection;
  final ValueChanged<int> onSelected;

  const HomeMobileMenu({
    super.key,
    required this.sections,
    required this.selectedIndex,
    required this.labelForSection,
    required this.iconForSection,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (sections.length < 2) return const SizedBox.shrink();
    final overflow = sections.length > 4;
    final count = overflow ? 3 : sections.length;
    final all = AppLocalizations.of(context)!.allSections;
    return Material(
      color: PernitColors.surface,
      shape: const Border(top: BorderSide(color: PernitColors.borderMuted)),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var i = 0; i < count; i++)
              _MobileMenuItem(
                icon: iconForSection(sections[i]),
                label: labelForSection(sections[i]),
                selected: i == selectedIndex,
                onTap: () => onSelected(i),
              ),
            if (overflow)
              _MobileMenuItem(
                icon: Icons.apps_rounded,
                label: all,
                selected: selectedIndex >= count,
                onTap: () => _showSections(context, all),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSections(BuildContext context, String title) async {
    final choice = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (context) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .78,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PernitSheetHeader(title: title),
                const Divider(),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: sections.length,
                    itemBuilder: (context, i) => ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      selected: selectedIndex == i,
                      selectedTileColor: PernitColors.primarySurface,
                      leading: Icon(iconForSection(sections[i])),
                      title: Text(labelForSection(sections[i])),
                      trailing: selectedIndex == i
                          ? const Icon(Icons.check_rounded)
                          : null,
                      onTap: () => Navigator.pop(context, i),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (context.mounted && choice != null) onSelected(choice);
  }
}

class _MobileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MobileMenuItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? PernitColors.primary : PernitColors.textMuted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 52,
                  height: 30,
                  decoration: BoxDecoration(
                    color: selected
                        ? PernitColors.primarySurface
                        : PernitColors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: foreground, size: 22),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: PernitFontWeights.bold,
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
