import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'doctor_auth_provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/doctor_provider.dart';
import '../auth_screen.dart';

class DoctorDashboardPage extends ConsumerWidget {
  const DoctorDashboardPage({super.key});

  static const Color _primary = Color(0xFF00695C);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(doctorAuthProvider);
    final doctor = auth.doctor;
    if (doctor == null) return const SizedBox.shrink();

    final allAppointments = ref.watch(appointmentProvider);
    final myApts = allAppointments
        .where((a) => a.doctor.id == doctor.id)
        .toList();

    final upcomingApts = myApts
        .where((a) => a.status.name == 'upcoming')
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    final completedCount =
        myApts.where((a) => a.status.name == 'completed').length;
    final cancelledCount =
        myApts.where((a) => a.status.name == 'cancelled').length;

    final today = DateTime.now();
    final todayApts = upcomingApts.where((a) =>
        a.dateTime.year == today.year &&
        a.dateTime.month == today.month &&
        a.dateTime.day == today.day).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F6),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: _primary,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                onPressed: () async {
                  await ref.read(doctorAuthProvider.notifier).logout();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const AuthScreen()),
                    (_) => false,
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dr. ${doctor.name.replaceFirst('Dr. ', '')}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16),
                  ),
                  Text(
                    doctor.specialty,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00695C), Color(0xFF26A69A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Online status toggle ─────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: doctor.isOnline
                                ? const Color(0xFF4CAF50)
                                : Colors.grey.shade400,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            doctor.isOnline
                                ? 'You are online — patients can book you'
                                : 'You are offline',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13),
                          ),
                        ),
                        Switch(
                          value: doctor.isOnline,
                          activeColor: const Color(0xFF4CAF50),
                          onChanged: (v) async {
                            await ref
                                .read(doctorProvider.notifier)
                                .updateDoctor(
                                    doctor.copyWith(isOnline: v));
                            await ref
                                .read(doctorAuthProvider.notifier)
                                .refreshDoctor();
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Stats ─────────────────────────────────────────
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.1,
                    children: [
                      _stat('Total', '${myApts.length}',
                          Icons.people_rounded, _primary),
                      _stat('Done', '$completedCount',
                          Icons.check_circle_rounded,
                          const Color(0xFF4CAF50)),
                      _stat('Today', '${todayApts.length}',
                          Icons.today_rounded,
                          const Color(0xFFF57C00)),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Today's appointments ──────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Today's Appointments",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                      Text(DateFormat('EEE, MMM d').format(today),
                          style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (todayApts.isEmpty)
                    _emptyCard('No appointments today')
                  else
                    ...todayApts.take(5).map((apt) =>
                        _TodayAptCard(apt: apt)),

                  const SizedBox(height: 20),

                  // ── Upcoming (next 3) ─────────────────────────────
                  if (upcomingApts.isNotEmpty &&
                      upcomingApts
                          .where((a) => !todayApts.contains(a))
                          .isNotEmpty) ...[
                    const Text('Upcoming',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    ...upcomingApts
                        .where((a) => !todayApts.contains(a))
                        .take(3)
                        .map((apt) => _TodayAptCard(apt: apt)),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: color)),
          Text(label,
              style: TextStyle(
                  fontSize: 11, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _emptyCard(String msg) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(msg,
              style: TextStyle(color: Colors.grey.shade400)),
        ),
      );
}

class _TodayAptCard extends StatelessWidget {
  final dynamic apt;
  const _TodayAptCard({required this.apt});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF00695C).withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_outline,
                color: Color(0xFF00695C), size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(apt.patientName as String,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                Text(
                  '${DateFormat('h:mm a').format(apt.dateTime as DateTime)}  •  ${apt.typeLabel}',
                  style: TextStyle(
                      color: Colors.grey.shade500, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2F1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('Upcoming',
                style: TextStyle(
                    color: Color(0xFF00695C),
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
