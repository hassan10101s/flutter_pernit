import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/network/api_constants.dart';

void main() {
  late String contract;

  setUpAll(() {
    final file = File('PernitAPI.yaml');
    expect(file.existsSync(), isTrue, reason: 'PernitAPI.yaml must be present');
    contract = file.readAsStringSync();
  });

  test('reserve-batches returns a direct array of allocations', () {
    final endpoint = contract
        .split('  /v1/erp/loading-receipts/{id}/reserve-batches/:')
        .last
        .split('\n  /')
        .first;
    expect(endpoint, contains('type: array'));
    expect(endpoint, contains('#/components/schemas/LoadingBatchAllocation'));
    expect(endpoint, isNot(contains('PaginatedLoadingBatchAllocationList')));
  });

  test('all shared ERP endpoints use paths present in the contract', () {
    final endpoints = [
      ApiConstants.dashboard,
      ApiConstants.purchaseOrders,
      ApiConstants.purchaseOrderDetails,
      ApiConstants.rawMaterials,
      ApiConstants.products,
      ApiConstants.receivedRawMaterials,
      ApiConstants.rawMaterialInventory,
      ApiConstants.productInventory,
      ApiConstants.rawMaterialInventoryMovements,
      ApiConstants.productInventoryMovements,
      ApiConstants.warehouses,
      ApiConstants.rawMaterialLabSamples,
      ApiConstants.rawMaterialQualityChecks,
      ApiConstants.rawMaterialLabResults,
      ApiConstants.rawMaterialPhysicalLabResults,
      ApiConstants.productionLabSamples,
      ApiConstants.productionLabResults,
      ApiConstants.productionAnalysisParameters,
      ApiConstants.productionOrders,
      ApiConstants.productionSilos,
      ApiConstants.productQualityDecisions,
      ApiConstants.productQualityDecisionLines,
      ApiConstants.finishedGoodsBatches,
      ApiConstants.productPackageSpecs,
      ApiConstants.reworkLots,
      ApiConstants.wasteLots,
      ApiConstants.salesOrders,
      ApiConstants.salesOrderDetails,
      ApiConstants.suppliers,
      ApiConstants.customers,
      ApiConstants.formulas,
      ApiConstants.units,
      ApiConstants.notifications,
      ApiConstants.notificationDevices,
    ];

    for (final endpoint in endpoints) {
      expect(
        contract,
        contains('  $endpoint:'),
        reason: '$endpoint is missing from PernitAPI.yaml',
      );
    }
  });

  test(
    'legacy ERP endpoints are absent from both Flutter and the contract',
    () {
      final legacyReferences = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => file.readAsStringSync().contains('/v1/auth/erp/'))
          .map((file) => file.path)
          .toList();

      expect(legacyReferences, isEmpty);
      for (final legacyPath in const [
        '  /v1/auth/erp/',
        '  /v1/erp/quality-checks-production/',
        '  /v1/erp/production-order-details/',
        '  /v1/erp/formula-details/',
        '  /v1/erp/production-orders/{id}/reserve_materials/',
        '  /v1/erp/production-orders/{id}/receive-finished-goods/',
        '  /v1/erp/received-raw-materials/{id}/record-accepted-quantity/',
      ]) {
        expect(contract, isNot(contains(legacyPath)));
      }
    },
  );

  test('contract is v2 and documents typed workflow and idempotency', () {
    expect(contract, contains('  version: 2.0.0'));
    expect(contract, contains('  x-generated-at:'));
    expect(contract, contains('name: Idempotency-Key'));
    expect(contract, contains('    WorkflowInfo:'));
    expect(contract, contains('    WorkflowAction:'));
    expect(contract, contains('    WorkflowBlocker:'));
    expect(contract, contains('        available_actions:'));
    expect(contract, contains('        blockers:'));
    expect(contract, contains('        required_permission:'));
    expect(contract, contains('x-required-permissions:'));
  });
}
