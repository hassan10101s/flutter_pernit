import '../routing/routes.dart';

class PendingRouteIntent {
  final String routeName;
  final Object? arguments;

  const PendingRouteIntent({required this.routeName, this.arguments});
}

class NotificationRouter {
  PendingRouteIntent? _pendingIntent;

  void handleNotificationTap(Map<String, String> data) {
    final routeName = data['route'];
    final entityId = data['entity_id'] != null
        ? int.tryParse(data['entity_id']!)
        : null;

    final targetRoute = switch (routeName) {
      'purchase_order' => Routes.purchaseOrderDetail,
      'sales_order' => Routes.salesOrderDetail,
      'production_order' => Routes.productionOrderDetail,
      _ when routeName != null && routeName.startsWith('/') => routeName,
      _ => Routes.notifications,
    };

    _pendingIntent = PendingRouteIntent(
      routeName: targetRoute,
      arguments: entityId,
    );
  }

  PendingRouteIntent? consumePendingIntent() {
    final intent = _pendingIntent;
    _pendingIntent = null;
    return intent;
  }

  bool get hasPendingIntent => _pendingIntent != null;

  void clearPendingIntent() {
    _pendingIntent = null;
  }
}
