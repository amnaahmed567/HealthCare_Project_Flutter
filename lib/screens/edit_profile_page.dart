import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/auth_provider.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  static const Color _blue = Color(0xFF3D7BF7);

  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _heartRateCtrl;
  late TextEditingController _weightCtrl;

  String? _selectedGender;
  String? _selectedBloodGroup;
  String? _photoPath;

  bool _saving = false;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _ageCtrl =
        TextEditingController(text: user?.age != null ? '${user!.age}' : '');
    _heartRateCtrl = TextEditingController(
        text:
            user?.heartRateBpm != null ? '${user!.heartRateBpm}' : '');
    _weightCtrl = TextEditingController(
        text: user?.weightKg != null ? '${user!.weightKg}' : '');
    _selectedGender = user?.gender;
    _selectedBloodGroup = user?.bloodGroup;
    _photoPath = user?.photoPath;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _heartRateCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() => _photoPath = picked.path);
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Name cannot be empty')));
      return;
    }
    setState(() => _saving = true);
    await ref.read(authProvider.notifier).updateProfile(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          age: int.tryParse(_ageCtrl.text.trim()),
          gender: _selectedGender,
          bloodGroup: _selectedBloodGroup,
          photoPath: _photoPath,
          heartRateBpm: int.tryParse(_heartRateCtrl.text.trim()),
          weightKg: double.tryParse(_weightCtrl.text.trim()),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated!'),
        backgroundColor: Color(0xFF4CAF50),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(_blue),
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                        color: _blue, fontWeight: FontWeight.w700, fontSize: 15),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildAvatarPicker(),
            const SizedBox(height: 28),
            _buildCompletionBar(),
            const SizedBox(height: 28),
            _section('Personal', [
              _textField(_nameCtrl, 'Full Name', Icons.person_outline),
              const SizedBox(height: 14),
              _textField(_phoneCtrl, 'Phone Number', Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 14),
              _textField(_ageCtrl, 'Age', Icons.cake_outlined,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 14),
              _dropdownField('Gender', _genders, _selectedGender,
                  Icons.wc_outlined, (v) => setState(() => _selectedGender = v)),
            ]),
            const SizedBox(height: 20),
            _section('Health', [
              _dropdownField('Blood Group', _bloodGroups, _selectedBloodGroup,
                  Icons.bloodtype_outlined,
                  (v) => setState(() => _selectedBloodGroup = v)),
              const SizedBox(height: 14),
              _textField(_heartRateCtrl, 'Heart Rate (bpm)',
                  Icons.favorite_outline,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 14),
              _textField(_weightCtrl, 'Weight (kg)', Icons.monitor_weight_outlined,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true)),
            ]),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarPicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _blue.withAlpha(25),
              image: _photoPath != null
                  ? DecorationImage(
                      image: FileImage(File(_photoPath!)),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: _photoPath == null
                ? const Icon(Icons.person, size: 48, color: _blue)
                : null,
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: _blue,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionBar() {
    // Read live, since we haven't saved yet — show current user's fraction
    final fraction =
        ref.watch(authProvider.select((s) => s.user?.completionFraction ?? 0));
    final pct = (fraction * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profile Completion',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              Text(
                '$pct%',
                style: const TextStyle(
                  color: _blue,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              backgroundColor: _blue.withAlpha(25),
              valueColor: const AlwaysStoppedAnimation(_blue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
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
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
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
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  Widget _dropdownField(
    String label,
    List<String> options,
    String? selected,
    IconData icon,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: selected,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      items: options
          .map((o) => DropdownMenuItem(value: o, child: Text(o)))
          .toList(),
    );
  }
}
