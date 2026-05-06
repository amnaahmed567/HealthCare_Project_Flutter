import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/appointment.dart';
import '../data/mock_doctors.dart';

// ── Appointment Notifier ──────────────────────────────────────────────────────

class AppointmentNotifier extends StateNotifier<List<Appointment>> {
  AppointmentNotifier() : super(_seedData());

  static List<Appointment> _seedData() {
    // Seed with one past completed appointment so the history isn't empty.
    final doctor = kMockDoctors.first;
    return [
      Appointment(
        id: 'apt_seed_1',
        doctor: doctor,
        dateTime: DateTime.now().subtract(const Duration(days: 5)),
        status: AppointmentStatus.completed,
        consultationType: ConsultationType.inPerson,
        notes: 'Routine check-up, blood pressure normal.',
        afterVisitSummary:
            'BP: 120/80 mmHg (normal). Advised to continue current diet and exercise routine. '
            'Follow-up in 3 months. No medication changes required.',
      ),
    ];
  }

  void book(Appointment appointment) {
    state = [appointment, ...state];
  }

  void cancel(String id) {
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(status: AppointmentStatus.cancelled) else a,
    ];
  }

  void complete(String id, {String? summary}) {
    state = [
      for (final a in state)
        if (a.id == id)
          a.copyWith(
            status: AppointmentStatus.completed,
            afterVisitSummary: summary,
          )
        else
          a,
    ];
  }

  List<Appointment> get upcoming => state
      .where((a) => a.status == AppointmentStatus.upcoming)
      .toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  List<Appointment> get completed =>
      state.where((a) => a.status == AppointmentStatus.completed).toList();

  List<Appointment> get cancelled =>
      state.where((a) => a.status == AppointmentStatus.cancelled).toList();
}

// ── Provider ──────────────────────────────────────────────────────────────────

final appointmentProvider =
    StateNotifierProvider<AppointmentNotifier, List<Appointment>>(
  (ref) => AppointmentNotifier(),
);

/// Convenience: next upcoming appointment (or null).
final nextAppointmentProvider = Provider<Appointment?>((ref) {
  final notifier = ref.watch(appointmentProvider.notifier);
  final list = notifier.upcoming;
  return list.isEmpty ? null : list.first;
});
