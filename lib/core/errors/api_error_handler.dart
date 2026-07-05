import 'package:dio/dio.dart';

import '../network/api_constants.dart';
import 'failure.dart';
import 'failure_code.dart';

class ApiErrorHandler {
  const ApiErrorHandler();

  Failure handle(Object error) {
    if (error is DioException) {
      return _handleDio(error);
    }

    return const Failure(
      code: FailureCode.unknown,
      messageKey: 'failureUnknown',
    );
  }

  Failure _handleDio(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const Failure(
        code: FailureCode.timeout,
        messageKey: 'failureTimeout',
      ),
      DioExceptionType.connectionError => const Failure(
        code: FailureCode.network,
        messageKey: 'failureNetwork',
      ),
      DioExceptionType.badCertificate => const Failure(
        code: FailureCode.sslPinning,
        messageKey: 'failureNetwork',
      ),
      DioExceptionType.badResponse => _handleResponse(error.response),
      DioExceptionType.cancel => const Failure(
        code: FailureCode.network,
        messageKey: 'failureNetwork',
      ),
      DioExceptionType.unknown => const Failure(
        code: FailureCode.unknown,
        messageKey: 'failureUnknown',
      ),
    };
  }

  Failure _handleResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;
    final validationErrors = _extractFieldErrors(data);
    final serverMessages = _extractServerMessages(data);

    if (statusCode == 400 || statusCode == 422) {
      return Failure(
        code: FailureCode.validation,
        messageKey: 'failureValidation',
        fieldErrors: validationErrors,
        nonFieldErrors: serverMessages,
        details: data,
      );
    }

    if (statusCode == null) {
      return const Failure(
        code: FailureCode.unknown,
        messageKey: 'failureUnknown',
      );
    }

    if (statusCode >= 500 && statusCode <= 599) {
      return Failure(
        code: FailureCode.server,
        messageKey: 'failureServer',
        nonFieldErrors: serverMessages,
        details: _safeDetails(data),
      );
    }

    final path = response?.requestOptions.path ?? '';
    return switch (statusCode) {
      401 => Failure(
        code: FailureCode.unauthorized,
        messageKey: path.endsWith(ApiConstants.login)
            ? 'failureUnauthorized'
            : 'failureSessionExpired',
        nonFieldErrors: serverMessages,
        details: data,
      ),
      403 => Failure(
        code: FailureCode.forbidden,
        messageKey: 'failureForbidden',
        nonFieldErrors: serverMessages,
        details: data,
      ),
      404 => Failure(
        code: FailureCode.notFound,
        messageKey: 'failureNotFound',
        nonFieldErrors: serverMessages,
        details: data,
      ),
      409 => Failure(
        code: FailureCode.conflict,
        messageKey: 'failureConflict',
        nonFieldErrors: serverMessages,
        details: data,
      ),
      _ => const Failure(
        code: FailureCode.unknown,
        messageKey: 'failureUnknown',
      ),
    };
  }

  Map<String, List<String>> _extractFieldErrors(Object? data) {
    if (data is! Map) {
      return const {};
    }

    final errors = <String, List<String>>{};
    _collectFieldErrors(data, errors);
    final nestedErrors = data['errors'];
    if (nestedErrors is Map) {
      _collectFieldErrors(nestedErrors, errors);
    }
    return errors;
  }

  void _collectFieldErrors(Map data, Map<String, List<String>> errors) {
    for (final entry in data.entries) {
      if (entry.key is! String || _messageKeys.contains(entry.key)) {
        continue;
      }

      final value = entry.value;
      if (value is List) {
        final messages = value
            .map(_safeMessage)
            .nonNulls
            .toList(growable: false);
        if (messages.isNotEmpty) {
          errors[entry.key as String] = messages;
        }
      } else if (value is String) {
        final message = _safeMessage(value);
        if (message != null) {
          errors[entry.key as String] = [message];
        }
      } else if (value is Map) {
        for (final nested in value.entries) {
          if (nested.key is! String) {
            continue;
          }
          final key = '${entry.key}.${nested.key}';
          final nestedValue = nested.value;
          if (nestedValue is List) {
            final messages = nestedValue
                .map(_safeMessage)
                .nonNulls
                .toList(growable: false);
            if (messages.isNotEmpty) {
              errors[key] = messages;
            }
          } else if (nestedValue is String) {
            final message = _safeMessage(nestedValue);
            if (message != null) {
              errors[key] = [message];
            }
          }
        }
      }
    }
  }

  List<String> _extractServerMessages(Object? data) {
    final messages = <String>[];
    _collectServerMessages(data, messages);
    return messages
        .map((message) => message.trim())
        .where((message) => message.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  void _collectServerMessages(Object? value, List<String> messages) {
    if (value is String) {
      final message = _safeMessage(value);
      if (message != null) {
        messages.add(message);
      }
      return;
    }

    if (value is List) {
      for (final item in value) {
        _collectServerMessages(item, messages);
      }
      return;
    }

    if (value is Map) {
      for (final entry in value.entries) {
        if (entry.key is! String) {
          continue;
        }
        if (_serverMessageKeys.contains(entry.key)) {
          _collectServerMessages(entry.value, messages);
        }
      }
    }
  }

  Object? _safeDetails(Object? data) {
    if (data is String && _looksLikeHtml(data)) {
      return null;
    }
    return data;
  }

  String? _safeMessage(Object? value) {
    if (value == null) {
      return null;
    }
    final message = '$value'.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (message.isEmpty || _looksLikeHtml(message)) {
      return null;
    }
    const maxLength = 280;
    if (message.length <= maxLength) {
      return message;
    }
    return '${message.substring(0, maxLength).trimRight()}...';
  }

  bool _looksLikeHtml(String value) {
    final text = value.trimLeft().toLowerCase();
    if (text.startsWith('<!doctype html') || text.startsWith('<html')) {
      return true;
    }

    return text.contains('<head') ||
        text.contains('<body') ||
        text.contains('</html>') ||
        text.contains('</body>') ||
        text.contains('<center>') ||
        RegExp(r'<[a-z][\w:-]*(\s[^>]*)?>.*</[a-z][\w:-]*>').hasMatch(text);
  }
}

const _messageKeys = {
  'detail',
  'message',
  'error',
  'errors',
  'non_field_errors',
};

const _serverMessageKeys = {'detail', 'message', 'error', 'non_field_errors'};
