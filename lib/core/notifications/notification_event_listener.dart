import 'dart:async';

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
      unawaited(_localNotificationService.showNotification(event.notification));
    }
  }

  void _showLatestUnreadFromInitial(InitialNotifications event) {
    final unread = event.notifications.where(
      (notification) => !notification.isRead,
    );
    if (unread.isEmpty) return;

    final latest = unread.reduce(
      (current, candidate) =>
          candidate.createdAt.isAfter(current.createdAt) ? candidate : current,
    );
    unawaited(_localNotificationService.showNotification(latest));
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
