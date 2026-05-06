import 'doctor.dart';

enum AppointmentStatus { upcoming, completed, cancelled }

enum ConsultationType { inPerson, video, chat }

class Appointment {
  final String id;
  final Doctor doctor;
  final DateTime dateTime;
  final AppointmentStatus status;
  final ConsultationType consultationType;
  final String? notes;
  final String? afterVisitSummary;

  const Appointment({
    required this.id,
    required this.doctor,
    required this.dateTime,
    required this.status,
    this.consultationType = ConsultationType.inPerson,
    this.notes,
    this.afterVisitSummary,
  });

  Appointment copyWith({
    AppointmentStatus? status,
    String? afterVisitSummary,
    String? notes,
  }) =>
      Appointment(
        id: id,
        doctor: doctor,
        dateTime: dateTime,
        status: status ?? this.status,
        consultationType: consultationType,
        notes: notes ?? this.notes,
        afterVisitSummary: afterVisitSummary ?? this.afterVisitSummary,
      );

  String get statusLabel {
    switch (status) {
      case AppointmentStatus.upcoming:
        return 'Upcoming';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get typeLabel {
    switch (consultationType) {
      case ConsultationType.inPerson:
        return 'In-Person';
      case ConsultationType.video:
        return 'Video';
      case ConsultationType.chat:
        return 'Chat';
    }
  }
}
