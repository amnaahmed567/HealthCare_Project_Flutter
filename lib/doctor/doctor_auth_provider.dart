import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/doctor.dart';
import '../data/mock_doctors.dart';
import '../services/doctor_storage_service.dart';

// All doctors share the same default password
const kDoctorPassword = 'Doctor@1234';

class DoctorAuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final String? error;
  final Doctor? doctor;

  const DoctorAuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.error,
    this.doctor,
  });

  DoctorAuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    String? error,
    Doctor? doctor,
    bool clearError = false,
    bool clearDoctor = false,
  }) =>
      DoctorAuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        isLoading: isLoading ?? this.isLoading,
        error: clearError ? null : (error ?? this.error),
        doctor: clearDoctor ? null : (doctor ?? this.doctor),
      );
}

class DoctorAuthNotifier extends StateNotifier<DoctorAuthState> {
  DoctorAuthNotifier() : super(const DoctorAuthState());

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final doctorId = prefs.getString('doctor_logged_in_id');
    if (doctorId == null) return;
    final doctors = await DoctorStorageService.loadDoctors();
    final doctor = doctors.firstWhere((d) => d.id == doctorId,
        orElse: () => kMockDoctors.first);
    state = state.copyWith(isLoggedIn: true, doctor: doctor);
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 600));

    if (password.trim() != kDoctorPassword) {
      state = state.copyWith(
          isLoading: false, error: 'Invalid email or password.');
      return;
    }

    final doctors = await DoctorStorageService.loadDoctors();
    Doctor? found;
    try {
      found = doctors.firstWhere(
          (d) => d.email.toLowerCase() == email.trim().toLowerCase());
    } catch (_) {
      found = null;
    }

    if (found == null) {
      state = state.copyWith(
          isLoading: false, error: 'No doctor account found with this email.');
      return;
    }

    if (!found.isActive) {
      state = state.copyWith(
          isLoading: false,
          error: 'Your account has been deactivated. Contact admin.');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('doctor_logged_in_id', found.id);

    state = state.copyWith(
        isLoggedIn: true, isLoading: false, doctor: found);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('doctor_logged_in_id');
    state = const DoctorAuthState();
  }

  /// Refresh the doctor's own profile from storage (e.g. after admin edits).
  Future<void> refreshDoctor() async {
    final doctorId = state.doctor?.id;
    if (doctorId == null) return;
    final doctors = await DoctorStorageService.loadDoctors();
    try {
      final updated = doctors.firstWhere((d) => d.id == doctorId);
      state = state.copyWith(doctor: updated);
    } catch (_) {}
  }
}

final doctorAuthProvider =
    StateNotifierProvider<DoctorAuthNotifier, DoctorAuthState>(
  (ref) => DoctorAuthNotifier(),
);
