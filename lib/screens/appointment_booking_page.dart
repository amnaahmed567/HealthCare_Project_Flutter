import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../models/doctor.dart';
import '../models/appointment.dart';
import '../providers/appointment_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/auth_provider.dart';
import '../models/app_notification.dart';

class AppointmentBookingPage extends ConsumerStatefulWidget {
  final Doctor doctor;
  const AppointmentBookingPage({super.key, required this.doctor});

  @override
  ConsumerState<AppointmentBookingPage> createState() =>
      _AppointmentBookingPageState();
}

class _AppointmentBookingPageState
    extends ConsumerState<AppointmentBookingPage> {
  static const Color _blue = Color(0xFF3D7BF7);

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedSlot;
  ConsultationType _consultationType = ConsultationType.inPerson;
  bool _isBooking = false;

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Book Appointment'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDoctorCard(doctor),
            const SizedBox(height: 24),
            _buildConsultationType(),
            const SizedBox(height: 24),
            _buildCalendar(doctor),
            const SizedBox(height: 24),
            if (_selectedDay != null) ...[
              _buildTimeSlots(doctor),
              const SizedBox(height: 32),
            ],
            _buildConfirmButton(doctor),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(Doctor doctor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _blue.withAlpha(30),
              borderRadius: BorderRadius.circular(14),
            ),
            child: doctor.imageAsset != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      doctor.imageAsset!,
                      fit: BoxFit.cover,
                    ),
                  )
                : const Icon(Icons.person, color: _blue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctor.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  doctor.specialty,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'PKR ${doctor.fee.toInt()}',
              style: const TextStyle(
                color: Color(0xFF4CAF50),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationType() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Consultation Type',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: ConsultationType.values.map((type) {
            final selected = _consultationType == type;
            IconData icon;
            String label;
            switch (type) {
              case ConsultationType.inPerson:
                icon = Icons.local_hospital_outlined;
                label = 'In-Person';
                break;
              case ConsultationType.video:
                icon = Icons.videocam_outlined;
                label = 'Video';
                break;
              case ConsultationType.chat:
                icon = Icons.chat_bubble_outline;
                label = 'Chat';
                break;
            }
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _consultationType = type),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? _blue : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? _blue : Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          icon,
                          color: selected ? Colors.white : Colors.grey,
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: TextStyle(
                            color: selected ? Colors.white : Colors.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCalendar(Doctor doctor) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Select Date',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          TableCalendar(
            firstDay: DateTime.now(),
            lastDay: DateTime.now().add(const Duration(days: 60)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            enabledDayPredicate: (day) {
              const dayNames = [
                'Monday', 'Tuesday', 'Wednesday',
                'Thursday', 'Friday', 'Saturday', 'Sunday',
              ];
              final name = dayNames[day.weekday - 1];
              return doctor.availableDays.contains(name);
            },
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
                _selectedSlot = null;
              });
            },
            calendarStyle: CalendarStyle(
              selectedDecoration: const BoxDecoration(
                color: _blue,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: _blue.withAlpha(60),
                shape: BoxShape.circle,
              ),
              disabledTextStyle:
                  TextStyle(color: Colors.grey.shade300),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlots(Doctor doctor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Time',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: doctor.availableTimeSlots.map((slot) {
            final selected = _selectedSlot == slot;
            return GestureDetector(
              onTap: () => setState(() => _selectedSlot = slot),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? _blue : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? _blue : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  slot,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildConfirmButton(Doctor doctor) {
    final canBook = _selectedDay != null && _selectedSlot != null;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: canBook && !_isBooking ? () => _confirmBooking(doctor) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: canBook ? _blue : Colors.grey.shade300,
          foregroundColor: canBook ? Colors.white : Colors.grey,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        child: _isBooking
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : Text(
                canBook
                    ? 'Confirm Appointment'
                    : 'Select date & time',
                style: const TextStyle(fontSize: 16),
              ),
      ),
    );
  }

  Future<void> _confirmBooking(Doctor doctor) async {
    setState(() => _isBooking = true);
    await Future.delayed(const Duration(milliseconds: 600));

    // Parse time slot into a DateTime
    final datePart = _selectedDay!;
    final timeParts = _parseTimeSlot(_selectedSlot!);
    final appointmentDt = DateTime(
      datePart.year,
      datePart.month,
      datePart.day,
      timeParts.$1,
      timeParts.$2,
    );

    final user = ref.read(authProvider).user;
    final appointment = Appointment(
      id: 'apt_${DateTime.now().millisecondsSinceEpoch}',
      doctor: doctor,
      dateTime: appointmentDt,
      status: AppointmentStatus.upcoming,
      consultationType: _consultationType,
      patientEmail: user?.email ?? '',
      patientName: user?.name ?? 'Patient',
    );

    ref.read(appointmentProvider.notifier).book(appointment);

    // Add a confirmation notification
    ref.read(notificationProvider.notifier).add(
          AppNotification(
            id: 'n_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Appointment booked!',
            message:
                '${doctor.name} on ${DateFormat('MMM dd').format(appointmentDt)} at $_selectedSlot.',
            time: 'Just now',
            icon: Icons.verified_rounded,
            type: NotificationType.success,
            isUnread: true,
          ),
        );

    if (!mounted) return;
    setState(() => _isBooking = false);

    // Show confirmation
    showDialog(
      context: context,
      builder: (_) => _ConfirmationDialog(
        doctor: doctor,
        appointmentDt: appointmentDt,
        slot: _selectedSlot!,
        type: _consultationType,
      ),
    );
  }

  (int, int) _parseTimeSlot(String slot) {
    // Format: "9:00 AM" or "12:00 PM"
    final parts = slot.split(' ');
    final timeParts = parts[0].split(':');
    int hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    final isPm = parts[1] == 'PM';
    if (isPm && hour != 12) hour += 12;
    if (!isPm && hour == 12) hour = 0;
    return (hour, minute);
  }
}

class _ConfirmationDialog extends StatelessWidget {
  final Doctor doctor;
  final DateTime appointmentDt;
  final String slot;
  final ConsultationType type;

  const _ConfirmationDialog({
    required this.doctor,
    required this.appointmentDt,
    required this.slot,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Color(0xFF4CAF50),
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Appointment Booked!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              doctor.name,
              style: const TextStyle(color: Color(0xFF3D7BF7), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              '${DateFormat('EEEE, MMM dd').format(appointmentDt)} • $slot',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              type.name == 'inPerson' ? 'In-Person' : type.name[0].toUpperCase() + type.name.substring(1),
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Pop dialog + booking page
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
