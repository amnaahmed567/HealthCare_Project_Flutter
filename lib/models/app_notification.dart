import 'package:flutter/material.dart';

enum NotificationType { success, info, warning, alert }

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final NotificationType type;
  bool isUnread;
  final String? routePath; // deep-link target

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.type,
    this.isUnread = true,
    this.routePath,
  });

  Color get accentColor {
    switch (type) {
      case NotificationType.success:
        return const Color(0xFF4CAF50);
      case NotificationType.info:
        return const Color(0xFF3D7BF7);
      case NotificationType.warning:
        return const Color(0xFFFFA726);
      case NotificationType.alert:
        return const Color(0xFFE53935);
    }
  }
}
