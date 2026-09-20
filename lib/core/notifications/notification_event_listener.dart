import 'dart:async';

import '../../features/notifications/data/models/notification_model.dart';
import '../network/websocket/notification_web_socket_service.dart';
import '../network/websocket/ws_notification_event.dart';
import 'local_notification_service.dart';

class NotificationEventListener {
  final NotificationWebSocketService _wsService;
  final LocalNotificationService _localNotificationService;
  StreamSubscription<WsNotificationEvent>? _sub;

  NotificationEventListener(this._wsService, this._localNotificationService) {
    _sub = _wsService.events.listen(_onEvent);
  }

  void _onEvent(WsNotificationEvent event) {
    if (event is InitialNotifications) {
      _showLatestUnreadFromInitial(event);
    } else if (event is NewNotificationEvent) {
      final n = NotificationModel.fromJson(event.notification);
      unawaited(
        _localNotificationService.showNotification(n.id, n.title, n.message),
      );
    }
  }

  void _showLatestUnreadFromInitial(InitialNotifications event) {
    final notifications = event.notifications
        .map((n) => NotificationModel.fromJson(n).toEntity())
        .toList();
    final unread = notifications.where(
      (notification) => !notification.isRead,
    );
    if (unread.isEmpty) return;

    final latest = unread.reduce(
      (current, candidate) =>
          candidate.createdAt.isAfter(current.createdAt) ? candidate : current,
    );
    unawaited(
      _localNotificationService.showNotification(
        latest.id,
        latest.title,
        latest.message,
      ),
    );
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
