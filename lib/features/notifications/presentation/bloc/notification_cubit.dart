import 'dart:async';

import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/network/websocket/notification_web_socket_service.dart';
import '../../../../core/network/websocket/ws_notification_event.dart';
import '../../../notifications/data/models/notification_model.dart';
import '../../domain/entities/notification.dart';
import '../../domain/entities/notification_page.dart';
import '../../domain/usecases/get_unread_count_use_case.dart';
import '../../domain/usecases/load_notifications_use_case.dart';
import '../../domain/usecases/mark_all_notifications_read_use_case.dart';
import '../../domain/usecases/mark_notification_read_use_case.dart';
import 'notification_state.dart';

class NotificationCubit extends SafeCubit<NotificationState> {
  final LoadNotificationsUseCase _loadUseCase;
  final GetUnreadCountUseCase _unreadCountUseCase;
  final MarkNotificationReadUseCase _markReadUseCase;
  final MarkAllNotificationsReadUseCase _markAllReadUseCase;
  final NotificationWebSocketService _wsService;
  StreamSubscription<WsNotificationEvent>? _eventSub;

  NotificationCubit(
    this._loadUseCase,
    this._unreadCountUseCase,
    this._markReadUseCase,
    this._markAllReadUseCase,
    this._wsService,
  ) : super(const NotificationInitial()) {
    _eventSub = _wsService.events.listen(_onEvent);
    try {
      load();
    } catch (_) {}
  }

  int _generation = 0;
  int _currentPage = 1;
  bool _hasMore = true;

  Future<void> load() async {
    if (isClosed) return;
    final generation = ++_generation;
    safeEmit(const NotificationLoading());
    _currentPage = 1;
    _hasMore = true;
    await _fetchNotifications();
    if (!isClosed && generation == _generation) await _fetchUnreadCount();
  }

  void loadMore() {
    final current = state;
    if (isClosed ||
        current is! NotificationLoaded ||
        current.isLoadingMore ||
        !_hasMore) {
      return;
    }
    safeEmit(current.copyWith(isLoadingMore: true));
    _currentPage++;
    _fetchNotifications(append: true);
  }

  Future<void> markRead(int id) async {
    final result = await _markReadUseCase.call(id);
    if (result is ApiSuccess) {
      _handleLocalReadConfirmed(id, true);
    }
  }

  Future<void> markAllRead() async {
    final result = await _markAllReadUseCase.call();
    if (result is ApiSuccess) {
      _handleLocalAllReadConfirmed();
    }
  }

  void refresh() => load();

  Future<void> _fetchNotifications({bool append = false}) async {
    final generation = _generation;
    final result = await _loadUseCase.call(page: _currentPage);
    if (isClosed || generation != _generation) return;
    switch (result) {
      case ApiSuccess<NotificationPage>(data: final page):
        _hasMore = page.hasMore;
        final current = state;
        if (current is NotificationLoaded && append) {
          safeEmit(
            NotificationLoaded(
              notifications: _dedupeById([
                ...current.notifications,
                ...page.items,
              ]),
              unreadCount: current.unreadCount,
              totalCount: page.totalCount,
            ),
          );
        } else {
          safeEmit(
            NotificationLoaded(
              notifications: page.items,
              unreadCount: current is NotificationLoaded
                  ? current.unreadCount
                  : 0,
              totalCount: page.totalCount,
            ),
          );
        }
      case ApiFailure<NotificationPage>(failure: final failure):
        if (append) {
          _currentPage--;
          final current = state;
          if (current is NotificationLoaded) {
            safeEmit(current.copyWith(isLoadingMore: false));
          }
          return;
        }
        final current = state;
        if (current is NotificationLoaded) return;
        safeEmit(NotificationError(failure));
    }
  }

  Future<void> _fetchUnreadCount() async {
    final generation = _generation;
    final result = await _unreadCountUseCase.call();
    if (isClosed || generation != _generation) return;
    if (result case ApiSuccess<int>(data: final count)) {
      final current = state;
      if (current is NotificationLoaded) {
        safeEmit(current.copyWith(unreadCount: count));
      }
    }
  }

  void _onEvent(WsNotificationEvent event) {
    switch (event) {
      case NewNotificationEvent e:
        _handleNewNotification(e);
      case InitialNotifications e:
        _handleInitialNotifications(e);
      case ReadConfirmed e:
        _handleReadConfirmed(e);
      case AllReadConfirmed e:
        _handleAllReadConfirmed(e);
      case UnreadCountEvent e:
        _handleUnreadCountFromWs(e);
      case NotificationsListEvent e:
        _handleNotificationsList(e);
        break;
    }
  }

  Notification _parseNotification(Map<String, dynamic> json) {
    return NotificationModel.fromJson(json).toEntity();
  }

  void _handleNewNotification(NewNotificationEvent e) {
    final notification = _parseNotification(e.notification);
    final current = state;
    if (current is! NotificationLoaded) {
      safeEmit(
        NotificationLoaded(
          notifications: [notification],
          unreadCount: notification.isRead ? 0 : 1,
          totalCount: 1,
        ),
      );
      return;
    }
    if (current.notifications.any((n) => n.id == notification.id)) return;
    safeEmit(
      current.copyWith(
        notifications: [notification, ...current.notifications],
        unreadCount: current.unreadCount + (notification.isRead ? 0 : 1),
        totalCount: current.totalCount + 1,
      ),
    );
  }

  void _handleInitialNotifications(InitialNotifications e) {
    final notifications = e.notifications.map(_parseNotification).toList();
    final current = state;
    if (current is NotificationLoaded) {
      final merged = _dedupeById([...notifications, ...current.notifications]);
      safeEmit(
        current.copyWith(
          notifications: merged,
          unreadCount: e.unreadCount,
          totalCount: current.totalCount < merged.length
              ? merged.length
              : current.totalCount,
        ),
      );
      return;
    }

    safeEmit(
      NotificationLoaded(
        notifications: _dedupeById(notifications),
        unreadCount: e.unreadCount,
        totalCount: notifications.length,
      ),
    );
  }

  void _handleNotificationsList(NotificationsListEvent e) {
    final current = state;
    final notifications = _dedupeById(
      e.notifications.map(_parseNotification).toList(),
    );
    safeEmit(
      NotificationLoaded(
        notifications: notifications,
        unreadCount: current is NotificationLoaded ? current.unreadCount : 0,
        totalCount: e.count,
      ),
    );
  }

  List<Notification> _dedupeById(List<Notification> notifications) {
    final seen = <int>{};
    final deduped = <Notification>[];
    for (final notification in notifications) {
      if (seen.add(notification.id)) {
        deduped.add(notification);
      }
    }
    return deduped;
  }

  void _handleReadConfirmed(ReadConfirmed e) {
    _handleLocalReadConfirmed(e.notificationId, e.success);
  }

  void _handleLocalReadConfirmed(int notificationId, bool success) {
    final current = state;
    if (current is! NotificationLoaded) return;
    final updated = current.notifications.map((n) {
      if (n.id == notificationId) {
        return n.copyWith(isRead: true, readAt: DateTime.now());
      }
      return n;
    }).toList();
    final decrement = success && current.unreadCount > 0 ? 1 : 0;
    safeEmit(
      NotificationLoaded(
        notifications: updated,
        unreadCount: current.unreadCount - decrement,
        totalCount: current.totalCount,
      ),
    );
  }

  void _handleAllReadConfirmed(AllReadConfirmed e) {
    _handleLocalAllReadConfirmed(unreadCount: e.unreadCount);
  }

  void _handleLocalAllReadConfirmed({int unreadCount = 0}) {
    final current = state;
    if (current is! NotificationLoaded) return;
    final updated = current.notifications
        .map((n) => n.copyWith(isRead: true, readAt: DateTime.now()))
        .toList();
    safeEmit(
      NotificationLoaded(
        notifications: updated,
        unreadCount: unreadCount,
        totalCount: current.totalCount,
      ),
    );
  }

  void _handleUnreadCountFromWs(UnreadCountEvent e) {
    final current = state;
    if (current is NotificationLoaded) {
      safeEmit(current.copyWith(unreadCount: e.count));
    }
  }

  @override
  Future<void> close() {
    _generation++;
    return Future.wait<void>([
      if (_eventSub != null) _eventSub!.cancel(),
      super.close(),
    ]);
  }
}
