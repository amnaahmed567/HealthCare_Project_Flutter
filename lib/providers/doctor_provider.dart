import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/doctor.dart';
import '../data/mock_doctors.dart';
import '../services/doctor_storage_service.dart';

// ── Doctor State ──────────────────────────────────────────────────────────────

class DoctorState {
  final List<Doctor> allDoctors;
  final String searchQuery;
  final String selectedSpecialty; // 'All' means no filter
  final bool isLoading;

  const DoctorState({
    this.allDoctors = const [],
    this.searchQuery = '',
    this.selectedSpecialty = 'All',
    this.isLoading = false,
  });

  /// Only returns active doctors for the patient-facing app.
  List<Doctor> get filteredDoctors {
    return allDoctors.where((d) {
      if (!d.isActive) return false; // hide deactivated doctors

      final matchesQuery = searchQuery.isEmpty ||
          d.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          d.specialty.toLowerCase().contains(searchQuery.toLowerCase()) ||
          d.hospital.toLowerCase().contains(searchQuery.toLowerCase()) ||
          d.location.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesSpecialty =
          selectedSpecialty == 'All' || d.specialty == selectedSpecialty;

      return matchesQuery && matchesSpecialty;
    }).toList();
  }

  DoctorState copyWith({
    List<Doctor>? allDoctors,
    String? searchQuery,
    String? selectedSpecialty,
    bool? isLoading,
  }) =>
      DoctorState(
        allDoctors: allDoctors ?? this.allDoctors,
        searchQuery: searchQuery ?? this.searchQuery,
        selectedSpecialty: selectedSpecialty ?? this.selectedSpecialty,
        isLoading: isLoading ?? this.isLoading,
      );
}

// ── Doctor Notifier ───────────────────────────────────────────────────────────

class DoctorNotifier extends StateNotifier<DoctorState> {
  DoctorNotifier() : super(const DoctorState());

  /// Loads doctors from SharedPreferences (seeds mock data on first run).
  Future<void> loadDoctors() async {
    state = state.copyWith(isLoading: true);
    final doctors = await DoctorStorageService.loadDoctors();
    state = state.copyWith(allDoctors: doctors, isLoading: false);
  }

  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query);

  void setSpecialty(String specialty) =>
      state = state.copyWith(selectedSpecialty: specialty);

  Doctor? getById(String id) {
    try {
      return state.allDoctors.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Admin operations (called by admin portal) ────────────────────────────

  Future<void> addDoctor(Doctor doctor) async {
    final updated = await DoctorStorageService.addDoctor(doctor);
    state = state.copyWith(allDoctors: updated);
  }

  Future<void> updateDoctor(Doctor doctor) async {
    final updated = await DoctorStorageService.updateDoctor(doctor);
    state = state.copyWith(allDoctors: updated);
  }

  Future<void> deleteDoctor(String id) async {
    final updated = await DoctorStorageService.deleteDoctor(id);
    state = state.copyWith(allDoctors: updated);
  }

  Future<void> resetToDefaults() async {
    final updated = await DoctorStorageService.resetToDefaults();
    state = state.copyWith(allDoctors: updated);
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final doctorProvider = StateNotifierProvider<DoctorNotifier, DoctorState>(
  (ref) => DoctorNotifier(),
);

/// All unique specialties (from loaded data + extras).
final specialtiesProvider = Provider<List<String>>((ref) {
  final docs = ref.watch(doctorProvider).allDoctors;
  final fromData = docs.map((d) => d.specialty).toSet().toList()..sort();
  final all = <String>['All', ...fromData];
  // Fallback to mock specialties if no data yet
  if (fromData.isEmpty) return kSpecialties;
  return all;
});
