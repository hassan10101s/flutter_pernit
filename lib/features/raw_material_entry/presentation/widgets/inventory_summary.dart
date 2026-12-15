import 'package:flutter/material.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';

class InventorySummary extends StatelessWidget {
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    style: text.bodyMedium,
                    decoration: InputDecoration(
                      hintText: searchHint ?? 'بحث...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon:
                          searchController != null &&
                              searchController!.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                searchController!.clear();
                                onSearchChanged?.call('');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: PernitColors.borderMuted,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: PernitColors.borderMuted,
                        ),
                      ),
                      filled: true,
                      fillColor: PernitColors.surface,
                    ),
                  ),
                ),
              ),
              if (onFilterPressed != null) ...[
                const SizedBox(width: 6),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      height: 42,
                      width: 42,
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
              const SizedBox(width: 6),
              Container(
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
              ),
            ],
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
