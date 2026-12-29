import 'package:flutter/material.dart';
import '../../../../design_system/forms/pernit_search_field.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';

class InventorySummary extends StatelessWidget {
  final Widget? trailing;
  final String count;
  final DateTime? lastLoaded;
  final String? warning;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final String? searchHint;
  final VoidCallback? onFilterPressed;
  final int activeFilterCount;

  const InventorySummary({
    super.key,
    this.trailing,
    required this.count,
    required this.lastLoaded,
    this.warning,
    this.searchController,
    this.onSearchChanged,
    this.searchHint,
    this.onFilterPressed,
    this.activeFilterCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final compact =
        MediaQuery.sizeOf(context).width < 520 ||
        MediaQuery.textScalerOf(context).scale(11) > 14;
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: PernitColors.primaryDark,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count,
        style: text.labelSmall?.copyWith(
          color: PernitColors.textInverse,
          fontSize: 11,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: PernitSearchField(
                  controller: searchController,
                  onSearch: (value) => onSearchChanged?.call(value),
                  debounceDuration: Duration.zero,
                  padding: EdgeInsets.zero,
                  hintText:
                      searchHint ?? AppLocalizations.of(context)!.commonSearch,
                ),
              ),
              ?trailing,
              if (onFilterPressed != null) ...[
                const SizedBox(width: 6),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      height: 48,
                      width: 48,
                      child: OutlinedButton(
                        onPressed: onFilterPressed,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(
                            color: activeFilterCount > 0
                                ? PernitColors.primaryDark
                                : PernitColors.borderMuted,
                          ),
                          backgroundColor: activeFilterCount > 0
                              ? PernitColors.primarySurface
                              : PernitColors.surface,
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          size: 20,
                          color: activeFilterCount > 0
                              ? PernitColors.primaryDark
                              : PernitColors.textMuted,
                        ),
                      ),
                    ),
                    if (activeFilterCount > 0)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: PernitColors.primaryDark,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$activeFilterCount',
                            style: text.labelSmall?.copyWith(
                              color: PernitColors.textInverse,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (!compact) ...[
                const SizedBox(width: 6),
                Flexible(child: badge),
              ],
            ],
          ),
          if (compact)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: badge,
              ),
            ),
          if (warning case final message?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                message,
                style: text.bodySmall?.copyWith(color: PernitColors.amberDark),
              ),
            ),
        ],
      ),
    );
  }
}

class StockQuantities extends StatelessWidget {
  final String total;
  final String available;
  final String reserved;
  const StockQuantities({
    super.key,
    required this.total,
    required this.available,
    required this.reserved,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, value, ink) in [
          (l10n.inventoryTotal, total, PernitColors.primaryDark),
          (l10n.inventoryAvailable, available, PernitColors.successInk),
          (l10n.inventoryReserved, reserved, PernitColors.primaryDark),
        ])
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: text.bodySmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: text.bodyMedium?.copyWith(
                    color: ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class InventoryDetail extends StatelessWidget {
  final String label;
  final Color color;
  const InventoryDetail({
    super.key,
    required this.label,
    this.color = PernitColors.textMuted,
  });
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
  );
}
