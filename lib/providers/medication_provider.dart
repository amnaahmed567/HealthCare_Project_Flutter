import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/medication.dart';

class MedicationNotifier extends StateNotifier<List<Medication>> {
  MedicationNotifier()
      : super([
          Medication(
            id: 'm1',
            name: 'Vitamin D3',
            dosage: '1000 IU',
            frequency: 'Once a day',
            isTaken: false,
            reminderHour: 8,
            reminderMinute: 0,
          ),
          Medication(
            id: 'm2',
            name: 'Omega-3',
            dosage: '500 mg',
            frequency: 'Twice a day',
            isTaken: true,
            reminderHour: 13,
            reminderMinute: 0,
          ),
          Medication(
            id: 'm3',
            name: 'Paracetamol',
            dosage: '500 mg',
            frequency: 'As needed',
            isTaken: false,
          ),
        ]);

  void toggleTaken(String id) {
    state = [
      for (final m in state)
        if (m.id == id) m.copyWith(isTaken: !m.isTaken) else m,
    ];
  }

  void add(Medication medication) {
    state = [medication, ...state];
  }

  void remove(String id) {
    state = state.where((m) => m.id != id).toList();
  }

  void resetAll() {
    state = [for (final m in state) m.copyWith(isTaken: false)];
  }
}

final medicationProvider =
    StateNotifierProvider<MedicationNotifier, List<Medication>>(
  (ref) => MedicationNotifier(),
);
