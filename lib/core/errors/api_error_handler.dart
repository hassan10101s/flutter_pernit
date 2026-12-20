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
      _ when error.type.name == 'transformTimeout' => const Failure(
        code: FailureCode.timeout,
        messageKey: 'failureTimeout',
      ),
      _ => const Failure(
        code: FailureCode.unknown,
        messageKey: 'failureUnknown',
      ),
    };
  }

  Failure _handleResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;
    final validationErrors = <String, List<String>>{};
    final fieldCodes = <String, List<String>>{};
    _extractFieldErrors(data, validationErrors, fieldCodes);
    final serverMessages = _extractServerMessages(data);
    final serverCode = _nestedErrorString(data, 'code');
    final requestId = _nestedErrorString(data, 'request_id');
    final safeDetails = _extractSafeDetails(data);

    if (statusCode == 400 || statusCode == 422) {
      return Failure(
        code: FailureCode.validation,
        messageKey: 'failureValidation',
        fieldErrors: validationErrors,
        fieldErrorCodes: fieldCodes,
        nonFieldErrors: serverMessages,
        serverCode: serverCode,
        requestId: requestId,
        details: safeDetails,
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
        serverCode: serverCode,
        requestId: requestId,
        details: safeDetails,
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
        fieldErrors: validationErrors,
        fieldErrorCodes: fieldCodes,
        serverCode: serverCode,
        requestId: requestId,
        details: safeDetails,
      ),
      403 => Failure(
        code: FailureCode.forbidden,
        messageKey: 'failureForbidden',
        nonFieldErrors: serverMessages,
        fieldErrors: validationErrors,
        fieldErrorCodes: fieldCodes,
        serverCode: serverCode,
        requestId: requestId,
        details: safeDetails,
      ),
      404 => Failure(
        code: FailureCode.notFound,
        messageKey: 'failureNotFound',
        nonFieldErrors: serverMessages,
        fieldErrors: validationErrors,
        fieldErrorCodes: fieldCodes,
        serverCode: serverCode,
        requestId: requestId,
        details: safeDetails,
      ),
      409 => Failure(
        code: FailureCode.conflict,
        messageKey: 'failureConflict',
        nonFieldErrors: serverMessages,
        fieldErrors: validationErrors,
        fieldErrorCodes: fieldCodes,
        serverCode: serverCode,
        requestId: requestId,
        details: safeDetails,
      ),
      _ => Failure(
        code: FailureCode.unknown,
        messageKey: statusCode == 429 ? 'failureRateLimit' : 'failureUnknown',
        fieldErrors: validationErrors,
        fieldErrorCodes: fieldCodes,
        nonFieldErrors: serverMessages,
        serverCode: serverCode,
        requestId: requestId,
        details: safeDetails,
      ),
    };
  }

  void _extractFieldErrors(
    Object? data,
    Map<String, List<String>> errors,
    Map<String, List<String>> codes,
  ) {
    if (data is! Map) return;
    void add(String field, Object? value, [String code = '']) {
      final message = _safeMessage(value);
      if (message == null) return;
      final fieldMessages = errors.putIfAbsent(field, () => []);
      final fieldCodes = codes.putIfAbsent(field, () => []);
      final existing = fieldMessages.indexOf(message);
      if (existing >= 0) {
        if (fieldCodes[existing].isEmpty && code.isNotEmpty) {
          fieldCodes[existing] = code;
        }
        return;
      }
      fieldMessages.add(message);
      fieldCodes.add(code);
    }

    void walk(Object? value, String field) {
      if (value is Map) {
        for (final entry in value.entries) {
          final key = entry.key.toString();
          walk(entry.value, field.isEmpty ? key : '$field.$key');
        }
      } else if (value is List) {
        final indexed = value.any((item) => item is Map || item is List);
        for (var index = 0; index < value.length; index++) {
          walk(value[index], indexed ? '$field[$index]' : field);
        }
      } else if (value is String || value is num || value is bool) {
        add(field.isEmpty ? 'non_field_errors' : field, value);
      }
    }

    void contract(Object? value) {
      if (value is! List) return;
      for (final item in value.whereType<Map>()) {
        final field = item['field']?.toString().trim();
        if (field == null || field.isEmpty) continue;
        add(field, item['message'], item['code']?.toString() ?? '');
      }
    }

    // DRF's unwrapped errors and legacy {errors: {...}} payload.
    for (final entry in data.entries) {
      if (!_messageKeys.contains(entry.key)) {
        walk(entry.value, entry.key.toString());
      }
    }
    if (data['errors'] is Map) walk(data['errors'], '');
    contract(data['field_errors']);
    final error = data['error'];
    if (error is Map) {
      contract(error['field_errors']);
      final details = error['details'];
      if (details is Map) contract(details['field_errors']);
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
        if (_serverMessageKeys.contains(entry.key) ||
            _serverContainerKeys.contains(entry.key)) {
          _collectServerMessages(entry.value, messages);
        }
      }
    }
  }

  String? _nestedErrorString(Object? data, String key) {
    if (data is! Map) return null;
    final error = data['error'];
    final value = (error is Map ? error[key] : data[key])?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  Object? _extractSafeDetails(Object? data) {
    if (data is Map && data['error'] is Map) {
      return _safeDetails((data['error'] as Map)['details']);
    }
    return _safeDetails(data);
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
  'field_errors',
  'code',
  'request_id',
  'details',
  'status',
  'status_code',
  'success',
};

const _serverMessageKeys = {
  'detail',
  'message',
  'non_field_errors',
  'blockers',
};

const _serverContainerKeys = {'error', 'details'};
