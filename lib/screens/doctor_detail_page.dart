import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/doctor.dart';
import '../providers/auth_provider.dart';
import 'appointment_booking_page.dart';

class DoctorDetailPage extends ConsumerStatefulWidget {
  final Doctor doctor;
  const DoctorDetailPage({super.key, required this.doctor});

  @override
  ConsumerState<DoctorDetailPage> createState() => _DoctorDetailPageState();
}

class _DoctorDetailPageState extends ConsumerState<DoctorDetailPage>
    with SingleTickerProviderStateMixin {
  static const Color _blue = Color(0xFF3D7BF7);
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 550))
      ..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;
    final isSaved =
        ref.watch(authProvider.select((s) => s.user?.savedDoctorIds.contains(doctor.id) ?? false));

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: CustomScrollView(
            slivers: [
              _buildSliverAppBar(doctor, isSaved),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(doctor),
                      const SizedBox(height: 20),
                      _buildStatsRow(doctor),
                      const SizedBox(height: 24),
                      _buildSection('About', doctor.about),
                      const SizedBox(height: 24),
                      _buildAvailability(doctor),
                      const SizedBox(height: 24),
                      _buildTimeSlots(doctor),
                      const SizedBox(height: 32),
                      _buildBookButton(doctor),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(Doctor doctor, bool isSaved) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      actions: [
        IconButton(
          icon: Icon(
            isSaved ? Icons.bookmark : Icons.bookmark_border,
            color: _blue,
          ),
          onPressed: () =>
              ref.read(authProvider.notifier).toggleSavedDoctor(doctor.id),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF3D7BF7), Color(0xFF64B5F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            if (doctor.imageAsset != null)
              Positioned(
                bottom: 0,
                right: 20,
                child: Image.asset(
                  doctor.imageAsset!,
                  height: 190,
                  fit: BoxFit.contain,
                ),
              ),
            Positioned(
              top: 100,
              left: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.specialty,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(Doctor doctor) {
    return Row(
      children: [
        _infoChip(Icons.location_on_outlined, doctor.location),
        const SizedBox(width: 10),
        _infoChip(Icons.local_hospital_outlined, doctor.hospital),
        const Spacer(),
        if (doctor.isOnline)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: Color(0xFF4CAF50), size: 10),
                SizedBox(width: 4),
                Text(
                  'Online',
                  style: TextStyle(
                    color: Color(0xFF4CAF50),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildStatsRow(Doctor doctor) {
    return Row(
      children: [
        _statCard(Icons.star_rounded, '${doctor.rating}', 'Rating', Colors.amber),
        const SizedBox(width: 12),
        _statCard(Icons.people_outline, '${doctor.reviews}+', 'Reviews', _blue),
        const SizedBox(width: 12),
        _statCard(
          Icons.work_history_outlined,
          '${doctor.experienceYears}y',
          'Experience',
          const Color(0xFF9C27B0),
        ),
        const SizedBox(width: 12),
        _statCard(
          Icons.payments_outlined,
          'PKR ${doctor.fee.toInt()}',
          'Per Visit',
          const Color(0xFF4CAF50),
        ),
      ],
    );
  }

  Widget _statCard(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withAlpha(18),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 14,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildAvailability(Doctor doctor) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const fullDays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available Days',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (i) {
            final available = doctor.availableDays.contains(fullDays[i]);
            return _dayChip(days[i], available);
          }),
        ),
      ],
    );
  }

  Widget _dayChip(String label, bool available) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: available ? _blue : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: available ? Colors.white : Colors.grey.shade500,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTimeSlots(Doctor doctor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Time Slots',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: doctor.availableTimeSlots.map((slot) {
            return Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _blue.withAlpha(18),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _blue.withAlpha(60)),
              ),
              child: Text(
                slot,
                style: const TextStyle(
                  color: _blue,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBookButton(Doctor doctor) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AppointmentBookingPage(doctor: doctor),
            ),
          );
        },
        child: const Text('Book Appointment'),
      ),
    );
  }
}
