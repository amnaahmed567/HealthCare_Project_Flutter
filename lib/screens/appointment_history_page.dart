import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../providers/appointment_provider.dart';
import 'after_visit_summary_page.dart';

class AppointmentHistoryPage extends ConsumerStatefulWidget {
  const AppointmentHistoryPage({super.key});

  @override
  ConsumerState<AppointmentHistoryPage> createState() =>
      _AppointmentHistoryPageState();
}

class _AppointmentHistoryPageState
    extends ConsumerState<AppointmentHistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('My Appointments'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF3D7BF7),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF3D7BF7),
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _AppointmentTab(
            filter: AppointmentStatus.upcoming,
          ),
          _AppointmentTab(
            filter: AppointmentStatus.completed,
          ),
          _AppointmentTab(
            filter: AppointmentStatus.cancelled,
          ),
        ],
      ),
    );
  }
}

class _AppointmentTab extends ConsumerWidget {
  final AppointmentStatus filter;
  const _AppointmentTab({required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointments = ref.watch(appointmentProvider)
        .where((a) => a.status == filter)
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    if (appointments.isEmpty) {
      return _buildEmpty();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: appointments.length,
      itemBuilder: (ctx, i) =>
          _AppointmentCard(appointment: appointments[i]),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No ${filter.name} appointments',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentCard extends ConsumerWidget {
  final Appointment appointment;
  const _AppointmentCard({required this.appointment});

  static const Color _blue = Color(0xFF3D7BF7);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apt = appointment;
    final isUpcoming = apt.status == AppointmentStatus.upcoming;
    final isCompleted = apt.status == AppointmentStatus.completed;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _blue.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: apt.doctor.imageAsset != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          apt.doctor.imageAsset!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(Icons.person, color: _blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      apt.doctor.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      apt.doctor.specialty,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _statusBadge(apt.status),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              _detail(
                Icons.calendar_today_outlined,
                DateFormat('EEE, MMM dd yyyy').format(apt.dateTime),
              ),
              const SizedBox(width: 16),
              _detail(
                Icons.access_time,
                DateFormat('h:mm a').format(apt.dateTime),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _detail(Icons.medical_services_outlined, apt.typeLabel),
          if (apt.notes != null && apt.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _detail(Icons.notes_outlined, apt.notes!),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              if (isCompleted && apt.afterVisitSummary != null)
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text('View Summary'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AfterVisitSummaryPage(appointment: apt),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _blue,
                      side: const BorderSide(color: _blue),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              if (isUpcoming) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _showCancelDialog(context, ref, apt);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(AppointmentStatus status) {
    Color color;
    switch (status) {
      case AppointmentStatus.upcoming:
        color = const Color(0xFF3D7BF7);
        break;
      case AppointmentStatus.completed:
        color = const Color(0xFF4CAF50);
        break;
      case AppointmentStatus.cancelled:
        color = const Color(0xFFE53935);
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.name[0].toUpperCase() + status.name.substring(1),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _detail(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.grey.shade500),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showCancelDialog(
      BuildContext context, WidgetRef ref, Appointment apt) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel Appointment?'),
        content: Text(
          'Are you sure you want to cancel your appointment with ${apt.doctor.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              ref.read(appointmentProvider.notifier).cancel(apt.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Appointment cancelled.'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Cancel Appointment'),
          ),
        ],
      ),
    );
  }
}
