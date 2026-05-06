import 'package:flutter/material.dart';

class MedicalReport {
  final String id;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String patientEmail;
  final String title;
  final String diagnosis;
  final String prescription;
  final String notes;
  final String reportType; // 'General', 'Lab', 'Prescription', 'Follow-up'
  final DateTime date;
  final Map<String, String> vitals; // e.g. {'BP': '120/80', 'Sugar': '95 mg/dL'}
  final String? appointmentId;

  const MedicalReport({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.patientEmail,
    required this.title,
    this.diagnosis = '',
    this.prescription = '',
    this.notes = '',
    this.reportType = 'General',
    required this.date,
    this.vitals = const {},
    this.appointmentId,
  });

  Color get typeColor {
    switch (reportType) {
      case 'Lab':
        return const Color(0xFF9C27B0);
      case 'Prescription':
        return const Color(0xFF4CAF50);
      case 'Follow-up':
        return const Color(0xFF00BCD4);
      default:
        return const Color(0xFF3D7BF7);
    }
  }

  IconData get typeIcon {
    switch (reportType) {
      case 'Lab':
        return Icons.science_outlined;
      case 'Prescription':
        return Icons.medication_outlined;
      case 'Follow-up':
        return Icons.event_note_outlined;
      default:
        return Icons.description_outlined;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'doctorSpecialty': doctorSpecialty,
        'patientEmail': patientEmail,
        'title': title,
        'diagnosis': diagnosis,
        'prescription': prescription,
        'notes': notes,
        'reportType': reportType,
        'date': date.toIso8601String(),
        'vitals': vitals,
        'appointmentId': appointmentId,
      };

  factory MedicalReport.fromJson(Map<String, dynamic> json) => MedicalReport(
        id: json['id'] as String,
        doctorId: json['doctorId'] as String,
        doctorName: json['doctorName'] as String,
        doctorSpecialty: json['doctorSpecialty'] as String? ?? '',
        patientEmail: json['patientEmail'] as String,
        title: json['title'] as String,
        diagnosis: json['diagnosis'] as String? ?? '',
        prescription: json['prescription'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        reportType: json['reportType'] as String? ?? 'General',
        date: DateTime.parse(json['date'] as String),
        vitals: Map<String, String>.from(
            (json['vitals'] as Map<dynamic, dynamic>?) ?? {}),
        appointmentId: json['appointmentId'] as String?,
      );
}
