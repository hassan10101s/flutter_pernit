import 'package:flutter/material.dart';

import '../../core/errors/failure.dart';
import '../../core/localization/failure_message_localizer.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../feedback/pernit_feedback.dart';

void showFailure(BuildContext context, Failure failure) {
  final l10n = AppLocalizations.of(context)!;
  showText(
    context,
    FailureMessageLocalizer.messageForFailure(l10n, failure),
    tone: PernitFeedbackTone.error,
  );
}

void showText(
  BuildContext context,
  String message, {
  PernitFeedbackTone tone = PernitFeedbackTone.info,
}) {
  PernitFeedback.show(context, message: message, tone: tone);
}
