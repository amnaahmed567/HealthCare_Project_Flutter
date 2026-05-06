import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/medical_report.dart';
import '../services/report_storage_service.dart';

class ReportNotifier extends StateNotifier<List<MedicalReport>> {
  ReportNotifier() : super(const []);

  Future<void> loadAll() async {
    state = await ReportStorageService.loadAll();
  }

  Future<void> addReport(MedicalReport r) async {
    state = await ReportStorageService.addReport(r);
  }

  Future<void> deleteReport(String id) async {
    state = await ReportStorageService.deleteReport(id);
  }

  List<MedicalReport> forPatient(String email) =>
      state.where((r) => r.patientEmail == email).toList();

  List<MedicalReport> forDoctor(String doctorId) =>
      state.where((r) => r.doctorId == doctorId).toList();
}

final reportProvider =
    StateNotifierProvider<ReportNotifier, List<MedicalReport>>(
  (ref) => ReportNotifier(),
);
