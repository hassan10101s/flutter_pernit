import 'generated/app_localizations.dart';
import '../errors/failure.dart';
import '../errors/failure_code.dart';

class FailureMessageLocalizer {
  const FailureMessageLocalizer._();

  static String messageForFailure(AppLocalizations l10n, Failure failure) {
    if (failure.messageKey == 'failureSessionExpired') {
      return messageFor(l10n, failure.messageKey);
    }

    final serverMessage = _serverMessageFor(failure);
    if (serverMessage != null &&
        failure.code != FailureCode.unauthorized &&
        failure.code != FailureCode.server) {
      return serverMessage;
    }

    return messageFor(l10n, failure.messageKey);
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
