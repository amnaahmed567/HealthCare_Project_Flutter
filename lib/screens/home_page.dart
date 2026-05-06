import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import 'profile_screen.dart';
import 'medical_page.dart';
import 'top_doctors_page.dart';
import 'symptom_checker_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _popController;
  late final Animation<double> _quickActionPop1;
  late final Animation<double> _quickActionPop2;
  late final Animation<double> _quickActionPop3;
  Animation<double> _quickActionFade1 = const AlwaysStoppedAnimation(1.0);
  Animation<double> _quickActionFade2 = const AlwaysStoppedAnimation(1.0);
  Animation<double> _quickActionFade3 = const AlwaysStoppedAnimation(1.0);

  bool _headerEmphasized = false;
  bool _tipExpanded = false;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    Animation<double> buildPop(double start, double end) {
      return Tween<double>(begin: 0.70, end: 1.0).animate(
        CurvedAnimation(
          parent: _popController,
          curve: Interval(start, end, curve: Curves.easeOutBack),
        ),
      );
    }

    Animation<double> buildFade(double start, double end) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _popController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    }

    _quickActionPop1 = buildPop(0.00, 0.75);
    _quickActionPop2 = buildPop(0.12, 0.87);
    _quickActionPop3 = buildPop(0.24, 1.00);

    _quickActionFade1 = buildFade(0.00, 0.55);
    _quickActionFade2 = buildFade(0.12, 0.67);
    _quickActionFade3 = buildFade(0.24, 0.80);

    _popController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Future.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() {
          _headerEmphasized = true;
        });
      });
    });
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF3D7BF7);

    return Stack(
      children: [
        // 🔵 Top Header Section
        _buildHeader(),

        // ⚪ Draggable Scrollable Content
        // Adjust the white container height by changing these values (0.0 to 1.0 where 1.0 = 100% of screen):
        // - initialChildSize: Starting height (default position)
        // - minChildSize: Minimum height when dragged down
        // - maxChildSize: Maximum height when dragged up
        DraggableScrollableSheet(
          initialChildSize: 0.62, // Change this value to adjust white container height (currently 70%)
          minChildSize: 0.62,
          maxChildSize: 0.92, // 90% slide up effect
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                child: ListView(
                  controller: scrollController,
                  children: [
                    _buildSearchBar(),
                    const SizedBox(height: 14),
                    _buildTipCard(primaryBlue),
                    const SizedBox(height: 25),
                    _buildQuickActions(primaryBlue),
                    const SizedBox(height: 30),
                    _buildHealthArticles(),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ================= HEADER =================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                      child: Hero(
                        tag: 'user_avatar_hero',
                        child: const CircleAvatar(
                          radius: 25,
                          backgroundImage:
                              AssetImage('assets/images/avatar.jpeg'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Welcome !",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 1200),
                          curve: Curves.easeOut,
                          style: TextStyle(
                            fontSize: _headerEmphasized ? 26 : 14,
                            fontWeight:
                                _headerEmphasized ? FontWeight.bold : FontWeight.w500,
                            color: Colors.black,
                          ),
                          child: Text(
                            ref.watch(authProvider.select(
                                  (s) => s.user?.name.split(' ').first ?? 'User')),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "How is it going today ?",
                  style: TextStyle(
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          Image.asset(
            'assets/images/doctor3.png',
            height: 200,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  // ================= SEARCH =================

  Widget _buildSearchBar() {
    return TextField(
      onSubmitted: (query) {
        if (query.trim().isEmpty) return;
        Navigator.of(context).push(_slideFadeRoute(const TopDoctorsPage()));
      },
      decoration: InputDecoration(
        hintText: "Search doctor, drugs, articles...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: const Color(0xFFF7F7F7),
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildTipCard(Color primaryBlue) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _tipExpanded = !_tipExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: primaryBlue),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Tip of the day',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: _tipExpanded ? 0.5 : 0),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  builder: (context, turns, child) {
                    return RotationTransition(
                      turns: AlwaysStoppedAnimation<double>(turns),
                      child: child,
                    );
                  },
                  child: const Icon(
                    Icons.expand_more,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 280),
              firstCurve: Curves.easeOut,
              secondCurve: Curves.easeOut,
              sizeCurve: Curves.easeOut,
              crossFadeState:
                  _tipExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              firstChild: const Text(
                'Drink water regularly to stay energized.',
                style: TextStyle(color: Colors.black54),
              ),
              secondChild: const Text(
                'Drink water regularly to stay energized.\n\nAim for consistent hydration throughout the day (especially after walking or exercise). Small, frequent sips are often easier than drinking a lot at once.',
                style: TextStyle(color: Colors.black54, height: 1.35),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _tipExpanded ? 'Show less' : 'Read more',
                style: TextStyle(
                  color: primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= QUICK ACTIONS =================

  Widget _buildQuickActions(Color primaryBlue) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        FadeTransition(
          opacity: _quickActionFade1,
          child: ScaleTransition(
            scale: _quickActionPop1,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context)
                    .push(_slideFadeRoute(const TopDoctorsPage()));
              },
              child: _quickItem(Icons.monitor_heart, "Top Doctors", primaryBlue),
            ),
          ),
        ),
        FadeTransition(
          opacity: _quickActionFade2,
          child: ScaleTransition(
            scale: _quickActionPop2,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(_slideFadeRoute(const MedicalPage()));
              },
              child: _quickItem(Icons.medication, "Medical", primaryBlue),
            ),
          ),
        ),
        FadeTransition(
          opacity: _quickActionFade3,
          child: ScaleTransition(
            scale: _quickActionPop3,
            child: GestureDetector(
              onTap: () async {
                final uri = Uri(scheme: 'tel', path: '1122');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                }
              },
              child: _quickItem(Icons.airport_shuttle, "Ambulance", primaryBlue),
            ),
          ),
        ),
        FadeTransition(
          opacity: _quickActionFade3,
          child: ScaleTransition(
            scale: _quickActionPop3,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context)
                    .push(_slideFadeRoute(const SymptomCheckerPage()));
              },
              child: _quickItem(Icons.checklist_outlined, "Symptoms", primaryBlue),
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickItem(IconData icon, String label, Color primaryBlue) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: primaryBlue,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
        const SizedBox(height: 10),
        Text(label),
      ],
    );
  }

  PageRouteBuilder<void> _slideFadeRoute(Widget page) {
    return PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.12, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  // ================= ARTICLES =================

  Widget _buildHealthArticles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              "Health article",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "See all",
              style: TextStyle(color: Color(0xFF3D7BF7)),
            ),
          ],
        ),
        const SizedBox(height: 15),
        _articleCard(),
        const SizedBox(height: 12),
        _articleCard(),
        const SizedBox(height: 12),
        _articleCard(),
        const SizedBox(height: 12),
        _articleCard(),
        const SizedBox(height: 12),
        _articleCard(),
        const SizedBox(height: 12),
        _articleCard(),
      ],
    );
  }

  Widget _articleCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/healthArticle.png',
              height: 60,
              width: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Text(
              "The Impact of COVID-19 on Healthcare Systems",
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const Icon(Icons.bookmark_border),
        ],
      ),
    );
  }
}
