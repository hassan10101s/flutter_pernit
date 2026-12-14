import 'generated/app_localizations.dart';
import '../errors/failure.dart';
import '../errors/failure_code.dart';

class FailureMessageLocalizer {
  const FailureMessageLocalizer._();

  static String messageForFailure(AppLocalizations l10n, Failure failure) {
    if (failure.messageKey == 'failureSessionExpired') {
      return messageFor(l10n, failure.messageKey);
    }

    final receivingMessage = messageForServerCode(l10n, failure.serverCode);
    if (receivingMessage != null) {
      return receivingMessage;
    }

    final serverMessage = _serverMessageFor(failure);
    if (serverMessage != null &&
        failure.code != FailureCode.unauthorized &&
        failure.code != FailureCode.server) {
      return serverMessage;
    }

    return messageFor(l10n, failure.messageKey);
  }

  static String? messageForServerCode(
    AppLocalizations l10n,
    String? serverCode,
  ) {
    return switch (serverCode) {
      'inventory.weight_already_recorded' => l10n.qcAlready,
      'inventory.weight_outside_tolerance' => l10n.qcTol,
      'quality.weight_above_accepted_quantity' => l10n.qcAbove,
      'inventory.purchase_order_quantity_exceeded' => l10n.qcLimit,
      'inventory.raw_storage_silo_material_mismatch' => l10n.qcDifferent,
      'inventory.raw_storage_silo_capacity_exceeded' => l10n.qcCapacity,
      'request.idempotency_conflict' => l10n.qcRetry,
      'request.idempotency_in_progress' => l10n.qcBusy,
      'production.receiving_quality_acceptance_required' =>
        l10n.failureReceivingQualityAcceptanceRequired,
      'production.receiving_step_out_of_order' =>
        l10n.failureReceivingStepOutOfOrder,
      'production.vehicle_release_blocked' => l10n.failureVehicleReleaseBlocked,
      'production.receiving_locked_after_vehicle_exit' =>
        l10n.failureReceivingLockedAfterVehicleExit,
      _ => null,
    };
  }

  static String messageFor(AppLocalizations l10n, String messageKey) {
    return switch (messageKey) {
      'failureNetwork' => l10n.failureNetwork,
      'failureUnauthorized' => l10n.failureUnauthorized,
      'failureSessionExpired' => l10n.failureSessionExpired,
      'failureForbidden' => l10n.failureForbidden,
      'failureValidation' => l10n.failureValidation,
      'failureServer' => l10n.failureServer,
      'failureTimeout' => l10n.failureTimeout,
      'failureNotFound' => l10n.failureNotFound,
      'failureConflict' => l10n.failureConflict,
      'failureConfigurationMissing' => l10n.failureConfigurationMissing,
      _ => l10n.failureUnknown,
    };
  }

  static String? _serverMessageFor(Failure failure) {
    final nonFieldMessage = failure.nonFieldErrors.firstOrNull;
    if (nonFieldMessage != null && nonFieldMessage.trim().isNotEmpty) {
      return nonFieldMessage.trim();
    }

    for (final entry in failure.fieldErrors.entries) {
      final message = entry.value.firstOrNull;
      if (message != null && message.trim().isNotEmpty) {
        return '${entry.key}: ${message.trim()}';
      }
    }

    return null;
  }
}
