import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/doctor.dart';
import '../providers/doctor_provider.dart';
import 'admin_doctor_form_page.dart';

class AdminDoctorDetailPage extends ConsumerWidget {
  final Doctor doctor;
  const AdminDoctorDetailPage({super.key, required this.doctor});

  static const Color _primary = Color(0xFF1A237E);
  static const Color _accent = Color(0xFF3D7BF7);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Always read the latest version of this doctor from the provider
    final live = ref
        .watch(doctorProvider)
        .allDoctors
        .firstWhere((d) => d.id == doctor.id, orElse: () => doctor);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar ─────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminDoctorFormPage(doctor: live),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: 'Delete',
                onPressed: () => _confirmDelete(context, ref, live),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  if (live.imageAsset != null)
                    Positioned(
                      bottom: 0,
                      right: 20,
                      child: Image.asset(
                        live.imageAsset!,
                        height: 170,
                        fit: BoxFit.contain,
                      ),
                    ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          live.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          live.specialty,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Status toggles ─────────────────────────────────
                  _section(
                    'Account Status',
                    child: Column(
                      children: [
                        _ToggleRow(
                          label: 'Active',
                          subtitle: live.isActive
                              ? 'Visible to patients'
                              : 'Hidden from patients',
                          value: live.isActive,
                          activeColor: const Color(0xFF4CAF50),
                          onChanged: (v) async {
                            await ref
                                .read(doctorProvider.notifier)
                                .updateDoctor(live.copyWith(isActive: v));
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(v
                                    ? '${live.name} is now active.'
                                    : '${live.name} has been deactivated.'),
                                backgroundColor: v
                                    ? const Color(0xFF4CAF50)
                                    : const Color(0xFFE53935),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        _ToggleRow(
                          label: 'Online Now',
                          subtitle: live.isOnline
                              ? 'Available for consultation'
                              : 'Not available online',
                          value: live.isOnline,
                          activeColor: const Color(0xFF00BCD4),
                          onChanged: (v) async {
                            await ref
                                .read(doctorProvider.notifier)
                                .updateDoctor(live.copyWith(isOnline: v));
                          },
                        ),
                        const Divider(height: 1),
                        _ToggleRow(
                          label: 'PMDC Verified',
                          subtitle: live.isVerified
                              ? 'Verified badge shown'
                              : 'No verification badge',
                          value: live.isVerified,
                          activeColor: const Color(0xFF9C27B0),
                          onChanged: (v) async {
                            await ref
                                .read(doctorProvider.notifier)
                                .updateDoctor(
                                    live.copyWith(isVerified: v));
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Profile info ───────────────────────────────────
                  _section(
                    'Profile Information',
                    child: Column(
                      children: [
                        _InfoRow(
                            label: 'Specialty',
                            value: live.specialty),
                        _InfoRow(
                            label: 'Hospital',
                            value: live.hospital),
                        _InfoRow(
                            label: 'Location',
                            value: live.location),
                        _InfoRow(
                            label: 'Experience',
                            value:
                                '${live.experienceYears} years'),
                        _InfoRow(
                            label: 'Fee',
                            value: 'PKR ${live.fee.toInt()}'),
                        _InfoRow(
                            label: 'Rating',
                            value:
                                '${live.rating} ★ (${live.reviews} reviews)'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── About ──────────────────────────────────────────
                  _section(
                    'About',
                    child: Text(
                      live.about,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Availability ───────────────────────────────────
                  _section(
                    'Available Days',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: live.availableDays.map((d) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _accent.withAlpha(20),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: _accent.withAlpha(60)),
                          ),
                          child: Text(
                            d,
                            style: const TextStyle(
                              color: _accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Time Slots ─────────────────────────────────────
                  _section(
                    'Time Slots',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: live.availableTimeSlots.map((s) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            s,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 12,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Edit button ────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit Profile'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AdminDoctorFormPage(doctor: live),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, Doctor d) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Doctor?'),
        content: Text(
          'Are you sure you want to permanently delete ${d.name}? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await ref
                  .read(doctorProvider.notifier)
                  .deleteDoctor(d.id);
              if (!context.mounted) return;
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // go back to list
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${d.name} deleted.'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ── Toggle Row ────────────────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool value;
  final Color activeColor;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: activeColor,
          ),
        ],
      ),
    );
  }
}

// ── Info Row ─────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
