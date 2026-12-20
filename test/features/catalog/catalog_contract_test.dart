import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/config/env_config.dart';
import 'package:flutter_pernit/core/errors/api_error_handler.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/network/api_constants.dart';
import 'package:flutter_pernit/core/network/connection_checker.dart';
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

      expect(FormulaDraft.displayPercentage(600, 900), '66.67');
      expect(draft.hasUniqueMaterials, isFalse);
      expect(draft.isValid, isFalse);
    });

    test('quantity-based draft is valid when quantities sum to the batch', () {
      const draft = FormulaDraft(
        productId: 8,
        code: 'F-Q',
        name: 'Formula Q',
        batchSizeKg: '1000',
        ingredients: [
          FormulaIngredientDraft(
            rawMaterialId: 11,
            rawMaterialName: 'Corn',
            quantityKg: '600',
          ),
          FormulaIngredientDraft(
            rawMaterialId: 12,
            rawMaterialName: 'Soy',
            quantityKg: '400',
          ),
        ],
      );

      expect(draft.isValid, isTrue);
    });

    test('quantity-based draft permits a 90% total', () {
      const draft = FormulaDraft(
        productId: 8,
        code: 'F-Q',
        name: 'Formula Q',
        batchSizeKg: '1000',
        ingredients: [
          FormulaIngredientDraft(
            rawMaterialId: 11,
            rawMaterialName: 'Corn',
            quantityKg: '600',
          ),
          FormulaIngredientDraft(
            rawMaterialId: 12,
            rawMaterialName: 'Soy',
            quantityKg: '300',
          ),
        ],
      );

      expect(draft.isValid, isTrue);
      expect(FormulaDraft.displayPercentage(600, 900), '66.67');
    });

    test('formula above 100% preserves the original masses', () {
      const draft = FormulaDraft(
        productId: 8,
        code: 'F-Q',
        name: 'Formula Q',
        batchSizeKg: '1000',
        ingredients: [
          FormulaIngredientDraft(
            rawMaterialId: 11,
            rawMaterialName: 'Corn',
            quantityKg: '533',
          ),
          FormulaIngredientDraft(
            rawMaterialId: 12,
            rawMaterialName: 'Soy',
            quantityKg: '667',
          ),
        ],
      );

      expect(draft.isValid, isTrue);
      expect(FormulaDraft.displayPercentage(533, 1200), '44.42');
      expect(FormulaDraft.displayPercentage(667, 1200), '55.58');
      expect(formulaPayload(draft), {
        'product': 8,
        'code': 'F-Q',
        'name': 'Formula Q',
        'batch_size_kg': '1000',
        'ingredients': [
          {'raw_material_id': 11, 'quantity_kg': '533'},
          {'raw_material_id': 12, 'quantity_kg': '667'},
        ],
      });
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

    test('package create and update post payload to package specs', () async {
      final adapter = _RecordingAdapter();
      final source = DioCatalogRemoteDataSource(_dioWith(adapter));
      const payload = {
        'product': 8,
        'name': 'Bag 25kg',
        'package_weight_kg': '25',
        'is_default': true,
        'is_active': true,
      };

      await source.createPackage(payload);
      await source.updatePackage(15, payload);

      expect(adapter.requests.map((item) => item.method), ['POST', 'PUT']);
      expect(adapter.requests.first.path, ApiConstants.productPackageSpecs);
      expect(
        adapter.requests.last.path,
        '${ApiConstants.productPackageSpecs}15/',
      );
      for (final request in adapter.requests) {
        expect(request.data, payload);
      }
    });

    test('package payload matches the API request fields', () {
      const draft = ProductPackageDraft(
        productId: 8,
        name: ' Bag 25kg ',
        packageWeightKg: '25',
        isDefault: true,
      );

      expect(draft.isValid, isTrue);
      expect(packagePayload(draft), {
        'product': 8,
        'name': 'Bag 25kg',
        'package_weight_kg': '25',
        'is_default': true,
        'is_active': true,
      });
    });

    test('package list reads specs filtered by product', () async {
      final adapter = _RecordingAdapter();
      final source = DioCatalogRemoteDataSource(_dioWith(adapter));

      final packages = await source.fetchPackages(8);

      expect(packages, isEmpty);
      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, ApiConstants.productPackageSpecs);
      expect(request.queryParameters, {'page': 1, 'product': 8});
    });

    test(
      'loadPackages keeps only the requested product specs when the '
      'endpoint ignores the product filter',
      () async {
        final adapter = _RecordingAdapter(
          getPayload: const {
            'count': 3,
            'next': null,
            'results': [
              {
                'id': 31,
                'product': 1,
                'product_name': 'Other',
                'name': 'Other bag',
                'package_weight_kg': '25',
                'is_default': true,
                'is_active': true,
              },
              {
                'id': 32,
                'product': 8,
                'product_name': 'Product A',
                'name': 'Bag 50kg',
                'package_weight_kg': '50',
                'is_default': true,
                'is_active': true,
              },
            ],
          },
        );
        final repository = CatalogRepositoryImpl(
          DioCatalogRemoteDataSource(_dioWith(adapter)),
          _Online(),
          const ApiErrorHandler(),
          _Configured(),
        );

        final result = await repository.loadPackages(8);

        final specs =
            (result as ApiSuccess<List<ProductPackageSpec>>).data;
        expect(specs.map((item) => item.id), [32]);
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

class _Online implements ConnectionChecker {
  @override
  Future<bool> get hasConnection async => true;
}

class _Configured implements EnvConfig {
  @override
  bool get hasApiBaseUrl => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final Object? getPayload;

  _RecordingAdapter({this.getPayload});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    requests.add(options);
    final payload = options.method == 'GET'
        ? getPayload ?? const {'count': 0, 'next': null, 'results': []}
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
