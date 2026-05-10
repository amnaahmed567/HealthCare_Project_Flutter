import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/appointment_provider.dart';
import 'providers/report_provider.dart';
import 'doctor/doctor_auth_provider.dart';
import 'onboarding_screen.dart';
import 'auth_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase. If it fails, we keep running so the UI can show a
  // helpful error (and we log the root cause for debugging).
  try {
    if (kIsWeb) {
      final opts = DefaultFirebaseOptions.currentPlatform;
      if (opts.apiKey.isEmpty || opts.appId.isEmpty || opts.projectId.isEmpty) {
        throw StateError(
          'Firebase Web is not configured. Add a Web app in Firebase Console, '
          'then set the FIREBASE_WEB_* values (see lib/firebase_options.dart).',
        );
      }
      await Firebase.initializeApp(
        options: opts,
      );
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('Firebase.initializeApp() failed: $e');
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Healthcare',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _opacityLogo = 0.0;
  double _opacityTitle = 0.0;
  double _opacitySubtitle = 0.0;

  @override
  void initState() {
    super.initState();
    
    // Initialize one-time pop-in scale animation
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1100),
      vsync: this,
    );
    
    _animation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _controller.forward();

    // Fade in the center content (staggered): logo -> title -> subtitle.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() {
          _opacityLogo = 1.0;
        });
      });
      Future<void>.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          _opacityTitle = 1.0;
        });
      });
      Future<void>.delayed(const Duration(milliseconds: 2500), () {
        if (!mounted) return;
        setState(() {
          _opacitySubtitle = 1.0;
        });
      });
    });

    // Navigate after delay — check onboarding + auth state
    Future.delayed(const Duration(milliseconds: 3800), () async {
      if (!mounted) return;
      final prefs = await SharedPreferences.getInstance();
      final onboardingSeen = prefs.getBool('onboarding_seen') ?? false;

      // Initialise all providers from SharedPreferences
      await ref.read(authProvider.notifier).init();
      await ref.read(appointmentProvider.notifier).init();
      await ref.read(reportProvider.notifier).loadAll();
      await ref.read(doctorAuthProvider.notifier).init();
      final isLoggedIn = ref.read(authProvider).isLoggedIn;

      if (!mounted) return;
      if (!onboardingSeen) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      } else if (!isLoggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AuthScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF3F8), // soft blue background
      body: Stack(
        children: [

          /// Top Left Decoration
          Positioned(
            top: 60,
            left: 0,
            child: Image.asset(
              'assets/images/image1.png',
              width: 180,
              opacity: const AlwaysStoppedAnimation(0.2),
            ),
          ),

          /// Top Right Decoration
          Positioned(
            top: 60,
            right: 20,
            child: Image.asset(
              'assets/images/image2.png',
              width: 170,
              opacity: const AlwaysStoppedAnimation(0.3),
            ),
          ),

          /// Bottom Left Decoration - Triangle Formation
          Positioned(
            bottom: 0,
            left: 0,
            child: Image.asset(
              'assets/images/image3.png',
              width: 190,
              opacity: const AlwaysStoppedAnimation(0.3),
            ),
          ),
          Positioned(
            bottom: 50,
            left: 80,
            child: Image.asset(
              'assets/images/image3.png',
              width: 190,
              opacity: const AlwaysStoppedAnimation(0.3),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 160,
            child: Image.asset(
              'assets/images/image3.png',
              width: 190,
              opacity: const AlwaysStoppedAnimation(0.3),
            ),
          ),

          /// Bottom Right Decoration
          Positioned(
            bottom: 40,
            right: 20,
            child: Image.asset(
              'assets/images/image4.png',
              width: 180,
              opacity: const AlwaysStoppedAnimation(0.3),
            ),
          ),

          /// Center Content
          Center(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _animation.value,
                  child: child,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  /// Logo
                  AnimatedOpacity(
                    opacity: _opacityLogo,
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeIn,
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 140,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// App Title
                  AnimatedOpacity(
                    opacity: _opacityTitle,
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeIn,
                    child: const Text(
                      "Healthcare",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F3C88),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// Subtitle
                  AnimatedOpacity(
                    opacity: _opacitySubtitle,
                    duration: const Duration(milliseconds: 850),
                    curve: Curves.easeIn,
                    child: const Text(
                      "Medical app",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}