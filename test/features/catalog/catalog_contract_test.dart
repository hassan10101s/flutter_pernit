import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/network/api_constants.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';
import 'package:flutter_pernit/features/catalog/catalog_feature.dart';

void main() {
  group('formula domain contract', () {
    test('accepts an exact 100 percent unique composition', () {
      const draft = FormulaDraft(
        productId: 8,
        code: 'F-A',
        name: 'Formula A',
        batchSizeKg: '1000',
        ingredients: [
          FormulaIngredientDraft(
            rawMaterialId: 11,
            rawMaterialName: 'Corn',
            percentage: '60',
          ),
          FormulaIngredientDraft(
            rawMaterialId: 12,
            rawMaterialName: 'Soy',
            percentage: '40',
          ),
        ],
      );

      expect(draft.percentageTotal, 100);
      expect(draft.hasUniqueMaterials, isTrue);
      expect(draft.isValid, isTrue);
    });

    test('rejects duplicate materials and a non-100 composition', () {
      const draft = FormulaDraft(
        productId: 8,
        code: 'F-A',
        name: 'Formula A',
        batchSizeKg: '1000',
        ingredients: [
          FormulaIngredientDraft(
            rawMaterialId: 11,
            rawMaterialName: 'Corn',
            percentage: '60',
          ),
          FormulaIngredientDraft(
            rawMaterialId: 11,
            rawMaterialName: 'Corn',
            percentage: '30',
          ),
        ],
      );

      expect(draft.percentageTotal, 90);
      expect(draft.hasUniqueMaterials, isFalse);
      expect(draft.isValid, isFalse);
    });
  });

  group('catalog HTTP contract', () {
    test('product search is paginated and server filtered', () async {
      final adapter = _RecordingAdapter();
      final source = DioCatalogRemoteDataSource(_dioWith(adapter));

      await source.fetchProducts(
        const ProductQuery(page: 3, search: 'starter', ordering: '-name'),
      );

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, ApiConstants.products);
      expect(request.queryParameters, {
        'page': 3,
        'ordering': '-name',
        'search': 'starter',
      });
    });

    test('formula create and workflow actions require idempotency', () async {
      final adapter = _RecordingAdapter();
      final source = DioCatalogRemoteDataSource(_dioWith(adapter));

      await source.createFormula(const {
        'product': 8,
        'code': 'F-A',
        'name': 'Formula A',
        'batch_size_kg': '1000',
        'ingredients': [],
      });
      await source.formulaAction(15, 'approve');
      await source.formulaAction(15, 'new-version');
      await source.formulaAction(15, 'set-default');

      expect(adapter.requests.map((item) => item.method), [
        'POST',
        'POST',
        'POST',
        'POST',
      ]);
      for (final request in adapter.requests) {
        expect(request.extra[IdempotencyInterceptor.requiredExtraKey], isTrue);
      }
    });

    test(
      'draft PUT replaces only editable fields and all ingredients',
      () async {
        final adapter = _RecordingAdapter();
        final source = DioCatalogRemoteDataSource(_dioWith(adapter));

        await source.updateFormula(15, const {
          'product': 99,
          'code': 'SHOULD-NOT-BE-SENT',
          'name': 'Replacement',
          'batch_size_kg': '500',
          'ingredients': [
            {'raw_material_id': 11, 'percentage': '100'},
          ],
        });

        final request = adapter.requests.single;
        expect(request.method, 'PUT');
        expect(request.path, '${ApiConstants.formulas}15/');
        expect(request.data, {
          'name': 'Replacement',
          'batch_size_kg': '500',
          'ingredients': [
            {'raw_material_id': 11, 'percentage': '100'},
          ],
        });
        expect(request.extra[IdempotencyInterceptor.requiredExtraKey], isTrue);
      },
    );

    test(
      'ordinary product writes do not force an undocumented header',
      () async {
        final adapter = _RecordingAdapter();
        final source = DioCatalogRemoteDataSource(_dioWith(adapter));

        await source.createProduct(const {
          'short_code': 'P-A',
          'name': 'Product A',
          'category': 1,
          'base_unit': 1,
        });

        expect(
          adapter.requests.single.extra[IdempotencyInterceptor
              .requiredExtraKey],
          isNull,
        );
      },
    );
  });
}

Dio _dioWith(HttpClientAdapter adapter) {
  return Dio(BaseOptions(baseUrl: 'https://pernit.test'))
    ..httpClientAdapter = adapter;
}

class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    requests.add(options);
    final payload = options.method == 'GET'
        ? const {'count': 0, 'next': null, 'results': []}
        : {
            'id': 15,
            'product': 8,
            'code': 'F-A',
            'name': 'Formula A',
            'version': 1,
            'batch_size_kg': '1000',
            'status': 'draft',
            'is_default': false,
            'ingredients': const [],
          };
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
