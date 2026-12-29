import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/constants/permissions.dart';
import 'package:flutter_pernit/core/routing/route_requirements.dart';
import 'package:flutter_pernit/core/routing/routes.dart';

void main() {
  const declaredRoutes = <String>{
    Routes.startup,
    Routes.login,
    Routes.accessDenied,
    Routes.home,
    Routes.rawMaterialEntry,
    Routes.inventory,
    Routes.quality,
    Routes.rawMaterialQuality,
    Routes.productionQuality,
    Routes.productQualityWorkspace,
    Routes.production,
    Routes.productionOrders,
    Routes.productionOrderDetail,
    Routes.productionMaterials,
    Routes.productionCurrent,
    Routes.productionStatus,
    Routes.productionSilos,
    Routes.packingSilos,
    Routes.rawStorageSiloForm,
    Routes.productionLines,
    Routes.settings,
    Routes.notifications,
    Routes.purchaseOrders,
    Routes.purchaseOrderForm,
    Routes.purchaseOrderDetail,
    Routes.salesOrders,
    Routes.bulkRawSale,
    Routes.salesOrderForm,
    Routes.salesOrderDetail,
    Routes.salesOrderStatus,
    Routes.payments,
    Routes.purchaseInvoices,
    Routes.pendingPurchaseReceipts,
    Routes.externalPurchaseInvoice,
    Routes.salesInvoices,
    Routes.salesInvoiceDetail,
    Routes.externalSalesInvoice,
    Routes.products,
    Routes.productForm,
    Routes.formulas,
    Routes.formulaForm,
  };

  test('route requirements cover every declared route exactly once', () {
    expect(routeRequirements.keys.toSet(), declaredRoutes);

    for (final entry in routeRequirements.entries) {
      expect(entry.value.routeName, entry.key);
    }
  });

  test(
    'sales invoices require invoice read permission, not an accounting group',
    () {
      final requirement = routeRequirements[Routes.salesInvoices]!;

      expect(requirement.requiresLogin, isTrue);
      expect(requirement.requiredPermissions, [Permissions.viewSalesInvoice]);
      expect(requirement.requiredGroups, isEmpty);
    },
  );
}
