import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
// theme_provider import removed — dark mode option removed per design
import '../auth_screen.dart';
import 'appointment_history_page.dart';
import 'edit_profile_page.dart';
import 'top_doctors_page.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {

  final Color primaryBlue = const Color(0xFF3D7BF7);
  final Color lightBackground = const Color(0xFFF7F7F7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 255, 255, 255),
      body: SafeArea(
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // 👤 Avatar
                Hero(
                  tag: 'user_avatar_hero',
                  child: SizedBox(
                    width: 120,
                    height: 120,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: ref.watch(authProvider.select(
                                (s) => s.user?.completionFraction ?? 0.70))),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return SizedBox(
                              width: 116,
                              height: 116,
                              child: CircularProgressIndicator(
                                value: value,
                                strokeWidth: 6,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  primaryBlue,
                                ),
                              ),
                            );
                          },
                        ),
                        Builder(builder: (context) {
                          final photoPath = ref.watch(authProvider.select((s) => s.user?.photoPath));
                          ImageProvider? imageProvider;
                          if (photoPath != null && File(photoPath).existsSync()) {
                            imageProvider = FileImage(File(photoPath));
                          } else {
                            imageProvider = const AssetImage('assets/images/avatar.jpeg');
                          }
                          return CircleAvatar(
                            radius: 50,
                            backgroundImage: imageProvider,
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  "Profile completion",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 10),

                // 👤 Name + Email
                Text(
                  ref.watch(authProvider.select(
                      (s) => s.user?.name ?? 'User')),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ref.watch(authProvider.select(
                      (s) => s.user?.email ?? '')),
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade500,
                  ),
                ),

                const SizedBox(height: 30),

                // 📊 Health Stats Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStat(
                          icon: Icons.favorite,
                          label: "Heart rate",
                          value: ref.watch(authProvider.select(
                              (s) => s.user?.heartRateBpm != null
                                  ? '${s.user!.heartRateBpm}bpm'
                                  : '—')),
                        ),
                        _divider(),
                        _buildStat(
                          icon: Icons.local_fire_department,
                          label: "Calories",
                          value: "756cal",
                        ),
                        _divider(),
                        _buildStat(
                          icon: Icons.monitor_weight,
                          label: "Weight",
                          value: ref.watch(authProvider.select(
                              (s) => s.user?.weightKg != null
                                  ? '${s.user!.weightKg}kg'
                                  : '—')),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                const SizedBox(height: 18),

                // 📋 Menu List
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _menuItem(Icons.favorite_border, 'My Saved', onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => const TopDoctorsPage(savedOnly: true)));
                      }),
                      _menuItem(Icons.calendar_today, 'Appointment', onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => const AppointmentHistoryPage()));
                      }),
                      _menuItem(Icons.edit_outlined, 'Edit Profile', onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => const EditProfilePage()));
                      }),
                      _menuItem(Icons.chat_bubble_outline, 'FAQs', onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                            title: const Text('FAQs'),
                            content: const Text(
                              'Q: How do I book an appointment?\nA: Tap a doctor card and press "Book Appointment".\n\nQ: Can I cancel an appointment?\nA: Yes, go to Profile → Appointment and tap Cancel on any upcoming appointment.\n\nQ: How do I update my health data?\nA: Go to Profile → Edit Profile to update weight, heart rate, and more.',
                              style: TextStyle(height: 1.6),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Got it'),
                              ),
                            ],
                          ),
                        );
                      }),
                      _menuItem(Icons.support_agent_outlined, 'Contact Support',
                          onTap: () async {
                        final uri = Uri(
                          scheme: 'mailto',
                          path: 'support@healthcare.app',
                          queryParameters: {
                            'subject': 'Healthcare App Support',
                          },
                        );
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        } else {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Email: support@healthcare.app\nPhone: 042-38900939'),
                              duration: Duration(seconds: 4),
                            ),
                          );
                        }
                      }),
                      _menuItem(Icons.logout, 'Logout', onTap: () {
                        final nav = Navigator.of(context);
                        ref.read(authProvider.notifier).signOut().then((_) {
                          if (!mounted) return;
                          nav.pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const AuthScreen()),
                            (route) => false,
                          );
                        });
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      
    );
  }

  // ================= STAT ITEM =================

  Widget _buildStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          
          child: Icon(
            icon,
            color: primaryBlue,
            size: 37,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: primaryBlue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: primaryBlue,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      height: 60,
      width: 1,
      color: Colors.grey.shade300,
    );
  }

  // ================= MENU ITEM =================

  Widget _menuItem(IconData icon, String title, {VoidCallback? onTap, Widget? trailing}) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryBlue.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: primaryBlue),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          trailing: trailing ??
              const Icon(Icons.chevron_right, color: Colors.grey),
          onTap: onTap,
        ),
        Divider(color: Colors.grey.shade200),
      ],
    );
  }

}
