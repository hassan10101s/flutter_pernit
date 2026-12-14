import '../constants/permissions.dart';
import '../constants/user_groups.dart';
import 'routes.dart';

class RouteRequirement {
  final String routeName;
  final bool requiresLogin;
  final List<String> requiredPermissions;
  final List<String> requiredGroups;
  final String? businessScope;

  const RouteRequirement({
    required this.routeName,
    required this.requiresLogin,
    this.requiredPermissions = const [],
    this.requiredGroups = const [],
    this.businessScope,
  });
}

const routeRequirements = <String, RouteRequirement>{
  Routes.startup: RouteRequirement(
    routeName: Routes.startup,
    requiresLogin: false,
  ),
  Routes.login: RouteRequirement(routeName: Routes.login, requiresLogin: false),
  Routes.accessDenied: RouteRequirement(
    routeName: Routes.accessDenied,
    requiresLogin: true,
  ),
  Routes.home: RouteRequirement(routeName: Routes.home, requiresLogin: true),
  Routes.rawMaterialEntry: RouteRequirement(
    routeName: Routes.rawMaterialEntry,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewReceivedRawMaterial],
  ),
  Routes.inventory: RouteRequirement(
    routeName: Routes.inventory,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewInventoryRawMaterial],
  ),
  Routes.quality: RouteRequirement(
    routeName: Routes.quality,
    requiresLogin: true,
  ),
  Routes.rawMaterialQuality: RouteRequirement(
    routeName: Routes.rawMaterialQuality,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewReceivedRawMaterial],
  ),
  Routes.productionQuality: RouteRequirement(
    routeName: Routes.productionQuality,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProductQualityDecision],
  ),
  Routes.productQualityWorkspace: RouteRequirement(
    routeName: Routes.productQualityWorkspace,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProductQualityDecision],
  ),
  Routes.production: RouteRequirement(
    routeName: Routes.production,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProductionOrder],
  ),
  Routes.productionOrders: RouteRequirement(
    routeName: Routes.productionOrders,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProductionOrder],
  ),
  Routes.productionOrderDetail: RouteRequirement(
    routeName: Routes.productionOrderDetail,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProductionOrder],
  ),
  Routes.productionMaterials: RouteRequirement(
    routeName: Routes.productionMaterials,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProductionOrder],
  ),
  Routes.productionCurrent: RouteRequirement(
    routeName: Routes.productionCurrent,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProductionOrder],
  ),
  Routes.productionStatus: RouteRequirement(
    routeName: Routes.productionStatus,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProductionOrder],
  ),
  Routes.purchaseOrders: RouteRequirement(
    routeName: Routes.purchaseOrders,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewPurchaseOrder],
  ),
  Routes.purchaseOrderForm: RouteRequirement(
    routeName: Routes.purchaseOrderForm,
    requiresLogin: true,
  ),
  Routes.purchaseOrderDetail: RouteRequirement(
    routeName: Routes.purchaseOrderDetail,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewPurchaseOrder],
  ),
  Routes.salesOrders: RouteRequirement(
    routeName: Routes.salesOrders,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewSalesOrder],
  ),
  Routes.bulkRawSale: RouteRequirement(
    routeName: Routes.bulkRawSale,
    requiresLogin: true,
    requiredPermissions: [Permissions.completeRawMaterialSale],
  ),
  Routes.salesOrderForm: RouteRequirement(
    routeName: Routes.salesOrderForm,
    requiresLogin: true,
  ),
  Routes.salesOrderDetail: RouteRequirement(
    routeName: Routes.salesOrderDetail,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewSalesOrder],
  ),
  Routes.salesOrderStatus: RouteRequirement(
    routeName: Routes.salesOrderStatus,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewSalesOrder],
  ),
  Routes.settings: RouteRequirement(
    routeName: Routes.settings,
    requiresLogin: true,
  ),
  Routes.notifications: RouteRequirement(
    routeName: Routes.notifications,
    requiresLogin: true,
  ),
  Routes.products: RouteRequirement(
    routeName: Routes.products,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProduct],
  ),
  Routes.productForm: RouteRequirement(
    routeName: Routes.productForm,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProduct],
  ),
  Routes.formulas: RouteRequirement(
    routeName: Routes.formulas,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewFormula],
  ),
  Routes.formulaForm: RouteRequirement(
    routeName: Routes.formulaForm,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewFormula],
  ),
  Routes.packingSilos: RouteRequirement(routeName:Routes.packingSilos,requiresLogin:true,requiredPermissions:[Permissions.viewProductionOrder]),
  Routes.productionSilos: RouteRequirement(
    routeName: Routes.productionSilos,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewProductionSilo],
  ),
  Routes.rawStorageSiloForm: RouteRequirement(
    routeName: Routes.rawStorageSiloForm,
    requiresLogin: true,
    requiredPermissions: [Permissions.addInventoryRawMaterial],
  ),
  Routes.productionLines: RouteRequirement(
    routeName: Routes.productionLines,
    requiresLogin: true,
    requiredGroups: UserGroups.productionRoles,
  ),
  Routes.payments: RouteRequirement(
    routeName: Routes.payments,
    requiresLogin: true,
    requiredGroups: UserGroups.accountingRoles,
  ),
  Routes.purchaseInvoices: RouteRequirement(
    routeName: Routes.purchaseInvoices,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewPurchaseInvoice],
  ),
  Routes.salesInvoices: RouteRequirement(
    routeName: Routes.salesInvoices,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewSalesInvoice],
  ),
  Routes.salesInvoiceDetail: RouteRequirement(
    routeName: Routes.salesInvoiceDetail,
    requiresLogin: true,
    requiredPermissions: [Permissions.viewSalesInvoice],
  ),
  Routes.pendingPurchaseReceipts: RouteRequirement(
    routeName: Routes.pendingPurchaseReceipts,
    requiresLogin: true,
    requiredPermissions: [Permissions.postPurchaseInvoice],
  ),
  Routes.externalPurchaseInvoice: RouteRequirement(
    routeName: Routes.externalPurchaseInvoice,
    requiresLogin: true,
    requiredPermissions: [Permissions.addPurchaseInvoice],
  ),
  Routes.externalSalesInvoice: RouteRequirement(
    routeName: Routes.externalSalesInvoice,
    requiresLogin: true,
    requiredPermissions: [Permissions.addSalesInvoice],
  ),
};

RouteRequirement? resolveRouteRequirement(
  String? routeName,
  Object? arguments,
) {
  final mutationPermission = switch (routeName) {
    Routes.purchaseOrderForm =>
      arguments is int
          ? Permissions.changePurchaseOrder
          : Permissions.addPurchaseOrder,
    Routes.salesOrderForm =>
      arguments is int
          ? Permissions.changeSalesOrder
          : Permissions.addSalesOrder,
    Routes.productForm =>
      arguments is int ? Permissions.changeProduct : Permissions.addProduct,
    Routes.formulaForm =>
      arguments is int ? Permissions.changeFormula : Permissions.addFormula,
    Routes.productionOrderDetail when arguments == null =>
      Permissions.addProductionOrder,
    _ => null,
  };
  if (mutationPermission != null) {
    return RouteRequirement(
      routeName: routeName!,
      requiresLogin: true,
      requiredPermissions: [mutationPermission],
    );
  }
  return routeRequirements[routeName];
}
