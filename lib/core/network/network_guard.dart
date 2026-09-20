import '../config/env_config.dart';
import '../errors/api_result.dart';
import '../errors/failure.dart';
import '../errors/failure_code.dart';
import 'connection_checker.dart';

Future<ApiFailure<T>?> ensureNetwork<T>(
  EnvConfig envConfig,
  ConnectionChecker connectionChecker,
) async {
  if (!envConfig.hasApiBaseUrl) {
    return const ApiFailure(
      Failure(
        code: FailureCode.unknown,
        messageKey: 'failureConfigurationMissing',
      ),
    );
  }

  if (!await connectionChecker.hasConnection) {
    return const ApiFailure(
      Failure(code: FailureCode.internetRequired, messageKey: 'failureNetwork'),
    );
  }

  return null;
}

ApiFailure<T>? validate<T>(bool valid) {
  if (valid) {
    return null;
  }

  return const ApiFailure(
    Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
  );
}
