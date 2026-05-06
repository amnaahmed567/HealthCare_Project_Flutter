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
  final String patientEmail; // links to patient account
  final String patientName;

  const Appointment({
    required this.id,
    required this.doctor,
    required this.dateTime,
    required this.status,
    this.consultationType = ConsultationType.inPerson,
    this.notes,
    this.afterVisitSummary,
    this.patientEmail = '',
    this.patientName = 'Patient',
  });

  Appointment copyWith({
    AppointmentStatus? status,
    String? afterVisitSummary,
    String? notes,
    bool clearSummary = false,
  }) =>
      Appointment(
        id: id,
        doctor: doctor,
        dateTime: dateTime,
        status: status ?? this.status,
        consultationType: consultationType,
        notes: notes ?? this.notes,
        afterVisitSummary:
            clearSummary ? null : (afterVisitSummary ?? this.afterVisitSummary),
        patientEmail: patientEmail,
        patientName: patientName,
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

  // ── JSON ─────────────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctor': doctor.toJson(),
        'dateTime': dateTime.toIso8601String(),
        'status': status.name,
        'consultationType': consultationType.name,
        'notes': notes,
        'afterVisitSummary': afterVisitSummary,
        'patientEmail': patientEmail,
        'patientName': patientName,
      };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as String,
        doctor: Doctor.fromJson(json['doctor'] as Map<String, dynamic>),
        dateTime: DateTime.parse(json['dateTime'] as String),
        status: AppointmentStatus.values
            .byName(json['status'] as String? ?? 'upcoming'),
        consultationType: ConsultationType.values
            .byName(json['consultationType'] as String? ?? 'inPerson'),
        notes: json['notes'] as String?,
        afterVisitSummary: json['afterVisitSummary'] as String?,
        patientEmail: json['patientEmail'] as String? ?? '',
        patientName: json['patientName'] as String? ?? 'Patient',
      );
}
