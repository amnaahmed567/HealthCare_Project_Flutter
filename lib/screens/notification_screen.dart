import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notification_provider.dart';
import '../models/app_notification.dart';
import 'appointment_history_page.dart';
import 'reports_screen.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(notificationProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7F7),
        elevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () =>
                  ref.read(notificationProvider.notifier).markAllRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: items.isEmpty ? _buildEmptyState(context) : _buildList(items),
      ),
    );
  }

  Widget _buildList(List<AppNotification> items) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemBuilder: (context, index) {
          final item = items[index];
          return _AnimatedNotificationTile(
            controller: _controller,
            index: index,
            itemCount: items.length,
            child: Dismissible(
              key: ValueKey(item.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.delete_rounded, color: Colors.red.shade700),
              ),
              onDismissed: (_) {
                ref.read(notificationProvider.notifier).dismiss(item.id);
              },
              child: _NotificationTile(
                item: item,
                onTap: () {
                  ref.read(notificationProvider.notifier).markRead(item.id);
                  // Deep-link navigation
                  if (item.routePath != null) {
                    switch (item.routePath) {
                      case '/appointments':
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AppointmentHistoryPage(),
                          ),
                        );
                        break;
                      case '/reports':
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ReportsScreen(),
                          ),
                        );
                        break;
                    }
                  }
                },
              ),
            ),
          );
        },
        separatorBuilder: (_, index) => const SizedBox(height: 12),
        itemCount: items.length,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              "assets/images/notification.png",
              width: MediaQuery.of(context).size.width * 0.55,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 18),
            const Text(
              'No notifications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'You’re all caught up for now.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedNotificationTile extends StatelessWidget {
  const _AnimatedNotificationTile({
    required this.controller,
    required this.index,
    required this.itemCount,
    required this.child,
  });

  final AnimationController controller;
  final int index;
  final int itemCount;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Stagger items over the controller duration.
    // Using itemCount avoids later items getting a tiny (clamped) interval.
    const double staggerSpan = 0.35;
    const double tileSpan = 0.55;

    final int denominator = (itemCount - 1).clamp(1, 999);
    double start = (index / denominator) * staggerSpan;
    double end = start + tileSpan;

    if (end > 1.0) {
      end = 1.0;
      start = (end - tileSpan).clamp(0.0, 1.0);
    }

    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color accent = item.accentColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.isUnread ? Colors.white : Colors.white.withAlpha(235),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isUnread ? accent.withAlpha(89) : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withAlpha(31),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: item.isUnread
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.time,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.message,
                    style:
                        const TextStyle(color: Colors.black54, height: 1.25),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            AnimatedOpacity(
              opacity: item.isUnread ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}