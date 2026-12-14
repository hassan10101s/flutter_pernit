import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';

class InventorySummary extends StatelessWidget {
  final String count;
  final DateTime? lastLoaded;
  final String? warning;
  const InventorySummary({
    super.key,
    required this.count,
    required this.lastLoaded,
    this.warning,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: PernitColors.primaryDark,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  count,
                  style: text.titleSmall?.copyWith(
                    color: PernitColors.textInverse,
                  ),
                ),
                if (lastLoaded case final loaded?)
                  Text(
                    '${l10n.inventoryLastLoaded}: ${DateFormat('HH:mm').format(loaded)}',
                    style: text.bodySmall?.copyWith(
                      color: PernitColors.primarySurface,
                    ),
                  ),
              ],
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
