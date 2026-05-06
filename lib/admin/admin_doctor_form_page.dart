import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/doctor.dart';
import '../providers/doctor_provider.dart';
import '../data/mock_doctors.dart';

/// Used for both Add (doctor == null) and Edit (doctor != null).
class AdminDoctorFormPage extends ConsumerStatefulWidget {
  final Doctor? doctor;
  const AdminDoctorFormPage({super.key, this.doctor});

  @override
  ConsumerState<AdminDoctorFormPage> createState() =>
      _AdminDoctorFormPageState();
}

class _AdminDoctorFormPageState extends ConsumerState<AdminDoctorFormPage> {
  static const Color _primary = Color(0xFF1A237E);
  static const Color _accent = Color(0xFF3D7BF7);

  bool get _isEditing => widget.doctor != null;

  // ── Text controllers ─────────────────────────────────────────────────────
  late final TextEditingController _nameCtrl;
  late final TextEditingController _hospitalCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _aboutCtrl;
  late final TextEditingController _experienceCtrl;
  late final TextEditingController _feeCtrl;
  late final TextEditingController _reviewsCtrl;
  late final TextEditingController _ratingCtrl;

  // ── Drop-down / toggle fields ────────────────────────────────────────────
  String _specialty = kSpecialties[1]; // default first real specialty
  bool _isVerified = true;
  bool _isOnline = false;
  bool _isActive = true;

  final Set<String> _selectedDays = {};
  final Set<String> _selectedSlots = {};

  bool _saving = false;

  static const List<String> _allDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _allSlots = [
    '8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM', '12:00 PM',
    '1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM', '5:00 PM',
    '6:00 PM', '7:00 PM',
  ];

  static const List<String> _specialties = [
    'Cardiologist',
    'Dermatologist',
    'Pediatrician',
    'Orthopedic',
    'General Physician',
    'Neurologist',
    'Gynecologist',
    'Psychiatrist',
    'Nutritionist',
    'ENT Specialist',
    'Urologist',
    'Ophthalmologist',
    'Endocrinologist',
    'Gastroenterologist',
    'Pulmonologist',
    'Rheumatologist',
    'Oncologist',
    'Physiotherapist',
    'Dentist',
  ];

  @override
  void initState() {
    super.initState();
    final d = widget.doctor;
    _nameCtrl = TextEditingController(text: d?.name ?? '');
    _hospitalCtrl = TextEditingController(text: d?.hospital ?? '');
    _locationCtrl = TextEditingController(text: d?.location ?? '');
    _aboutCtrl = TextEditingController(text: d?.about ?? '');
    _experienceCtrl =
        TextEditingController(text: d?.experienceYears.toString() ?? '');
    _feeCtrl = TextEditingController(text: d?.fee.toInt().toString() ?? '');
    _reviewsCtrl =
        TextEditingController(text: d?.reviews.toString() ?? '0');
    _ratingCtrl = TextEditingController(
        text: d?.rating.toStringAsFixed(1) ?? '4.5');

    if (d != null) {
      _specialty = d.specialty;
      _isVerified = d.isVerified;
      _isOnline = d.isOnline;
      _isActive = d.isActive;
      _selectedDays.addAll(d.availableDays);
      _selectedSlots.addAll(d.availableTimeSlots);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _hospitalCtrl.dispose();
    _locationCtrl.dispose();
    _aboutCtrl.dispose();
    _experienceCtrl.dispose();
    _feeCtrl.dispose();
    _reviewsCtrl.dispose();
    _ratingCtrl.dispose();
    super.dispose();
  }

  // ── Validation + Save ─────────────────────────────────────────────────────

  Future<void> _save() async {
    // Basic validation
    if (_nameCtrl.text.trim().isEmpty) {
      _showError('Doctor name is required.');
      return;
    }
    if (_hospitalCtrl.text.trim().isEmpty) {
      _showError('Hospital name is required.');
      return;
    }
    if (_locationCtrl.text.trim().isEmpty) {
      _showError('Location is required.');
      return;
    }
    if (_aboutCtrl.text.trim().isEmpty) {
      _showError('About / bio is required.');
      return;
    }
    final exp = int.tryParse(_experienceCtrl.text.trim());
    if (exp == null || exp < 0) {
      _showError('Enter a valid experience (years).');
      return;
    }
    final fee = double.tryParse(_feeCtrl.text.trim());
    if (fee == null || fee < 0) {
      _showError('Enter a valid fee (PKR).');
      return;
    }
    if (_selectedDays.isEmpty) {
      _showError('Select at least one available day.');
      return;
    }
    if (_selectedSlots.isEmpty) {
      _showError('Select at least one time slot.');
      return;
    }

    setState(() => _saving = true);

    final rating = double.tryParse(_ratingCtrl.text.trim()) ?? 4.5;
    final reviews = int.tryParse(_reviewsCtrl.text.trim()) ?? 0;

    final doctor = Doctor(
      id: widget.doctor?.id ??
          'doc_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      specialty: _specialty,
      hospital: _hospitalCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      about: _aboutCtrl.text.trim(),
      experienceYears: exp,
      fee: fee,
      rating: rating.clamp(0.0, 5.0),
      reviews: reviews,
      isVerified: _isVerified,
      isOnline: _isOnline,
      isActive: _isActive,
      imageAsset: widget.doctor?.imageAsset, // preserve existing image
      availableDays: _allDays
          .where((d) => _selectedDays.contains(d))
          .toList(), // preserve order
      availableTimeSlots: _allSlots
          .where((s) => _selectedSlots.contains(s))
          .toList(),
    );

    if (_isEditing) {
      await ref.read(doctorProvider.notifier).updateDoctor(doctor);
    } else {
      await ref.read(doctorProvider.notifier).addDoctor(doctor);
    }

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing
            ? '${doctor.name} updated successfully.'
            : '${doctor.name} added successfully.'),
        backgroundColor: const Color(0xFF4CAF50),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFFE53935),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        title: Text(_isEditing ? 'Edit Doctor' : 'Add Doctor',
            style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text('Save',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Basic info ───────────────────────────────────────────
            _sectionCard('Basic Information', [
              _textField(_nameCtrl, 'Full Name *', Icons.person_outline),
              const SizedBox(height: 14),
              _dropdown(
                label: 'Specialty *',
                icon: Icons.local_hospital_outlined,
                value: _specialty,
                items: _specialties,
                onChanged: (v) => setState(() => _specialty = v!),
              ),
              const SizedBox(height: 14),
              _textField(_hospitalCtrl, 'Hospital / Clinic *',
                  Icons.business_outlined),
              const SizedBox(height: 14),
              _textField(
                  _locationCtrl, 'City / Location *', Icons.location_on_outlined),
            ]),

            const SizedBox(height: 16),

            // ── Bio ──────────────────────────────────────────────────
            _sectionCard('About / Bio', [
              TextField(
                controller: _aboutCtrl,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                decoration: _inputDeco(
                    'Describe the doctor\'s background and expertise…',
                    Icons.description_outlined),
              ),
            ]),

            const SizedBox(height: 16),

            // ── Numbers ──────────────────────────────────────────────
            _sectionCard('Statistics', [
              Row(
                children: [
                  Expanded(
                    child: _textField(
                      _experienceCtrl,
                      'Experience (yrs) *',
                      Icons.work_history_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _textField(
                      _feeCtrl,
                      'Fee (PKR) *',
                      Icons.payments_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _textField(
                      _ratingCtrl,
                      'Rating (0-5)',
                      Icons.star_outline,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _textField(
                      _reviewsCtrl,
                      'Review Count',
                      Icons.reviews_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ]),

            const SizedBox(height: 16),

            // ── Toggles ──────────────────────────────────────────────
            _sectionCard('Account Settings', [
              _toggleRow(
                label: 'Active',
                subtitle: 'Visible in patient app',
                value: _isActive,
                activeColor: const Color(0xFF4CAF50),
                onChanged: (v) => setState(() => _isActive = v),
              ),
              const Divider(height: 1),
              _toggleRow(
                label: 'Online Now',
                subtitle: 'Available for live consultation',
                value: _isOnline,
                activeColor: const Color(0xFF00BCD4),
                onChanged: (v) => setState(() => _isOnline = v),
              ),
              const Divider(height: 1),
              _toggleRow(
                label: 'PMDC Verified',
                subtitle: 'Shows verified badge',
                value: _isVerified,
                activeColor: const Color(0xFF9C27B0),
                onChanged: (v) => setState(() => _isVerified = v),
              ),
            ]),

            const SizedBox(height: 16),

            // ── Available Days ───────────────────────────────────────
            _sectionCard('Available Days *', [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allDays.map((day) {
                  final sel = _selectedDays.contains(day);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (sel) {
                        _selectedDays.remove(day);
                      } else {
                        _selectedDays.add(day);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? _primary : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              sel ? _primary : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        day.substring(0, 3),
                        style: TextStyle(
                          color: sel ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ]),

            const SizedBox(height: 16),

            // ── Time Slots ───────────────────────────────────────────
            _sectionCard('Time Slots *', [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allSlots.map((slot) {
                  final sel = _selectedSlots.contains(slot);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (sel) {
                        _selectedSlots.remove(slot);
                      } else {
                        _selectedSlots.add(slot);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: sel ? _accent : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              sel ? _accent : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        slot,
                        style: TextStyle(
                          color: sel ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ]),

            const SizedBox(height: 32),

            // ── Save button ──────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _saving
                    ? const CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5)
                    : Text(
                        _isEditing ? 'Update Doctor' : 'Add Doctor',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Helper Widgets ────────────────────────────────────────────────────────

  Widget _sectionCard(String title, List<Widget> children) {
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _textField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      decoration: _inputDeco(label, icon),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20, color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFFF5F6FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primary, width: 1.5),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Widget _dropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: items.contains(value) ? value : items.first,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: Colors.grey),
        filled: true,
        fillColor: const Color(0xFFF5F6FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      items: items
          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
          .toList(),
    );
  }

  Widget _toggleRow({
    required String label,
    required String subtitle,
    required bool value,
    required Color activeColor,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: activeColor,
          ),
        ],
      ),
    );
  }
}
