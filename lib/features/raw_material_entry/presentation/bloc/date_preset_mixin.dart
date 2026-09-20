import '../../domain/entities/raw_material_entry.dart';

mixin DatePresetMixin {
  RawMaterialEntryDatePreset _datePreset = RawMaterialEntryDatePreset.all;
  DateTime? createdAfter;
  DateTime? createdBefore;

  RawMaterialEntryDatePreset get datePreset => _datePreset;

  Future<void> selectDatePreset(RawMaterialEntryDatePreset preset) {
    _datePreset = preset;
    final now = DateTime.now();
    switch (preset) {
      case RawMaterialEntryDatePreset.all:
        createdAfter = null;
        createdBefore = null;
      case RawMaterialEntryDatePreset.last24Hours:
        createdAfter = now.subtract(const Duration(hours: 24));
        createdBefore = now;
      case RawMaterialEntryDatePreset.yesterday:
        final today = DateTime(now.year, now.month, now.day);
        createdAfter = today.subtract(const Duration(days: 1));
        createdBefore = today;
      case RawMaterialEntryDatePreset.custom:
        break;
    }
    return reload();
  }

  Future<void> selectCustomDateRange(DateTime start, DateTime end) {
    _datePreset = RawMaterialEntryDatePreset.custom;
    createdAfter = DateTime(start.year, start.month, start.day);
    createdBefore = DateTime(
      end.year,
      end.month,
      end.day,
    ).add(const Duration(days: 1));
    return reload();
  }

  Future<void> reload();
}
