import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_notification.dart';

class NotificationNotifier extends StateNotifier<List<AppNotification>> {
  NotificationNotifier()
      : super([
          AppNotification(
            id: 'n1',
            title: 'Appointment confirmed',
            message: 'Dr. Ayesha Khan confirmed your appointment for tomorrow, 10:00 AM.',
            time: '2m ago',
            icon: Icons.verified_rounded,
            type: NotificationType.success,
            isUnread: true,
            routePath: '/appointments',
          ),
          AppNotification(
            id: 'n2',
            title: 'Medicine reminder',
            message: 'Time to take your Vitamin D3 tablet.',
            time: '35m ago',
            icon: Icons.alarm_rounded,
            type: NotificationType.info,
            isUnread: true,
          ),
          AppNotification(
            id: 'n3',
            title: 'Weekly report ready',
            message: 'Your weekly progress report is available in Reports.',
            time: '3h ago',
            icon: Icons.bar_chart_rounded,
            type: NotificationType.info,
            isUnread: false,
            routePath: '/reports',
          ),
          AppNotification(
            id: 'n4',
            title: 'Hydration goal',
            message: "You're 2 glasses away from today's hydration goal.",
            time: 'Yesterday',
            icon: Icons.water_drop_rounded,
            type: NotificationType.warning,
            isUnread: false,
          ),
        ]);

  int get unreadCount => state.where((n) => n.isUnread).length;

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id)
          AppNotification(
            id: n.id,
            title: n.title,
            message: n.message,
            time: n.time,
            icon: n.icon,
            type: n.type,
            isUnread: false,
            routePath: n.routePath,
          )
        else
          n,
    ];
  }

  void markAllRead() {
    state = [
      for (final n in state)
        AppNotification(
          id: n.id,
          title: n.title,
          message: n.message,
          time: n.time,
          icon: n.icon,
          type: n.type,
          isUnread: false,
          routePath: n.routePath,
        ),
    ];
  }

  void dismiss(String id) {
    state = state.where((n) => n.id != id).toList();
  }

  void add(AppNotification notification) {
    state = [notification, ...state];
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, List<AppNotification>>(
  (ref) => NotificationNotifier(),
);

/// Convenience: unread count badge.
final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationProvider.notifier).unreadCount;
});
