import 'package:flutter/material.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/widgets/pernit_actor_name.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../domain/entities/raw_material_entry.dart';

class RawMaterialEntryCard extends StatelessWidget {
  final RawMaterialEntry entry;

  const RawMaterialEntryCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      constraints: const BoxConstraints(minHeight: 254),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PernitColors.borderSoft),
        boxShadow: const [
          BoxShadow(
            color: PernitColors.shadowSoft,
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        entry.rawMaterialName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: PernitColors.textInk,
                          fontSize: 18,
                          height: 28 / 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    PernitStatusBadge(
                      label: _designStatusLabel(l10n, entry.status),
                      tone: _statusBadgeTone(entry.status),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                _CardMetaRow(entry: entry, l10n: l10n),
                const SizedBox(height: 10),
                _InfoGrid(entry: entry, l10n: l10n),
              ],
            ),
          ),
          const Divider(height: 1, color: PernitColors.borderSoft),
          Container(
            color: PernitColors.background,
            padding: const EdgeInsets.fromLTRB(0, 6, 0, 9),
            child: _ProgressStepper(entry: entry, l10n: l10n),
          ),
        ],
      ),
    );
  }
}

class _CardMetaRow extends StatelessWidget {
  final RawMaterialEntry entry;
  final AppLocalizations l10n;

  const _CardMetaRow({required this.entry, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.entryDateFormat(
              l10n.entryDateLabel,
              l10n.entryMetaSeparator,
              _figmaDate(entry.createdAt),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _metaStyle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n.entryIdFormat(
              l10n.entryIdLabel,
              l10n.entryMetaSeparator,
              entry.entryCode,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _metaStyle,
          ),
        ),
      ],
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final RawMaterialEntry entry;
  final AppLocalizations l10n;

  const _InfoGrid({required this.entry, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 66,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _InfoColumn(
              label: l10n.entrySupplier,
              value: entry.supplierName ?? l10n.entryNoSupplier,
              withLeadingBorder: true,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoTinyLabel(label: l10n.entryVehicleNo),
                _InfoTinyValue(value: entry.vehicleNo ?? '-'),
                const SizedBox(height: 4),
                _InfoTinyLabel(label: l10n.entryDriver),
                _InfoTinyValue(value: entry.driverName ?? '-'),
              ],
            ),
          ),
          const SizedBox(width: 5),
          SizedBox(
            width: 94,
            child: _InfoColumn(
              label: l10n.entrySupplierWeight,
              value: _quantityValue(
                l10n,
                entry.quantityFromSupplier,
                entry.unitName,
              ),
              withLeadingBorder: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool withLeadingBorder;

  const _InfoColumn({
    required this.label,
    required this.value,
    this.withLeadingBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.only(start: withLeadingBorder ? 6 : 0),
      decoration: BoxDecoration(
        border: withLeadingBorder
            ? const Border(left: BorderSide(color: PernitColors.borderMuted))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoTinyLabel(label: label),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: PernitColors.textMuted,
              fontSize: 14,
              height: 20 / 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTinyLabel extends StatelessWidget {
  final String label;

  const _InfoTinyLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: PernitColors.textSubtle,
        fontSize: 10,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _InfoTinyValue extends StatelessWidget {
  final String value;

  const _InfoTinyValue({required this.value});

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: PernitColors.textMuted,
        fontSize: 9,
        height: 10 / 9,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    );
  }
}

class _ProgressStepper extends StatelessWidget {
  final RawMaterialEntry entry;
  final AppLocalizations l10n;

  const _ProgressStepper({required this.entry, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final activeIndex = _activeStepIndex(entry);
    final isRejected = entry.status == RawMaterialEntryStatus.rejected;
    final metadata = entry.metadata;
    final lastSample = metadata?.samplingHistory.lastOrNull;
    final lastQc = metadata?.qcHistory.lastOrNull;
    final sampleCount = metadata?.samplingHistory.length ?? 0;
    final qcStatus = lastQc?.qcStatus.trim();
    final decisionStatus =
        qcStatus == null || qcStatus.isEmpty || qcStatus == '-'
        ? isRejected
              ? 'rejected'
              : 'accepted'
        : qcStatus;
    final decisionTime =
        lastQc?.timestamp ??
        (entry.isQcDone || isRejected ? entry.updatedAt : null);
    final steps = [
      _StepInfo(
        label: l10n.cardStepperArrived,
        icon: Icons.local_shipping_outlined,
        detail: _arrivedDetail(l10n, entry),
        time: _stepDateTime(entry.createdAt),
        actorLabel: _actorLabel(l10n, entry.receivedByName, entry.receivedById),
      ),
      _StepInfo(
        label: l10n.cardStepperSampled,
        icon: Icons.science_outlined,
        detail: lastSample != null
            ? '${l10n.cardStepperBy(lastSample.takenBy)} - $sampleCount ${l10n.rawQualitySamplesCount(sampleCount)}'
            : entry.isSampled
            ? l10n.cardStepperCompleted
            : l10n.cardStepperPending,
        time: lastSample != null ? _stepDateTime(lastSample.takenAt) : '',
        // اسم آخذ العينة أسفل الخطوة مثل بطاقة الاستلام في المخزن.
        actorLabel: lastSample != null
            ? _actorLabel(l10n, lastSample.takenBy, lastSample.takenById)
            : entry.isSampled
            ? l10n.rawWorkflowActor
            : null,
      ),
      _StepInfo(
        label: l10n.cardStepperLab,
        icon: Icons.biotech_outlined,
        detail: entry.isLabDone
            ? l10n.cardStepperCompleted
            : l10n.cardStepperPending,
        time: entry.isLabDone ? _stepDateTime(entry.updatedAt) : '',
        actorLabel: entry.isLabDone ? l10n.rawWorkflowActor : null,
      ),
      _StepInfo(
        label: l10n.cardStepperDecision,
        icon: Icons.gavel_outlined,
        detail: lastQc != null
            ? '${_qcStatusLabel(l10n, decisionStatus)} - ${l10n.cardStepperBy(lastQc.checkedByName)}'
            : entry.isQcDone || isRejected
            ? _qcStatusLabel(l10n, decisionStatus)
            : l10n.cardStepperPending,
        time: _stepDateTime(decisionTime),
        // اسم متخذ قرار الجودة أسفل الخطوة مثل بطاقة الاستلام في المخزن.
        actorLabel:
            _actorLabel(l10n, lastQc?.checkedByName, null) ??
            (entry.isQcDone || isRejected ? l10n.rawWorkflowActor : null),
      ),
      _StepInfo(
        label: l10n.rawReceivingRecordStorage,
        icon: Icons.warehouse_outlined,
        detail: isRejected
            ? l10n.rawWorkflowNotApplicable
            : entry.warehouseEnteredAt != null
            ? entry.lotNo ?? l10n.rawReceivingStorageSuccess
            : entry.status == RawMaterialEntryStatus.approved
            ? l10n.rawReceivingAwaitingStorage
            : l10n.cardStepperPending,
        time: _stepDateTime(entry.warehouseEnteredAt),
        actorLabel: _actorLabel(
          l10n,
          entry.storageRecordedByName,
          entry.storageRecordedById,
        ),
      ),
      _StepInfo(
        label: l10n.rawWorkflowInventoryReceipt,
        icon: Icons.scale_outlined,
        detail: entry.isInStock
            ? l10n.rawWorkflowInventoryReceived
            : isRejected
            ? l10n.rawWorkflowNotApplicable
            : entry.warehouseEnteredAt != null
            ? l10n.rawWorkflowAwaitingWeight
            : l10n.cardStepperPending,
        time: _stepDateTime(entry.measuredAt),
        actorLabel: _actorLabel(l10n, entry.measuredByName, entry.measuredById),
      ),
      _StepInfo(
        label: l10n.cardStepperVehicleExit,
        icon: Icons.exit_to_app_rounded,
        detail: entry.vehicleExitedAt != null
            ? l10n.rawReceivingComplete
            : isRejected
            ? l10n.rawWorkflowNotApplicable
            : entry.measuredAt != null
            ? l10n.rawReceivingAwaitingRelease
            : l10n.cardStepperPending,
        time: _stepDateTime(entry.vehicleExitedAt),
        actorLabel: _actorLabel(
          l10n,
          entry.vehicleReleasedByName,
          entry.vehicleReleasedById,
        ),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final lastStepIndex = steps.length - 1;
        final contentWidth = constraints.maxWidth < 620
            ? 620.0
            : constraints.maxWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: contentWidth,
            // ارتفاع إضافي لسطر اسم المنفّذ أسفل كل خطوة.
            height: 118,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  left: 40,
                  right: 40,
                  top: 44,
                  child: Row(
                    children: [
                      if (activeIndex > 0)
                        Expanded(
                          flex: activeIndex.clamp(1, lastStepIndex),
                          child: Container(
                            height: 2,
                            color: isRejected
                                ? PernitColors.danger
                                : PernitColors.success,
                          ),
                        ),
                      if (activeIndex < lastStepIndex)
                        Expanded(
                          flex:
                              lastStepIndex -
                              activeIndex.clamp(0, lastStepIndex - 1),
                          child: Container(
                            height: 2,
                            color: isRejected
                                ? PernitColors.danger
                                : PernitColors.borderMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    for (var index = 0; index < steps.length; index += 1)
                      Expanded(
                        child: _StepperStep(
                          info: steps[index],
                          state: _stepVisualState(index, activeIndex, entry),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StepperStep extends StatelessWidget {
  final _StepInfo info;
  final _StepVisualState state;

  const _StepperStep({required this.info, required this.state});

  @override
  Widget build(BuildContext context) {
    final isGreen =
        state == _StepVisualState.completed ||
        state == _StepVisualState.activeGreen;
    final isRed = state == _StepVisualState.rejected;
    final circleFill = state == _StepVisualState.completed
        ? PernitColors.success
        : isRed
        ? PernitColors.danger
        : PernitColors.surface;
    final borderColor = isGreen
        ? PernitColors.success
        : isRed
        ? PernitColors.danger
        : PernitColors.borderMuted;
    final textColor = isRed
        ? PernitColors.textMuted
        : isGreen
        ? PernitColors.success
        : PernitColors.textSubtle;
    final iconColor = state == _StepVisualState.completed
        ? PernitColors.textInverse
        : isRed
        ? PernitColors.textInverse
        : borderColor;

    return Column(
      children: [
        Text(
          info.label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            height: 15 / 10,
            fontWeight: state == _StepVisualState.future
                ? FontWeight.w600
                : FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: circleFill,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
            boxShadow: [
              const BoxShadow(color: PernitColors.surface, spreadRadius: 4),
              if (state == _StepVisualState.activeGreen)
                const BoxShadow(
                  color: PernitColors.shadowSoft,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
            ],
          ),
          child: Icon(info.icon, size: 18, color: iconColor),
        ),
        const SizedBox(height: 3),
        Text(
          info.detail,
          maxLines: 1,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor,
            fontSize: 9,
            height: 12.5 / 9,
            fontWeight: state == _StepVisualState.activeGreen
                ? FontWeight.w700
                : FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
        if (info.actorLabel != null)
          PernitActorName(
            name: info.actorLabel!,
            style: const TextStyle(
              color: PernitColors.textSubtle,
              fontSize: 8,
              height: 9 / 8,
              fontWeight: FontWeight.w500,
            ),
          ),
        if (info.time.isNotEmpty)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              info.time,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: PernitColors.textSubtle,
                fontSize: 8,
                height: 9 / 8,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
              ),
            ),
          ),
      ],
    );
  }
}

class _StepInfo {
  final String label;
  final IconData icon;
  final String detail;
  final String time;
  final String? actorLabel;

  const _StepInfo({
    required this.label,
    required this.icon,
    required this.detail,
    required this.time,
    this.actorLabel,
  });
}

String _qcStatusLabel(AppLocalizations l10n, String status) {
  return switch (status) {
    'accepted' => l10n.cardStepperApproved,
    'rejected' => l10n.cardStepperRejected,
    'partial_rejected' => l10n.qualityDecisionPartial,
    'accepted_with_follow_up' => l10n.qualityDecisionFollowUp,
    _ => l10n.cardStepperApproved,
  };
}

enum _StepVisualState { completed, activeGreen, future, rejected }

PernitStatusBadgeTone _statusBadgeTone(RawMaterialEntryStatus status) {
  return switch (status) {
    RawMaterialEntryStatus.approved => PernitStatusBadgeTone.success,
    RawMaterialEntryStatus.rejected => PernitStatusBadgeTone.danger,
    _ => PernitStatusBadgeTone.pending,
  };
}

_StepVisualState _stepVisualState(
  int index,
  int activeIndex,
  RawMaterialEntry entry,
) {
  if (entry.status == RawMaterialEntryStatus.rejected) {
    return _StepVisualState.rejected;
  }
  if (entry.status == RawMaterialEntryStatus.approved && index == 3) {
    return _StepVisualState.completed;
  }
  if (entry.vehicleExitedAt != null && index == 6) {
    return _StepVisualState.completed;
  }
  if (index < activeIndex) {
    return _StepVisualState.completed;
  }
  if (index == activeIndex) {
    return _StepVisualState.activeGreen;
  }
  return _StepVisualState.future;
}

int _activeStepIndex(RawMaterialEntry entry) {
  if (entry.status == RawMaterialEntryStatus.approved) {
    if (entry.warehouseEnteredAt == null) return 4;
    if (entry.measuredAt == null) return 5;
    return 6;
  }
  return switch (entry.status) {
    RawMaterialEntryStatus.arrived => 0,
    RawMaterialEntryStatus.sampleTaken => 1,
    RawMaterialEntryStatus.labPending => 2,
    RawMaterialEntryStatus.qcPending => 3,
    RawMaterialEntryStatus.approved => 4,
    RawMaterialEntryStatus.rejected => 3,
  };
}

String _arrivedDetail(AppLocalizations l10n, RawMaterialEntry entry) {
  final name = entry.driverName ?? entry.supplierName;
  if (name == null || name.trim().isEmpty) {
    return l10n.cardStepperBy('-');
  }
  final firstName = name.trim().split(RegExp(r'\s+')).first;
  return l10n.cardStepperBy(firstName);
}

String _figmaDate(DateTime? date) {
  if (date == null) {
    return '-';
  }
  return '${date.month.toString().padLeft(2, '0')}/'
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.year.toString().padLeft(4, '0')}';
}

/// Step timestamp under each stepper circle, formatted like the
/// receiving-card steps: local `yyyy-MM-dd HH:mm` (date and time).
String _stepDateTime(DateTime? date) {
  if (date == null) {
    return '';
  }
  final local = date.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')} '
      '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

/// The person who performed a step. Prefer the server-provided full
/// name; fall back to the generic user label when only the id is known,
/// and hide the line entirely when nobody is recorded.
String? _actorLabel(AppLocalizations l10n, String? name, int? id) {
  final trimmed = name?.trim();
  if (trimmed != null && trimmed.isNotEmpty) return trimmed;
  return id != null ? l10n.rawWorkflowActor : null;
}

String _quantityValue(AppLocalizations l10n, double? value, String? unitName) {
  if (value == null) return '-';
  final normalized = value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
  return l10n.entryQuantityValue(
    normalized,
    unitName?.trim().isNotEmpty == true ? unitName! : '',
  );
}

String _designStatusLabel(
  AppLocalizations l10n,
  RawMaterialEntryStatus status,
) {
  return switch (status) {
    RawMaterialEntryStatus.approved => l10n.entryApprovedFilter,
    RawMaterialEntryStatus.rejected => l10n.entryRejectedFilter,
    _ => l10n.entryPendingFilter,
  };
}

const _metaStyle = TextStyle(
  color: PernitColors.textInk,
  fontSize: 12,
  height: 16 / 12,
  fontWeight: FontWeight.w400,
  letterSpacing: 0,
);
