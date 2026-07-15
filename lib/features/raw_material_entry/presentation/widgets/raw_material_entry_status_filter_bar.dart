import 'package:flutter/material.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_filter_chip_button.dart';
import '../../domain/entities/raw_material_entry.dart';

class RawMaterialEntryStatusFilterBar extends StatelessWidget {
  final RawMaterialEntryStatus? selectedStatus;
  final RawMaterialEntryDatePreset selectedDatePreset;
  final ValueChanged<RawMaterialEntryStatus?> onStatusSelected;
  final ValueChanged<RawMaterialEntryDatePreset> onDatePresetSelected;
  final VoidCallback onCustomDateSelected;

  const RawMaterialEntryStatusFilterBar({
    super.key,
    required this.selectedStatus,
    required this.selectedDatePreset,
    required this.onStatusSelected,
    required this.onDatePresetSelected,
    required this.onCustomDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: 118,
      color: PernitColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 58,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                PernitFilterChipButton(
                  label: l10n.entryAllStatuses,
                  selected: selectedStatus == null,
                  onPressed: () => onStatusSelected(null),
                  darkWhenSelected: true,
                  minWidth: 56.98,
                ),
                const SizedBox(width: 3),
                PernitFilterChipButton(
                  label: l10n.entryPendingFilter,
                  selected:
                      selectedStatus != null &&
                      selectedStatus != RawMaterialEntryStatus.approved &&
                      selectedStatus != RawMaterialEntryStatus.rejected,
                  onPressed: () =>
                      onStatusSelected(RawMaterialEntryStatus.labPending),
                  minWidth: 122,
                ),
                const SizedBox(width: 3),
                PernitFilterChipButton(
                  label: l10n.entryApprovedFilter,
                  selected: selectedStatus == RawMaterialEntryStatus.approved,
                  onPressed: () =>
                      onStatusSelected(RawMaterialEntryStatus.approved),
                  minWidth: 116.59,
                ),
                const SizedBox(width: 3),
                PernitFilterChipButton(
                  label: l10n.entryRejectedFilter,
                  selected: selectedStatus == RawMaterialEntryStatus.rejected,
                  onPressed: () =>
                      onStatusSelected(RawMaterialEntryStatus.rejected),
                  minWidth: 115.08,
                ),
              ],
            ),
          ),
          RawMaterialDateFilterChips(
            selectedDatePreset: selectedDatePreset,
            onDatePresetSelected: onDatePresetSelected,
            onCustomDateSelected: onCustomDateSelected,
          ),
        ],
      ),
    );
  }
}

class RawMaterialDateFilterChips extends StatelessWidget {
  final RawMaterialEntryDatePreset selectedDatePreset;
  final ValueChanged<RawMaterialEntryDatePreset> onDatePresetSelected;
  final VoidCallback onCustomDateSelected;

  const RawMaterialDateFilterChips({
    super.key,
    required this.selectedDatePreset,
    required this.onDatePresetSelected,
    required this.onCustomDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(2, 6, 0, 6),
        children: [
          _chip(
            label: l10n.entryAllDates,
            preset: RawMaterialEntryDatePreset.all,
            darkWhenSelected: true,
          ),
          const SizedBox(width: 11),
          _chip(
            label: l10n.entryLast24Hours,
            preset: RawMaterialEntryDatePreset.last24Hours,
          ),
          const SizedBox(width: 11),
          _chip(
            label: l10n.entryYesterday,
            preset: RawMaterialEntryDatePreset.yesterday,
          ),
          const SizedBox(width: 11),
          PernitFilterChipButton(
            label: l10n.entryCustomDate,
            selected: selectedDatePreset == RawMaterialEntryDatePreset.custom,
            onPressed: onCustomDateSelected,
            minWidth: 135,
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required RawMaterialEntryDatePreset preset,
    bool darkWhenSelected = false,
  }) {
    return PernitFilterChipButton(
      label: label,
      selected: selectedDatePreset == preset,
      onPressed: () => onDatePresetSelected(preset),
      darkWhenSelected: darkWhenSelected,
      minWidth: 92,
    );
  }
}
