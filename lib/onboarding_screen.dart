import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;

  late final AnimationController _fadeController;
  late final Animation<double> _fade;

  static const Duration _fadeInDuration = Duration(milliseconds: 650);
  static const Duration _fadeOutDuration = Duration(milliseconds: 550);
  static const Duration _holdAfterFadeIn = Duration(milliseconds: 250);

  final List<String> images = [
    "assets/images/doctor1.png",
    "assets/images/doctor2.png",
  ];

  final List<String> captions = [
    "Find a lot of specialist\n doctors in one place",
    "Get advice only from a\n doctor you believe in.",
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this);
    _fade = CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);

    _fadeController.addStatusListener((status) async {
      if (!mounted) return;

      if (status == AnimationStatus.completed) {
        await Future<void>.delayed(_holdAfterFadeIn);
        if (!mounted) return;
        _fadeController.duration = _fadeOutDuration;
        await _fadeController.reverse();
      } else if (status == AnimationStatus.dismissed) {
        if (currentIndex < images.length - 1) {
          setState(() {
            currentIndex++;
          });
          _fadeController.duration = _fadeInDuration;
          await _fadeController.forward();
        } else {
          _goToLogin();
        }
      }
    });

    // Start with a fade in of the first image.
    _fadeController.duration = _fadeInDuration;
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    if (!mounted) return;
    _markOnboardingSeen();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  Future<void> _markOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
  }

  void nextPage() {
    if (currentIndex < images.length - 1) {
      setState(() {
        currentIndex++;
      });
    } else {
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [

            /// Top Skip Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 30),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      _goToLogin();
                    },
                    child: const Text(
                      "Skip",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

                      const Spacer(),

                      /// Doctor Image
                      Flexible(
                        child: Center(
                          child: FadeTransition(
                            opacity: _fade,
                            child: Image.asset(
                              images[currentIndex],
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),


            /// Caption
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: FadeTransition(
                opacity: _fade,
                child: Text(
                  captions[currentIndex],
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1.4,
                  ),
                ),
              ),
            ),

                      const Spacer(),

                      /// Bottom Section
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [

                  /// Slider Indicators
                  Row(
                    children: List.generate(
                      images.length,
                      (index) => Container(
                        margin: const EdgeInsets.only(right: 6),
                        height: 6,
                        width: currentIndex == index ? 20 : 8,
                        decoration: BoxDecoration(
                          color: currentIndex == index
                              ? const Color(0xFF3D7BF7)
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),

                  /// Next Button
                  GestureDetector(
                    onTap: nextPage,
                    child: Container(
                      height: 55,
                      width: 55,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3D7BF7),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                      ),
                    ),
                  ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}