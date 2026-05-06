import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medical_report.dart';

class ReportStorageService {
  static const _key = 'medical_reports_v1';

  static Future<List<MedicalReport>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw) as List;
      return decoded
          .map((e) => MedicalReport.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAll(List<MedicalReport> reports) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(reports.map((r) => r.toJson()).toList()));
  }

  static Future<List<MedicalReport>> addReport(MedicalReport r) async {
    final all = await loadAll();
    all.insert(0, r);
    await saveAll(all);
    return all;
  }

  static Future<List<MedicalReport>> deleteReport(String id) async {
    final all = await loadAll();
    all.removeWhere((r) => r.id == id);
    await saveAll(all);
    return all;
  }

  /// Reports visible to a patient (by their email).
  static Future<List<MedicalReport>> forPatient(String email) async {
    final all = await loadAll();
    return all.where((r) => r.patientEmail == email).toList();
  }

  /// Reports added by a specific doctor.
  static Future<List<MedicalReport>> forDoctor(String doctorId) async {
    final all = await loadAll();
    return all.where((r) => r.doctorId == doctorId).toList();
  }
}
