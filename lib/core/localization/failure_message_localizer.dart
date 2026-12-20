import 'generated/app_localizations.dart';
import 'validation_messages.dart';
import '../errors/failure.dart';
import '../errors/failure_code.dart';

class FailureMessageLocalizer {
  const FailureMessageLocalizer._();

  static String messageForFailure(AppLocalizations l10n, Failure failure) {
    if (failure.messageKey == 'failureSessionExpired' ||
        failure.code == FailureCode.unauthorized ||
        failure.code == FailureCode.server) {
      return messageFor(l10n, failure.messageKey);
    }

    final specificMessage = messageForServerCode(l10n, failure.serverCode);
    final fieldMessages = <String>[];
    for (final entry in failure.fieldErrors.entries) {
      final label = fieldLabel(l10n, entry.key);
      final codes = failure.fieldErrorCodes[entry.key] ?? const [];
      for (var index = 0; index < entry.value.length; index++) {
        final raw = entry.value[index].trim();
        if (raw.isEmpty || genericValidationMessage(raw)) continue;
        final reason = validationReason(
          l10n,
          raw,
          index < codes.length ? codes[index] : null,
        );
        fieldMessages.add(label.isEmpty ? reason : '$label — $reason');
      }
    }
    if (fieldMessages.isNotEmpty) {
      final rawFieldMessages = {
        for (final entry in failure.fieldErrors.entries)
          for (final reason in entry.value) ...[
            reason.trim(),
            '${entry.key}: ${reason.trim()}',
          ],
      };
      for (final message in failure.nonFieldErrors) {
        final raw = message.trim();
        if (raw.isEmpty ||
            genericValidationMessage(raw) ||
            rawFieldMessages.contains(raw)) {
          continue;
        }
        fieldMessages.add(validationReason(l10n, raw, failure.serverCode));
      }
      return fieldMessages.toSet().join('\n');
    }

    if (specificMessage != null) return specificMessage;
    for (final raw in failure.nonFieldErrors) {
      final value = raw.trim();
      if (value.isEmpty || genericValidationMessage(value)) continue;
      return validationReason(l10n, value, failure.serverCode);
    }
    return messageFor(l10n, failure.messageKey);
  }

  /// Used by forms to render a translated server response under its input.
  static String? messageForField(
    AppLocalizations l10n,
    Failure? failure,
    String field,
  ) {
    final messages = failure?.fieldErrors[field];
    if (messages == null || messages.isEmpty) return null;
    final codes = failure?.fieldErrorCodes[field] ?? const [];
    return validationReason(l10n, messages.first, codes.firstOrNull);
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
      _ => domainErrorMessage(l10n, serverCode),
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
      'failureRateLimit' => domainErrorMessage(l10n, 'request.throttled')!,
      _ => l10n.failureUnknown,
    };
  }
}
