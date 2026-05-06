import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'doctor_auth_provider.dart';
import '../providers/doctor_provider.dart';
import '../auth_screen.dart';

class DoctorProfilePage extends ConsumerWidget {
  const DoctorProfilePage({super.key});

  static const Color _primary = Color(0xFF00695C);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctor = ref.watch(doctorAuthProvider).doctor;
    if (doctor == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F6),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: _primary,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded,
                    color: Colors.white),
                tooltip: 'Refresh from admin',
                onPressed: () async {
                  await ref
                      .read(doctorAuthProvider.notifier)
                      .refreshDoctor();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Profile refreshed.'),
                        backgroundColor: Color(0xFF00695C)),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded,
                    color: Colors.white),
                onPressed: () async {
                  await ref
                      .read(doctorAuthProvider.notifier)
                      .logout();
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
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF00695C),
                          Color(0xFF26A69A)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  if (doctor.imageAsset != null)
                    Positioned(
                      bottom: 0,
                      right: 20,
                      child: Image.asset(
                        doctor.imageAsset!,
                        height: 165,
                        fit: BoxFit.contain,
                      ),
                    ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(doctor.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700)),
                        Text(doctor.specialty,
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (doctor.isVerified)
                              _badge(
                                  Icons.verified,
                                  'PMDC Verified',
                                  Colors.white,
                                  Colors.white30),
                            const SizedBox(width: 8),
                            _badge(
                              Icons.circle,
                              doctor.isOnline
                                  ? 'Online'
                                  : 'Offline',
                              doctor.isOnline
                                  ? const Color(0xFF4CAF50)
                                  : Colors.grey,
                              Colors.white30,
                            ),
                          ],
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
                  // ── Online toggle ──────────────────────────────
                  _card(
                    child: Row(
                      children: [
                        const Icon(Icons.wifi_rounded,
                            color: Color(0xFF00695C), size: 20),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text('Online Status',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700)),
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

                  const SizedBox(height: 14),

                  // ── Profile info ───────────────────────────────
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Profile Details',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF00695C))),
                        const SizedBox(height: 12),
                        _infoRow('Specialty', doctor.specialty),
                        _infoRow('Hospital', doctor.hospital),
                        _infoRow('Location', doctor.location),
                        _infoRow('Experience',
                            '${doctor.experienceYears} years'),
                        _infoRow('Consultation Fee',
                            'PKR ${doctor.fee.toInt()}'),
                        _infoRow('Rating',
                            '${doctor.rating} ★ (${doctor.reviews} reviews)'),
                        _infoRow('Login Email', doctor.email),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ── Availability ───────────────────────────────
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Available Days',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF00695C))),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: doctor.availableDays.map((d) =>
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _primary.withAlpha(20),
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(d,
                                    style: const TextStyle(
                                        color: _primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              )).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ── About ──────────────────────────────────────
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('About',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF00695C))),
                        const SizedBox(height: 8),
                        Text(doctor.about,
                            style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                                height: 1.5)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Logout ─────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Sign Out'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        await ref
                            .read(doctorAuthProvider.notifier)
                            .logout();
                        if (!context.mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AuthScreen()),
                          (_) => false,
                        );
                      },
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

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _badge(
      IconData icon, String label, Color iconColor, Color bg) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: iconColor),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
