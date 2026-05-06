import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/medication_provider.dart';
import '../models/medication.dart';

class MedicalPage extends ConsumerStatefulWidget {
  const MedicalPage({super.key});

  @override
  ConsumerState<MedicalPage> createState() => _MedicalPageState();
}

class _MedicalPageState extends ConsumerState<MedicalPage>
    with SingleTickerProviderStateMixin {
  final Color primaryBlue = const Color(0xFF3D7BF7);
  final Color lightBackground = const Color(0xFFF7F7F7);

  bool _symptomsExpanded = false;
  bool _bannerVisible = false;

  int _vitalsModeIndex = 0;
  static const List<String> _vitalsModes = ['Normal', 'Elevated', 'High'];

  late final AnimationController _pageController;
  late final Animation<double> _pageFade;
  late final Animation<Offset> _pageSlide;

  @override
  void initState() {
    super.initState();
    _pageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();

    final curved = CurvedAnimation(
      parent: _pageController,
      curve: Curves.easeOutCubic,
    );

    _pageFade = Tween<double>(begin: 0, end: 1).animate(curved);
    _pageSlide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(curved);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        backgroundColor: lightBackground,
        elevation: 0,
        title: const Text(
          'Medical',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryBlue,
        onPressed: () => _showAddMedicationDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            FadeTransition(
              opacity: _pageFade,
              child: SlideTransition(
                position: _pageSlide,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                        child: const Text('Your health snapshot'),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tap cards',
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 16),
                      _buildVitalsCard(),
                      const SizedBox(height: 14),
                      _buildSymptomsCard(),
                      const SizedBox(height: 14),
                      _buildMedicationsCard(),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              top: _bannerVisible ? 12 : -120,
              left: 12,
              right: 12,
              child: _buildBanner(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primaryBlue.withAlpha(45)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: primaryBlue.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.check_rounded, color: primaryBlue),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'New medical note saved',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _bannerVisible = false),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalsCard() {
    final String mode = _vitalsModes[_vitalsModeIndex];
    final _VitalsTheme theme = _vitalsTheme(mode);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        setState(() {
          _vitalsModeIndex = (_vitalsModeIndex + 1) % _vitalsModes.length;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.accent.withAlpha(60)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.accent.withAlpha(26),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(theme.icon, color: theme.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vitals',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.foreground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: theme.foreground,
                    ),
                    child: Text('Status: $mode  •  Tap to change'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.chevron_right, color: Colors.black45),
          ],
        ),
      ),
    );
  }

  Widget _buildSymptomsCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _symptomsExpanded = !_symptomsExpanded),
            child: Row(
              children: [
                Icon(Icons.fact_check_outlined, color: primaryBlue),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Symptoms & notes',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: _symptomsExpanded ? 0.5 : 0),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  builder: (context, turns, child) {
                    return RotationTransition(
                      turns: AlwaysStoppedAnimation<double>(turns),
                      child: child,
                    );
                  },
                  child: const Icon(Icons.expand_more, color: Colors.black54),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 280),
            firstCurve: Curves.easeOutCubic,
            secondCurve: Curves.easeOutCubic,
            sizeCurve: Curves.easeOutCubic,
            crossFadeState: _symptomsExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Tap to expand quick notes.',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('• Mild headache (morning)',
                      style: TextStyle(color: Colors.black54)),
                  SizedBox(height: 6),
                  Text('• Dry cough (2 days)',
                      style: TextStyle(color: Colors.black54)),
                  SizedBox(height: 6),
                  Text('• Drink water and rest',
                      style: TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationsCard() {
    final medications = ref.watch(medicationProvider);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.medication_outlined, color: primaryBlue),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Medications',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (medications.isEmpty)
            const Text('No medications. Tap + to add.',
                style: TextStyle(color: Colors.black54))
          else
            ...medications.map((med) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MedicationTile(medication: med),
              );
            }),
        ],
      ),
    );
  }

  void _showAddMedicationDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController();
    final freqCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Medication'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: dosageCtrl,
              decoration: const InputDecoration(labelText: 'Dosage (e.g. 500mg)'),
            ),
            TextField(
              controller: freqCtrl,
              decoration: const InputDecoration(labelText: 'Frequency (e.g. Twice daily)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                ref.read(medicationProvider.notifier).add(Medication(
                  id: 'med_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  dosage: dosageCtrl.text.trim(),
                  frequency: freqCtrl.text.trim(),
                ));
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  _VitalsTheme _vitalsTheme(String mode) {
    switch (mode) {
      case 'Elevated':
        return _VitalsTheme(
          background: Colors.orange.shade50,
          accent: Colors.orange.shade800,
          foreground: Colors.orange.shade900,
          icon: Icons.trending_up_rounded,
        );
      case 'High':
        return _VitalsTheme(
          background: Colors.red.shade50,
          accent: Colors.red.shade700,
          foreground: Colors.red.shade800,
          icon: Icons.priority_high_rounded,
        );
      case 'Normal':
      default:
        return _VitalsTheme(
          background: Colors.green.shade50,
          accent: Colors.green.shade700,
          foreground: Colors.green.shade900,
          icon: Icons.favorite_rounded,
        );
    }
  }
}

class _MedicationTile extends ConsumerWidget {
  final Medication medication;
  const _MedicationTile({required this.medication});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primaryBlue = const Color(0xFF3D7BF7);
    final taken = medication.isTaken;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () =>
          ref.read(medicationProvider.notifier).toggleTaken(medication.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: taken
              ? primaryBlue.withAlpha(20)
              : const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              scale: taken ? 1.05 : 1.0,
              child: Icon(
                taken
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                color: taken ? primaryBlue : Colors.black45,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medication.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (medication.frequency.isNotEmpty ||
                      medication.dosage.isNotEmpty)
                    Text(
                      [medication.dosage, medication.frequency]
                          .where((s) => s.isNotEmpty)
                          .join(' • '),
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 12),
                    ),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: taken ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              child: Text(
                'Taken',
                style: TextStyle(
                    color: primaryBlue, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicationRow extends StatefulWidget {
  const _MedicationRow({
    required this.primaryBlue,
    required this.name,
    required this.time,
  });

  final Color primaryBlue;
  final String name;
  final String time;

  @override
  State<_MedicationRow> createState() => _MedicationRowState();
}

class _MedicationRowState extends State<_MedicationRow> {
  bool _taken = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _taken = !_taken),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: _taken
              ? widget.primaryBlue.withAlpha(20)
              : const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              scale: _taken ? 1.05 : 1.0,
              child: Icon(
                _taken
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                color: _taken ? widget.primaryBlue : Colors.black45,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.time,
                    style: const TextStyle(
                        color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: _taken ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              child: Text(
                'Taken',
                style: TextStyle(
                  color: widget.primaryBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VitalsTheme {
  const _VitalsTheme({
    required this.background,
    required this.accent,
    required this.foreground,
    required this.icon,
  });

  final Color background;
  final Color accent;
  final Color foreground;
  final IconData icon;
}
