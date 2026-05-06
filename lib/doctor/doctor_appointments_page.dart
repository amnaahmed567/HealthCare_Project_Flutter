import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'doctor_auth_provider.dart';
import '../providers/appointment_provider.dart';
import '../models/appointment.dart';

class DoctorAppointmentsPage extends ConsumerStatefulWidget {
  const DoctorAppointmentsPage({super.key});

  @override
  ConsumerState<DoctorAppointmentsPage> createState() =>
      _DoctorAppointmentsPageState();
}

class _DoctorAppointmentsPageState
    extends ConsumerState<DoctorAppointmentsPage>
    with SingleTickerProviderStateMixin {
  static const Color _primary = Color(0xFF00695C);
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doctor = ref.watch(doctorAuthProvider).doctor;
    if (doctor == null) return const SizedBox.shrink();

    final all = ref.watch(appointmentProvider)
        .where((a) => a.doctor.id == doctor.id)
        .toList();

    final upcoming = all
        .where((a) => a.status == AppointmentStatus.upcoming)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final completed = all
        .where((a) => a.status == AppointmentStatus.completed)
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    final cancelled = all
        .where((a) => a.status == AppointmentStatus.cancelled)
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F6),
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Text('My Appointments',
            style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'Upcoming (${upcoming.length})'),
            Tab(text: 'Done (${completed.length})'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _AptList(appointments: upcoming, showActions: true),
          _AptList(appointments: completed, showActions: false),
          _AptList(appointments: cancelled, showActions: false),
        ],
      ),
    );
  }
}

// ── Appointment List ──────────────────────────────────────────────────────────

class _AptList extends ConsumerWidget {
  final List<Appointment> appointments;
  final bool showActions;
  const _AptList(
      {required this.appointments, required this.showActions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy_outlined,
                size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('No appointments',
                style: TextStyle(
                    color: Colors.grey.shade400, fontSize: 15)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: appointments.length,
      itemBuilder: (ctx, i) => _AptCard(
          appointment: appointments[i], showActions: showActions),
    );
  }
}

// ── Appointment Card ──────────────────────────────────────────────────────────

class _AptCard extends ConsumerWidget {
  final Appointment appointment;
  final bool showActions;
  const _AptCard(
      {required this.appointment, required this.showActions});

  static const Color _primary = Color(0xFF00695C);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apt = appointment;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Patient row
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _primary.withAlpha(20),
                child:
                    const Icon(Icons.person, color: _primary, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(apt.patientName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15)),
                    Text(apt.patientEmail,
                        style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11)),
                  ],
                ),
              ),
              _statusChip(apt.status),
            ],
          ),

          const Divider(height: 18),

          // Date/time/type row
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _detail(Icons.calendar_today_outlined,
                  DateFormat('EEE, MMM dd').format(apt.dateTime)),
              _detail(Icons.access_time,
                  DateFormat('h:mm a').format(apt.dateTime)),
              _detail(
                  Icons.medical_services_outlined, apt.typeLabel),
            ],
          ),

          // Notes if any
          if (apt.notes != null && apt.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8F6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.notes_outlined,
                      size: 14,
                      color: Colors.grey.shade500),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(apt.notes!,
                        style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],

          // After-visit summary
          if (apt.afterVisitSummary != null &&
              apt.afterVisitSummary!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.summarize_outlined,
                      size: 14, color: Color(0xFF388E3C)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(apt.afterVisitSummary!,
                        style: const TextStyle(
                            color: Color(0xFF388E3C),
                            fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],

          // Action buttons
          if (showActions) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('Add Notes',
                        style: TextStyle(fontSize: 12)),
                    onPressed: () =>
                        _showNotesDialog(context, ref, apt),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primary,
                      side: const BorderSide(color: _primary),
                      padding:
                          const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline,
                        size: 15),
                    label: const Text('Mark Done',
                        style: TextStyle(fontSize: 12)),
                    onPressed: () =>
                        _showCompleteDialog(context, ref, apt),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      padding:
                          const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusChip(AppointmentStatus status) {
    Color color;
    switch (status) {
      case AppointmentStatus.upcoming:
        color = const Color(0xFF00695C);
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
          borderRadius: BorderRadius.circular(20)),
      child: Text(status.name[0].toUpperCase() + status.name.substring(1),
          style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700)),
    );
  }

  Widget _detail(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey.shade500),
        const SizedBox(width: 4),
        Text(text,
            style:
                TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }

  void _showNotesDialog(
      BuildContext context, WidgetRef ref, Appointment apt) {
    final notesCtrl =
        TextEditingController(text: apt.notes ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Consultation Notes'),
        content: TextField(
          controller: notesCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText:
                'Write your notes about this consultation…',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00695C),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              ref
                  .read(appointmentProvider.notifier)
                  .updateByDoctor(apt.id,
                      notes: notesCtrl.text.trim());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notes saved.'),
                  backgroundColor: Color(0xFF4CAF50),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCompleteDialog(
      BuildContext context, WidgetRef ref, Appointment apt) {
    final summaryCtrl = TextEditingController(
        text: apt.afterVisitSummary ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Complete Appointment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patient: ${apt.patientName}',
                style: const TextStyle(
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            const Text('After-visit summary (optional):',
                style: TextStyle(fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: summaryCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText:
                    'Diagnosis, recommendations, follow-up…',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              ref.read(appointmentProvider.notifier).complete(
                    apt.id,
                    summary: summaryCtrl.text.trim().isEmpty
                        ? null
                        : summaryCtrl.text.trim(),
                  );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Appointment marked as completed.'),
                  backgroundColor: Color(0xFF4CAF50),
                ),
              );
            },
            child: const Text('Mark Complete'),
          ),
        ],
      ),
    );
  }
}
