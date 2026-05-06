import 'package:flutter/material.dart';
import 'top_doctors_page.dart';

enum _Step { category, symptoms, duration, severity, result }

class SymptomCheckerPage extends StatefulWidget {
  const SymptomCheckerPage({super.key});

  @override
  State<SymptomCheckerPage> createState() => _SymptomCheckerPageState();
}

class _SymptomCheckerPageState extends State<SymptomCheckerPage>
    with SingleTickerProviderStateMixin {
  static const Color _blue = Color(0xFF3D7BF7);

  _Step _currentStep = _Step.category;
  late AnimationController _ctrl;
  late Animation<double> _fade;

  // Selections
  String? _selectedCategory;
  final Set<String> _selectedSymptoms = {};
  String? _selectedDuration;
  String? _selectedSeverity;

  final Map<String, List<String>> _symptomsByCategory = {
    'Chest & Heart': [
      'Chest pain',
      'Palpitations',
      'Shortness of breath',
      'Swollen ankles',
      'Fatigue',
    ],
    'Skin & Hair': [
      'Rash / redness',
      'Itching',
      'Hair loss',
      'Dry skin',
      'Acne',
    ],
    'Child Health': [
      'Fever',
      'Crying / irritability',
      'Poor appetite',
      'Cough',
      'Ear pain',
    ],
    'Bone & Joint': [
      'Joint pain',
      'Back pain',
      'Swelling',
      'Stiffness',
      'Limited movement',
    ],
    'General': [
      'Fever',
      'Headache',
      'Fatigue',
      'Nausea',
      'Dizziness',
    ],
    'Neurological': [
      'Severe headache',
      'Memory loss',
      'Numbness / tingling',
      'Vision changes',
      'Seizures',
    ],
    'Mental Health': [
      'Persistent sadness',
      'Anxiety',
      'Insomnia',
      'Loss of interest',
      'Mood swings',
    ],
    'Nutrition': [
      'Unintentional weight loss',
      'Weight gain',
      'Vitamin deficiency signs',
      'Poor appetite',
      'Bloating',
    ],
    'ENT': [
      'Ear pain',
      'Sore throat',
      'Runny nose',
      'Hearing loss',
      'Nasal congestion',
    ],
    'Women Health': [
      'Irregular periods',
      'Pelvic pain',
      'Unusual discharge',
      'Breast lump',
      'Pregnancy concerns',
    ],
  };

  final List<String> _durations = [
    'Less than 1 day',
    '1–3 days',
    '4–7 days',
    '1–2 weeks',
    'More than 2 weeks',
  ];

  final List<String> _severities = [
    'Mild — doesn\'t affect daily life',
    'Moderate — limits some activities',
    'Severe — unable to function normally',
    'Emergency — needs immediate care',
  ];

  // Maps category → specialist
  final Map<String, String> _specialtyMap = {
    'Chest & Heart': 'Cardiologist',
    'Skin & Hair': 'Dermatologist',
    'Child Health': 'Pediatrician',
    'Bone & Joint': 'Orthopedic',
    'General': 'General Physician',
    'Neurological': 'Neurologist',
    'Mental Health': 'Psychiatrist',
    'Nutrition': 'Nutritionist',
    'ENT': 'ENT Specialist',
    'Women Health': 'Gynecologist',
  };

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350))
      ..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _nextStep(_Step next) {
    _ctrl.forward(from: 0);
    setState(() => _currentStep = next);
  }

  double get _progress {
    switch (_currentStep) {
      case _Step.category:
        return 0.2;
      case _Step.symptoms:
        return 0.4;
      case _Step.duration:
        return 0.6;
      case _Step.severity:
        return 0.8;
      case _Step.result:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Symptom Checker'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 4,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation(_blue),
            ),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fade,
        child: _buildCurrentStep(),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case _Step.category:
        return _buildCategoryStep();
      case _Step.symptoms:
        return _buildSymptomsStep();
      case _Step.duration:
        return _buildDurationStep();
      case _Step.severity:
        return _buildSeverityStep();
      case _Step.result:
        return _buildResultStep();
    }
  }

  Widget _buildCategoryStep() {
    return _stepWrapper(
      'What area is affected?',
      'Select the category that best describes your concern.',
      GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.0,
        ),
        itemCount: _symptomsByCategory.keys.length,
        itemBuilder: (ctx, i) {
          final cat = _symptomsByCategory.keys.toList()[i];
          final icons = _categoryIcon(cat);
          return _choiceCard(
            label: cat,
            icon: icons,
            selected: _selectedCategory == cat,
            onTap: () {
              setState(() {
                _selectedCategory = cat;
                _selectedSymptoms.clear();
              });
              _nextStep(_Step.symptoms);
            },
          );
        },
      ),
    );
  }

  Widget _buildSymptomsStep() {
    final symptoms = _symptomsByCategory[_selectedCategory] ?? [];
    return _stepWrapper(
      'What symptoms do you have?',
      'Select all that apply.',
      Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: symptoms.map((s) {
                final selected = _selectedSymptoms.contains(s);
                return CheckboxListTile(
                  value: selected,
                  title: Text(s),
                  activeColor: _blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: selected ? _blue.withAlpha(18) : Colors.white,
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _selectedSymptoms.add(s);
                      } else {
                        _selectedSymptoms.remove(s);
                      }
                    });
                  },
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                );
              }).toList(),
            ),
          ),
          _nextButton(
            enabled: _selectedSymptoms.isNotEmpty,
            onTap: () => _nextStep(_Step.duration),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationStep() {
    return _stepWrapper(
      'How long have you had these symptoms?',
      'Please select the best match.',
      Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: _durations.map((d) {
                final selected = _selectedDuration == d;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedDuration = d);
                    _nextStep(_Step.severity);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selected ? _blue : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? _blue : Colors.grey.shade200,
                      ),
                    ),
                    child: Text(
                      d,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeverityStep() {
    return _stepWrapper(
      'How severe are your symptoms?',
      'Rate the impact on your daily activities.',
      Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: _severities.map((s) {
                final selected = _selectedSeverity == s;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedSeverity = s);
                    _nextStep(_Step.result);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selected ? _blue : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? _blue : Colors.grey.shade200,
                      ),
                    ),
                    child: Text(
                      s,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultStep() {
    final specialty = _specialtyMap[_selectedCategory] ?? 'General Physician';
    final isEmergency = _selectedSeverity?.contains('Emergency') ?? false;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isEmergency) ...[
            _emergencyBanner(),
            const SizedBox(height: 20),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3D7BF7), Color(0xFF64B5F6)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Based on your symptoms:',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  specialty,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Recommended specialist for $_selectedCategory concerns',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _summaryCard(),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.search),
              label: Text('Find $specialty Near You'),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TopDoctorsPage(initialSpecialty: specialty),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.refresh, color: _blue),
              label: const Text(
                'Start Over',
                style: TextStyle(color: _blue),
              ),
              onPressed: () {
                setState(() {
                  _currentStep = _Step.category;
                  _selectedCategory = null;
                  _selectedSymptoms.clear();
                  _selectedDuration = null;
                  _selectedSeverity = null;
                });
                _ctrl.forward(from: 0);
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: _blue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emergencyBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your symptoms suggest an emergency. Please call 1122 or visit the nearest ER immediately.',
              style: TextStyle(
                color: Colors.red.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard() {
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
          const Text(
            'Your Symptom Summary',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 12),
          _summaryRow('Category', _selectedCategory ?? '—'),
          _summaryRow(
            'Symptoms',
            _selectedSymptoms.isNotEmpty
                ? _selectedSymptoms.join(', ')
                : '—',
          ),
          _summaryRow('Duration', _selectedDuration ?? '—'),
          _summaryRow('Severity', _selectedSeverity ?? '—'),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepWrapper(String title, String subtitle, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            subtitle,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ),
        Expanded(child: content),
      ],
    );
  }

  Widget _choiceCard({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? _blue : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? _blue : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? Colors.white : _blue, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nextButton({required bool enabled, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: enabled ? onTap : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: enabled ? _blue : Colors.grey.shade300,
          ),
          child: const Text('Next'),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Chest & Heart':
        return Icons.favorite_outline;
      case 'Skin & Hair':
        return Icons.face_outlined;
      case 'Child Health':
        return Icons.child_care_outlined;
      case 'Bone & Joint':
        return Icons.accessibility_new_outlined;
      case 'General':
        return Icons.person_outlined;
      case 'Neurological':
        return Icons.psychology_outlined;
      case 'Mental Health':
        return Icons.spa_outlined;
      case 'Nutrition':
        return Icons.restaurant_outlined;
      case 'ENT':
        return Icons.hearing_outlined;
      case 'Women Health':
        return Icons.pregnant_woman_outlined;
      default:
        return Icons.medical_services_outlined;
    }
  }
}
