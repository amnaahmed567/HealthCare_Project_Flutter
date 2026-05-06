import 'package:flutter/material.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 900));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ListView(
              children: [
                SizedBox(height: 20),

                // Heart Rate Card
                const _HeartRateCard(),

                SizedBox(height: 16),

                // Weekly Progress (animated bars)
                const _WeeklyProgressCard(),

                SizedBox(height: 20),

                // Blood & Weight Row
                const _InfoRow(),

                SizedBox(height: 30),

                // Latest Report Title
                const Text(
                  "Latest report",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E3A59),
                  ),
                ),

                SizedBox(height: 15),

                const _ReportCard(date: "Jul 10, 2023"),
                SizedBox(height: 12),
                const _ReportCard(date: "Jul 5, 2023"),

                SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//
// ================= HEART RATE CARD =================
//

class _HeartRateCard extends StatelessWidget {
  const _HeartRateCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFC9D4E6), // soft blue tone
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left Text Section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "Heart rate",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "97",
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      height: 1,
                      color: Color(0xFF2E2E2E),
                    ),
                  ),
                  SizedBox(width: 6),
                  Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      "bpm",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Right Trend Chart (animated line draw)
          const SizedBox(
            width: 120,
            height: 70,
            child: _TrendChart(),
          ),
        ],
      ),
    );
  }
}

class _TrendChart extends StatefulWidget {
  const _TrendChart();

  @override
  State<_TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<_TrendChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progress = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        return CustomPaint(
          painter: _TrendLinePainter(progress: _progress.value),
        );
      },
    );
  }
}

class _TrendLinePainter extends CustomPainter {
  const _TrendLinePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = const Color(0xFF2E2E2E)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final paintDots = Paint()
      ..color = const Color(0xFF2E2E2E)
      ..style = PaintingStyle.fill;

    // Simple upward-trend points (relative to size)
    final points = <Offset>[
      Offset(size.width * 0.05, size.height * 0.75),
      Offset(size.width * 0.28, size.height * 0.55),
      Offset(size.width * 0.50, size.height * 0.65),
      Offset(size.width * 0.70, size.height * 0.35),
      Offset(size.width * 0.95, size.height * 0.25),
    ];

    // Build path
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    // Draw only a portion of the path based on progress
    final metrics = path.computeMetrics().toList(growable: false);
    if (metrics.isEmpty) return;

    final metric = metrics.first;
    final length = metric.length;
    final extracted = metric.extractPath(0, length * progress);
    canvas.drawPath(extracted, paintLine);

    // Draw dot at the animated end for a nicer effect
    final tangent = metric.getTangentForOffset(length * progress);
    if (tangent != null) {
      canvas.drawCircle(tangent.position, 4, paintDots);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

//
// ================= BLOOD + WEIGHT ROW =================
//

class _InfoRow extends StatelessWidget {
  const _InfoRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _SmallInfoCard(
            color: Color.fromARGB(177, 216, 130, 151),
            iconColor: Color(0xFF9C4A6B),
            icon: Icons.water_drop,
            title: "Blood Group",
            value: "A+",
          ),
        ),
        SizedBox(width: 15),
        Expanded(
          child: _SmallInfoCard(
            color: Color(0xFFFBF0DC),
            iconColor: Color(0xFFD2B47D),
            icon: Icons.monitor_weight,
            title: "Weight",
            value: "103lbs",
          ),
        ),
      ],
    );
  }
}

class _SmallInfoCard extends StatelessWidget {
  final Color color;
  final Color iconColor;
  final IconData icon;
  final String title;
  final String value;

  const _SmallInfoCard({
    required this.color,
    required this.iconColor,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 22,
            color: iconColor,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E2E2E),
            ),
          ),
        ],
      ),
    );
  }
}

//
// ================= REPORT CARD =================
//

class _ReportCard extends StatelessWidget {
  final String date;

  const _ReportCard({required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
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
          // File Icon Box
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFE3EBF8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.description,
              color: Color(0xFF3D7BF7),
              size: 22,
            ),
          ),

          const SizedBox(width: 15),

          // Text Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "General report",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E3A59),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          // Three Dots
          const Icon(
            Icons.more_horiz,
            color: Colors.black54,
          ),
        ],
      ),
    );
  }
}

class _WeeklyProgressCard extends StatelessWidget {
  const _WeeklyProgressCard();

  @override
  Widget build(BuildContext context) {
    // Example weekly values (0..1). Replace with real data later.
    const labels = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const values = <double>[0.55, 0.75, 0.62, 0.90, 0.70, 0.45, 0.65];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Progress',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2E3A59),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(values.length, (index) {
              return _AnimatedBar(
                label: labels[index],
                value: values[index],
                delay: Duration(milliseconds: 80 * index),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _AnimatedBar extends StatefulWidget {
  const _AnimatedBar({
    required this.label,
    required this.value,
    required this.delay,
  });

  final String label;
  final double value;
  final Duration delay;

  @override
  State<_AnimatedBar> createState() => _AnimatedBarState();
}

class _AnimatedBarState extends State<_AnimatedBar> {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(widget.delay, () {
        if (!mounted) return;
        setState(() {
          _started = true;
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    const maxBarHeight = 70.0;
    const barWidth = 10.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: 0,
            end: _started ? widget.value.clamp(0.0, 1.0) : 0,
          ),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, _) {
            final barHeight = maxBarHeight * animatedValue;
            return SizedBox(
              height: maxBarHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: barWidth,
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3D7BF7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          widget.label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}