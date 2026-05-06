import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/report_provider.dart';
import '../models/medical_report.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 900));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider.select((s) => s.user));
    final heartRate = user?.heartRateBpm ?? 97;
    final bloodGroup = user?.bloodGroup ?? 'A+';
    final weight = user?.weightKg ?? 70.0;
    final weightDisplay = weight == weight.roundToDouble()
        ? '${weight.toInt()}kg'
        : '${weight}kg';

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
                _HeartRateCard(heartRate: heartRate),

                SizedBox(height: 16),

                // Weekly Progress (animated bars)
                const _WeeklyProgressCard(),

                SizedBox(height: 20),

                // Blood & Weight Row
                _InfoRow(bloodGroup: bloodGroup, weightDisplay: weightDisplay),

                SizedBox(height: 30),

                // Latest Report Title
                const Text(
                  "Reports from Doctors",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E3A59),
                  ),
                ),

                SizedBox(height: 15),

                _DoctorReportsList(
                    patientEmail: ref
                        .watch(authProvider.select((s) => s.user?.email ?? ''))),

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
  final int heartRate;
  const _HeartRateCard({required this.heartRate});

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
            children: [
              const Text(
                "Heart rate",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$heartRate',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      height: 1,
                      color: Color(0xFF2E2E2E),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Padding(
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
  final String bloodGroup;
  final String weightDisplay;
  const _InfoRow({required this.bloodGroup, required this.weightDisplay});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SmallInfoCard(
            color: const Color.fromARGB(177, 216, 130, 151),
            iconColor: const Color(0xFF9C4A6B),
            icon: Icons.water_drop,
            title: "Blood Group",
            value: bloodGroup,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _SmallInfoCard(
            color: const Color(0xFFFBF0DC),
            iconColor: const Color(0xFFD2B47D),
            icon: Icons.monitor_weight,
            title: "Weight",
            value: weightDisplay,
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

// ── Doctor Reports List ───────────────────────────────────────────────────────

class _DoctorReportsList extends ConsumerWidget {
  final String patientEmail;
  const _DoctorReportsList({required this.patientEmail});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref
        .watch(reportProvider)
        .where((r) => r.patientEmail == patientEmail)
        .toList();

    if (reports.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.description_outlined,
                  size: 40, color: Colors.grey.shade300),
              const SizedBox(height: 8),
              Text('No reports yet',
                  style: TextStyle(
                      color: Colors.grey.shade400, fontSize: 14)),
              const SizedBox(height: 4),
              Text(
                'Reports added by your doctors will appear here',
                style: TextStyle(
                    color: Colors.grey.shade400, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: reports
          .map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ReportCard(report: r),
              ))
          .toList(),
    );
  }
}

// ── Report Card (tappable) ────────────────────────────────────────────────────

class _ReportCard extends StatelessWidget {
  final MedicalReport report;
  const _ReportCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final r = report;
    return GestureDetector(
      onTap: () => _showDetail(context, r),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: r.typeColor.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(r.typeIcon, color: r.typeColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2E3A59),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${r.doctorName}  •  ${DateFormat('MMM dd, yyyy').format(r.date)}',
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: r.typeColor.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(r.reportType,
                  style: TextStyle(
                      color: r.typeColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context, MedicalReport r) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ReportDetailSheet(report: r),
    );
  }
}

// ── Report Detail Sheet ───────────────────────────────────────────────────────

class _ReportDetailSheet extends StatelessWidget {
  final MedicalReport report;
  const _ReportDetailSheet({required this.report});

  @override
  Widget build(BuildContext context) {
    final r = report;
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [r.typeColor, r.typeColor.withAlpha(180)],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              children: [
                Icon(r.typeIcon, color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                      Text(
                          '${r.doctorName}  •  ${r.doctorSpecialty}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 22),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meta row
                  _metaRow(Icons.calendar_today_outlined,
                      DateFormat('EEEE, MMM dd yyyy').format(r.date)),
                  const SizedBox(height: 6),
                  _metaRow(Icons.local_hospital_outlined,
                      r.doctorSpecialty),
                  const SizedBox(height: 6),
                  _metaRow(Icons.label_outlined, r.reportType),

                  if (r.vitals.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Vitals',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: r.vitals.entries.map((e) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: r.typeColor.withAlpha(18),
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: Text('${e.key}: ${e.value}',
                              style: TextStyle(
                                  color: r.typeColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12)),
                        );
                      }).toList(),
                    ),
                  ],

                  if (r.diagnosis.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _section('Diagnosis', r.diagnosis),
                  ],
                  if (r.prescription.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _section('Prescription', r.prescription),
                  ],
                  if (r.notes.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _section('Doctor\'s Notes', r.notes),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade500),
        const SizedBox(width: 6),
        Text(text,
            style: TextStyle(
                color: Colors.grey.shade700, fontSize: 13)),
      ],
    );
  }

  Widget _section(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 6),
          Text(content,
              style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 13,
                  height: 1.5)),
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