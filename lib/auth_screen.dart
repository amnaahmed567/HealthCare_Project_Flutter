import 'package:flutter/material.dart';
import 'sign_in_screen.dart';
import 'admin/admin_login_screen.dart';
import 'doctor/doctor_login_screen.dart';

PageRouteBuilder<T> _slideRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final offsetAnimation = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

      return SlideTransition(
        position: offsetAnimation,
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              /// Logo
              Hero(
                tag: 'app_logo_hero',
                child: Image.asset(
                  "assets/images/logo.png",
                  height: 110,
                ),
              ),

              const SizedBox(height: 25),

              /// Title
              const Text(
                "Healthcare",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E3A59),
                ),
              ),

              const SizedBox(height: 30),

              /// Heading
              const Text(
                "Let's get started!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 8),

              /// Subtitle
              const Text(
                "Login to Stay healthy and fit",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 40),

              /// Login Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3D7BF7),
                    padding: const EdgeInsets.symmetric(horizontal: 100),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      _slideRoute(const SignInScreen(initialIsLogin: true)),
                    );
                  },
                  child: const Text(
                    "Login",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// Sign Up Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 100),
                    side: const BorderSide(
                      color: Color(0xFF3D7BF7),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      _slideRoute(const SignInScreen(initialIsLogin: false)),
                    );
                  },
                  child: const Text(
                    "Sign Up",
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF3D7BF7),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 36),

              /// Admin Portal divider
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'Staff Access',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                ],
              ),

              const SizedBox(height: 16),

              /// Staff portals row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StaffButton(
                    icon: Icons.medical_services_outlined,
                    label: 'Doctor Portal',
                    color: const Color(0xFF00695C),
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const DoctorLoginScreen())),
                  ),
                  const SizedBox(width: 12),
                  _StaffButton(
                    icon: Icons.admin_panel_settings_outlined,
                    label: 'Admin Portal',
                    color: const Color(0xFF1A237E),
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AdminLoginScreen())),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Staff portal button ───────────────────────────────────────────────────────

class _StaffButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _StaffButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: color.withAlpha(14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(50)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 17),
            const SizedBox(width: 7),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
