import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/doctor.dart';
import '../data/mock_doctors.dart';

/// Persists the doctor list to SharedPreferences as JSON.
/// Both the patient app and admin portal use this service so changes
/// made by admin are instantly visible to patients on the same device.
class DoctorStorageService {
  static const _kDoctorsKey = 'doctors_data_v1';

  // ── Load ──────────────────────────────────────────────────────────────────

  /// Loads doctors from SharedPreferences.
  /// On first run (key missing) seeds with mock data.
  static Future<List<Doctor>> loadDoctors() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kDoctorsKey);
    if (raw == null) {
      await saveDoctors(kMockDoctors);
      return List<Doctor>.from(kMockDoctors);
    }
    try {
      final List decoded = jsonDecode(raw) as List;
      return decoded
          .map((e) => Doctor.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Corrupted data — reset to mock
      await saveDoctors(kMockDoctors);
      return List<Doctor>.from(kMockDoctors);
    }
  }

  // ── Save (full list) ─────────────────────────────────────────────────────

  static Future<void> saveDoctors(List<Doctor> doctors) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(doctors.map((d) => d.toJson()).toList());
    await prefs.setString(_kDoctorsKey, encoded);
  }

  // ── Add ──────────────────────────────────────────────────────────────────

  static Future<List<Doctor>> addDoctor(Doctor doctor) async {
    final doctors = await loadDoctors();
    doctors.add(doctor);
    await saveDoctors(doctors);
    return doctors;
  }

  // ── Update ───────────────────────────────────────────────────────────────

  static Future<List<Doctor>> updateDoctor(Doctor updated) async {
    final doctors = await loadDoctors();
    final idx = doctors.indexWhere((d) => d.id == updated.id);
    if (idx >= 0) {
      doctors[idx] = updated;
    } else {
      doctors.add(updated);
    }
    await saveDoctors(doctors);
    return doctors;
  }

  // ── Delete ───────────────────────────────────────────────────────────────

  static Future<List<Doctor>> deleteDoctor(String id) async {
    final doctors = await loadDoctors();
    doctors.removeWhere((d) => d.id == id);
    await saveDoctors(doctors);
    return doctors;
  }

  // ── Reset to defaults (admin utility) ───────────────────────────────────

  static Future<List<Doctor>> resetToDefaults() async {
    await saveDoctors(kMockDoctors);
    return List<Doctor>.from(kMockDoctors);
  }
}
