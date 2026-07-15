import 'routes.dart';

class RouteRequirement {
  final String routeName;
  final bool requiresLogin;
  final List<String> requiredPermissions;
  final String? businessScope;

  const RouteRequirement({
    required this.routeName,
    required this.requiresLogin,
    this.requiredPermissions = const [],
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
    requiredPermissions: ['erpsystem.view_receivedrawmaterial'],
  ),
  Routes.inventory: RouteRequirement(
    routeName: Routes.inventory,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_inventoryrawmaterial'],
  ),
  Routes.quality: RouteRequirement(
    routeName: Routes.quality,
    requiresLogin: true,
  ),
  Routes.rawMaterialQuality: RouteRequirement(
    routeName: Routes.rawMaterialQuality,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_receivedrawmaterial'],
  ),
  Routes.productionQuality: RouteRequirement(
    routeName: Routes.productionQuality,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_productqualitydecision'],
  ),
  Routes.productQualityWorkspace: RouteRequirement(
    routeName: Routes.productQualityWorkspace,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_productqualitydecision'],
  ),
  Routes.production: RouteRequirement(
    routeName: Routes.production,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_productionorder'],
  ),
  Routes.productionOrders: RouteRequirement(
    routeName: Routes.productionOrders,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_productionorder'],
  ),
  Routes.productionOrderDetail: RouteRequirement(
    routeName: Routes.productionOrderDetail,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_productionorder'],
  ),
  Routes.productionMaterials: RouteRequirement(
    routeName: Routes.productionMaterials,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_productionorder'],
  ),
  Routes.productionCurrent: RouteRequirement(
    routeName: Routes.productionCurrent,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_productionorder'],
  ),
  Routes.productionStatus: RouteRequirement(
    routeName: Routes.productionStatus,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_productionorder'],
  ),
  Routes.purchaseOrders: RouteRequirement(
    routeName: Routes.purchaseOrders,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_purchaseorder'],
  ),
  Routes.purchaseOrderForm: RouteRequirement(
    routeName: Routes.purchaseOrderForm,
    requiresLogin: true,
  ),
  Routes.purchaseOrderDetail: RouteRequirement(
    routeName: Routes.purchaseOrderDetail,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_purchaseorder'],
  ),
  Routes.salesOrders: RouteRequirement(
    routeName: Routes.salesOrders,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_salesorder'],
  ),
  Routes.salesOrderForm: RouteRequirement(
    routeName: Routes.salesOrderForm,
    requiresLogin: true,
  ),
  Routes.salesOrderDetail: RouteRequirement(
    routeName: Routes.salesOrderDetail,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_salesorder'],
  ),
  Routes.salesOrderStatus: RouteRequirement(
    routeName: Routes.salesOrderStatus,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_salesorder'],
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
    requiredPermissions: ['erpsystem.view_product'],
  ),
  Routes.productForm: RouteRequirement(
    routeName: Routes.productForm,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_product'],
  ),
  Routes.formulas: RouteRequirement(
    routeName: Routes.formulas,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_formula'],
  ),
  Routes.formulaForm: RouteRequirement(
    routeName: Routes.formulaForm,
    requiresLogin: true,
    requiredPermissions: ['erpsystem.view_formula'],
  ),
};

RouteRequirement? resolveRouteRequirement(
  String? routeName,
  Object? arguments,
) {
  final mutationPermission = switch (routeName) {
    Routes.purchaseOrderForm =>
      arguments is int
          ? 'erpsystem.change_purchaseorder'
          : 'erpsystem.add_purchaseorder',
    Routes.salesOrderForm =>
      arguments is int
          ? 'erpsystem.change_salesorder'
          : 'erpsystem.add_salesorder',
    Routes.productForm =>
      arguments is int ? 'erpsystem.change_product' : 'erpsystem.add_product',
    Routes.formulaForm =>
      arguments is int ? 'erpsystem.change_formula' : 'erpsystem.add_formula',
    Routes.productionOrderDetail when arguments == null =>
      'erpsystem.add_productionorder',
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
