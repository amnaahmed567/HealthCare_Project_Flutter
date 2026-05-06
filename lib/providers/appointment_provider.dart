import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/appointment.dart';
import '../services/appointment_storage_service.dart';

// ── Appointment Notifier ──────────────────────────────────────────────────────

class AppointmentNotifier extends StateNotifier<List<Appointment>> {
  AppointmentNotifier() : super(const []);

  /// Load persisted appointments from SharedPreferences on app start.
  Future<void> init() async {
    final stored = await AppointmentStorageService.loadAppointments();
    state = stored;
  }

  Future<void> _persist() =>
      AppointmentStorageService.saveAppointments(state);

  void book(Appointment appointment) {
    state = [appointment, ...state];
    _persist();
  }

  void cancel(String id) {
    state = [
      for (final a in state)
        if (a.id == id)
          a.copyWith(status: AppointmentStatus.cancelled)
        else
          a,
    ];
    _persist();
  }

  void complete(String id, {String? summary, String? notes}) {
    state = [
      for (final a in state)
        if (a.id == id)
          a.copyWith(
            status: AppointmentStatus.completed,
            afterVisitSummary: summary,
            notes: notes,
          )
        else
          a,
    ];
    _persist();
  }

  /// Doctor updates notes/summary for an appointment.
  void updateByDoctor(
      String id, {String? notes, String? afterVisitSummary}) {
    state = [
      for (final a in state)
        if (a.id == id)
          a.copyWith(notes: notes, afterVisitSummary: afterVisitSummary)
        else
          a,
    ];
    _persist();
  }

  List<Appointment> get upcoming => state
      .where((a) => a.status == AppointmentStatus.upcoming)
      .toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  List<Appointment> get completed =>
      state.where((a) => a.status == AppointmentStatus.completed).toList();

  List<Appointment> get cancelled =>
      state.where((a) => a.status == AppointmentStatus.cancelled).toList();

  /// All appointments for a specific doctor (used by doctor portal).
  List<Appointment> forDoctor(String doctorId) =>
      state.where((a) => a.doctor.id == doctorId).toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

  /// All appointments for a specific patient (used by reports).
  List<Appointment> forPatient(String email) =>
      state.where((a) => a.patientEmail == email).toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
}

// ── Provider ──────────────────────────────────────────────────────────────────

final appointmentProvider =
    StateNotifierProvider<AppointmentNotifier, List<Appointment>>(
  (ref) => AppointmentNotifier(),
);

/// Next upcoming appointment (or null) — patient view.
final nextAppointmentProvider = Provider<Appointment?>((ref) {
  final list = ref.watch(appointmentProvider.notifier).upcoming;
  return list.isEmpty ? null : list.first;
});
