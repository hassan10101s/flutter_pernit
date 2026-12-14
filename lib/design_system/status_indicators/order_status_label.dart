import '../../core/localization/generated/app_localizations.dart';

String orderStatusLabel(AppLocalizations l10n, String status) =>
    switch (status) {
      'draft' => l10n.orderStatusDraft,
      'confirmed' => l10n.orderStatusConfirmed,
      'loading' => l10n.orderStatusLoading,
      'completed' => l10n.orderStatusCompleted,
      'partial' => l10n.orderStatusPartial,
      'cancelled' => l10n.orderStatusCancelled,
      'planned' => l10n.orderStatusPlanned,
      'partially_completed' => l10n.prodPartial,
      'aborted' => l10n.prodAborted,
      'reserved' => l10n.orderStatusReserved,
      'in_progress' => l10n.orderStatusInProgress,
      _ => status,
    };
