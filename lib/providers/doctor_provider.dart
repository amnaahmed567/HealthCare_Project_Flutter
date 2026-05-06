import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/doctor.dart';
import '../data/mock_doctors.dart';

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

  List<Doctor> get filteredDoctors {
    return allDoctors.where((d) {
      final matchesQuery = searchQuery.isEmpty ||
          d.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          d.specialty.toLowerCase().contains(searchQuery.toLowerCase()) ||
          d.hospital.toLowerCase().contains(searchQuery.toLowerCase()) ||
          d.location.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesSpecialty = selectedSpecialty == 'All' ||
          d.specialty == selectedSpecialty;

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

  /// Simulates a network fetch with shimmer.
  /// When Firestore is connected: replace with a Firestore query.
  Future<void> loadDoctors() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 900)); // simulate latency
    state = state.copyWith(
      allDoctors: kMockDoctors,
      isLoading: false,
    );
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
}

// ── Provider ──────────────────────────────────────────────────────────────────

final doctorProvider = StateNotifierProvider<DoctorNotifier, DoctorState>(
  (ref) => DoctorNotifier(),
);
