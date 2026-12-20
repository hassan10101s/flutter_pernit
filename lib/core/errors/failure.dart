import 'package:equatable/equatable.dart';

import 'failure_code.dart';

class Failure extends Equatable {
  final FailureCode code;
  final String messageKey;
  final Map<String, List<String>> fieldErrors;
  final Map<String, List<String>> fieldErrorCodes;
  final List<String> nonFieldErrors;
  final String? serverCode;
  final String? requestId;
  final Object? details;

  const Failure({
    required this.code,
    required this.messageKey,
    this.fieldErrors = const {},
    this.fieldErrorCodes = const {},
    this.nonFieldErrors = const [],
    this.serverCode,
    this.requestId,
    this.details,
  });

  @override
  List<Object?> get props => [
    code,
    messageKey,
    fieldErrors,
    fieldErrorCodes,
    nonFieldErrors,
    serverCode,
    requestId,
    details,
  ];
}
