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
  Routes.home: RouteRequirement(routeName: Routes.home, requiresLogin: true),
  Routes.rawMaterialEntry: RouteRequirement(
    routeName: Routes.rawMaterialEntry,
    requiresLogin: true,
  ),
  Routes.inventory: RouteRequirement(
    routeName: Routes.inventory,
    requiresLogin: true,
  ),
  Routes.quality: RouteRequirement(
    routeName: Routes.quality,
    requiresLogin: true,
  ),
  Routes.rawMaterialQuality: RouteRequirement(
    routeName: Routes.rawMaterialQuality,
    requiresLogin: true,
  ),
  Routes.productionQuality: RouteRequirement(
    routeName: Routes.productionQuality,
    requiresLogin: true,
  ),
  Routes.production: RouteRequirement(
    routeName: Routes.production,
    requiresLogin: true,
  ),
  Routes.productionOrders: RouteRequirement(
    routeName: Routes.productionOrders,
    requiresLogin: true,
  ),
  Routes.productionOrderDetail: RouteRequirement(
    routeName: Routes.productionOrderDetail,
    requiresLogin: true,
  ),
  Routes.productionMaterials: RouteRequirement(
    routeName: Routes.productionMaterials,
    requiresLogin: true,
  ),
  Routes.productionCurrent: RouteRequirement(
    routeName: Routes.productionCurrent,
    requiresLogin: true,
  ),
  Routes.productionStatus: RouteRequirement(
    routeName: Routes.productionStatus,
    requiresLogin: true,
  ),
  Routes.purchaseOrders: RouteRequirement(
    routeName: Routes.purchaseOrders,
    requiresLogin: true,
  ),
  Routes.purchaseOrderForm: RouteRequirement(
    routeName: Routes.purchaseOrderForm,
    requiresLogin: true,
  ),
  Routes.purchaseOrderDetail: RouteRequirement(
    routeName: Routes.purchaseOrderDetail,
    requiresLogin: true,
  ),
  Routes.salesOrders: RouteRequirement(
    routeName: Routes.salesOrders,
    requiresLogin: true,
  ),
  Routes.salesOrderForm: RouteRequirement(
    routeName: Routes.salesOrderForm,
    requiresLogin: true,
  ),
  Routes.salesOrderDetail: RouteRequirement(
    routeName: Routes.salesOrderDetail,
    requiresLogin: true,
  ),
  Routes.salesOrderStatus: RouteRequirement(
    routeName: Routes.salesOrderStatus,
    requiresLogin: true,
  ),
  Routes.settings: RouteRequirement(
    routeName: Routes.settings,
    requiresLogin: true,
  ),
  Routes.notifications: RouteRequirement(
    routeName: Routes.notifications,
    requiresLogin: true,
  ),
};
