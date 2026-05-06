import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/doctor_provider.dart';
import 'admin_auth_provider.dart';
import 'admin_doctor_form_page.dart';
import '../auth_screen.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  static const Color _primary = Color(0xFF1A237E);
  static const Color _accent = Color(0xFF3D7BF7);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctors = ref.watch(doctorProvider).allDoctors;

    final totalDoctors = doctors.length;
    final activeDoctors = doctors.where((d) => d.isActive).length;
    final onlineDoctors =
        doctors.where((d) => d.isOnline && d.isActive).length;
    final verifiedDoctors =
        doctors.where((d) => d.isVerified && d.isActive).length;
    final inactiveDoctors = doctors.where((d) => !d.isActive).length;

    // Specialty breakdown (active only)
    final Map<String, int> bySpecialty = {};
    for (final d in doctors.where((d) => d.isActive)) {
      bySpecialty[d.specialty] = (bySpecialty[d.specialty] ?? 0) + 1;
    }
    final sortedSpecialties = bySpecialty.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── App Bar ────────────────────────────────────────────────
            SliverAppBar(
              backgroundColor: _primary,
              expandedHeight: 120,
              pinned: true,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout_rounded,
                      color: Colors.white),
                  tooltip: 'Logout',
                  onPressed: () async {
                    await ref.read(adminAuthProvider.notifier).logout();
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AuthScreen()),
                      (_) => false,
                    );
                  },
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsets.only(left: 20, bottom: 16),
                title: const Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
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
                    // ── Stats grid ──────────────────────────────────────
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.55,
                      children: [
                        _StatCard(
                          label: 'Total Doctors',
                          value: '$totalDoctors',
                          icon: Icons.people_rounded,
                          color: _accent,
                        ),
                        _StatCard(
                          label: 'Active',
                          value: '$activeDoctors',
                          icon: Icons.check_circle_rounded,
                          color: const Color(0xFF4CAF50),
                        ),
                        _StatCard(
                          label: 'Online Now',
                          value: '$onlineDoctors',
                          icon: Icons.wifi_rounded,
                          color: const Color(0xFF00BCD4),
                        ),
                        _StatCard(
                          label: 'Verified',
                          value: '$verifiedDoctors',
                          icon: Icons.verified_rounded,
                          color: const Color(0xFF9C27B0),
                        ),
                      ],
                    ),

                    if (inactiveDoctors > 0) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFEF9A9A)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: Color(0xFFE53935), size: 18),
                            const SizedBox(width: 8),
                            Text(
                              '$inactiveDoctors doctor${inactiveDoctors > 1 ? 's' : ''} currently deactivated',
                              style: const TextStyle(
                                color: Color(0xFFE53935),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // ── Quick Actions ───────────────────────────────────
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _ActionButton(
                            label: 'Add Doctor',
                            icon: Icons.person_add_rounded,
                            color: _accent,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AdminDoctorFormPage(),
                              ),
                            ).then((_) => ref
                                .read(doctorProvider.notifier)
                                .loadDoctors()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ActionButton(
                            label: 'Reset Data',
                            icon: Icons.restore_rounded,
                            color: const Color(0xFFF57C00),
                            onTap: () => _confirmReset(context, ref),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ── Specialty breakdown ─────────────────────────────
                    const Text(
                      'Doctors by Specialty',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    if (sortedSpecialties.isEmpty)
                      Center(
                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'No active doctors',
                            style:
                                TextStyle(color: Colors.grey.shade500),
                          ),
                        ),
                      )
                    else
                      ...sortedSpecialties.map(
                        (entry) => _SpecialtyRow(
                          specialty: entry.key,
                          count: entry.value,
                          fraction: activeDoctors > 0
                              ? entry.value / activeDoctors
                              : 0,
                        ),
                      ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Doctor Data?'),
        content: const Text(
          'This will discard all admin changes and restore the original 10 doctors. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF57C00),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(doctorProvider.notifier).resetToDefaults();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Doctor data reset to defaults.'),
                  backgroundColor: Color(0xFF4CAF50),
                ),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: color,
                  height: 1,
                ),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Action Button ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Specialty Row ────────────────────────────────────────────────────────────

class _SpecialtyRow extends StatelessWidget {
  final String specialty;
  final int count;
  final double fraction;

  const _SpecialtyRow({
    required this.specialty,
    required this.count,
    required this.fraction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(specialty,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500)),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A237E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: fraction),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 6,
                backgroundColor: const Color(0xFFE8EAF6),
                valueColor: const AlwaysStoppedAnimation(Color(0xFF3D7BF7)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
