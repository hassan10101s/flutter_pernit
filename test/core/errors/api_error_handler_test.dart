import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_error_handler.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/core/localization/failure_message_localizer.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations_en.dart';

void main() {
  group('ApiErrorHandler', () {
    test('maps HTML 502 responses to generic server failure', () {
      final requestOptions = RequestOptions(
        path: '/v1/erp/received-raw-materials/',
      );
      final failure = const ApiErrorHandler().handle(
        DioException(
          requestOptions: requestOptions,
          response: Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: 502,
            data:
                '<html><head><title>502 Bad Gateway</title></head>'
                '<body><center><h1>502 Bad Gateway</h1></center></body>'
                '</html>',
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(failure.code, FailureCode.server);
      expect(failure.messageKey, 'failureServer');
      expect(failure.nonFieldErrors, isEmpty);
      expect(failure.details, isNull);
    });

    test('keeps API validation messages from structured JSON', () {
      final requestOptions = RequestOptions(path: '/v1/erp/orders/');
      final failure = const ApiErrorHandler().handle(
        DioException(
          requestOptions: requestOptions,
          response: Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: 400,
            data: const {
              'detail': 'Quantity must be greater than zero.',
              'errors': {
                'quantity': ['This field is required.'],
              },
            },
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(failure.code, FailureCode.validation);
      expect(failure.nonFieldErrors, ['Quantity must be greater than zero.']);
      expect(failure.fieldErrors['quantity'], ['This field is required.']);
    });

    test('maps the nested ApiErrorResponse contract', () {
      final requestOptions = RequestOptions(path: '/v1/erp/purchase-orders/');
      final failure = const ApiErrorHandler().handle(
        DioException(
          requestOptions: requestOptions,
          response: Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: 409,
            data: const {
              'error': {
                'code': 'production.workflow_conflict',
                'message': 'The workflow state changed.',
                'details': {
                  'blockers': ['Another order is running.'],
                },
                'field_errors': [
                  {'field': 'production_line', 'message': 'Line is busy.'},
                ],
                'request_id': 'request-41',
              },
            },
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(failure.code, FailureCode.conflict);
      expect(failure.serverCode, 'production.workflow_conflict');
      expect(failure.requestId, 'request-41');
      expect(failure.fieldErrors['production_line'], ['Line is busy.']);
      expect(failure.nonFieldErrors, [
        'The workflow state changed.',
        'Another order is running.',
      ]);
    });
  });

  group('FailureMessageLocalizer', () {
    test('does not show server detail for 5xx failures', () {
      final l10n = AppLocalizationsEn();
      const failure = Failure(
        code: FailureCode.server,
        messageKey: 'failureServer',
        nonFieldErrors: ['upstream returned 502'],
      );

      expect(
        FailureMessageLocalizer.messageForFailure(l10n, failure),
        l10n.failureServer,
      );
    });

    test('shows API validation detail when available', () {
      final l10n = AppLocalizationsEn();
      const failure = Failure(
        code: FailureCode.validation,
        messageKey: 'failureValidation',
        nonFieldErrors: ['Quantity must be greater than zero.'],
      );

      expect(
        FailureMessageLocalizer.messageForFailure(l10n, failure),
        'Quantity must be greater than zero.',
      );
    });
  });
}
