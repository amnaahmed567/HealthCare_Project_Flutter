import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'doctor_auth_provider.dart';
import '../providers/report_provider.dart';
import '../providers/appointment_provider.dart';
import '../models/medical_report.dart';
import '../models/appointment.dart';

class DoctorReportsPage extends ConsumerStatefulWidget {
  const DoctorReportsPage({super.key});

  @override
  ConsumerState<DoctorReportsPage> createState() =>
      _DoctorReportsPageState();
}

class _DoctorReportsPageState extends ConsumerState<DoctorReportsPage> {
  static const Color _primary = Color(0xFF00695C);

  @override
  Widget build(BuildContext context) {
    final doctor = ref.watch(doctorAuthProvider).doctor;
    if (doctor == null) return const SizedBox.shrink();

    final reports = ref
        .watch(reportProvider)
        .where((r) => r.doctorId == doctor.id)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F6),
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Text('Patient Reports',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Report'),
        onPressed: () => _showAddReportSheet(context, doctor),
      ),
      body: reports.isEmpty
          ? _buildEmpty()
          : ListView.builder(
              padding:
                  const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: reports.length,
              itemBuilder: (ctx, i) =>
                  _ReportCard(report: reports[i]),
            ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined,
              size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('No reports yet',
              style:
                  TextStyle(color: Colors.grey.shade400, fontSize: 15)),
          const SizedBox(height: 6),
          Text('Tap + to add a report for a patient',
              style:
                  TextStyle(color: Colors.grey.shade400, fontSize: 12)),
        ],
      ),
    );
  }

  void _showAddReportSheet(BuildContext context, dynamic doctor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddReportSheet(doctor: doctor),
    );
  }
}

// ── Report Card ───────────────────────────────────────────────────────────────

class _ReportCard extends ConsumerWidget {
  final MedicalReport report;
  const _ReportCard({required this.report});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = report;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: r.typeColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(r.typeIcon, color: r.typeColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(
                        '${r.patientEmail}  •  ${DateFormat('MMM dd, yyyy').format(r.date)}',
                        style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: r.typeColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(r.reportType,
                    style: TextStyle(
                        color: r.typeColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          if (r.diagnosis.isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow('Diagnosis', r.diagnosis),
          ],
          if (r.prescription.isNotEmpty) ...[
            const SizedBox(height: 4),
            _infoRow('Prescription', r.prescription),
          ],
          if (r.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            _infoRow('Notes', r.notes),
          ],
          if (r.vitals.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: r.vitals.entries.map((e) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F8F6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${e.key}: ${e.value}',
                      style: const TextStyle(fontSize: 11)),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    title: const Text('Delete Report?'),
                    content: Text(
                        'Delete "${r.title}" for ${r.patientEmail}?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          await ref
                              .read(reportProvider.notifier)
                              .deleteReport(r.id);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                        },
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
              },
              child: const Icon(Icons.delete_outline_rounded,
                  size: 18, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 82,
          child: Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: Text(value,
              style: const TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}

// ── Add Report Bottom Sheet ───────────────────────────────────────────────────

class _AddReportSheet extends ConsumerStatefulWidget {
  final dynamic doctor;
  const _AddReportSheet({required this.doctor});

  @override
  ConsumerState<_AddReportSheet> createState() =>
      _AddReportSheetState();
}

class _AddReportSheetState extends ConsumerState<_AddReportSheet> {
  static const Color _primary = Color(0xFF00695C);

  final _titleCtrl = TextEditingController();
  final _diagnosisCtrl = TextEditingController();
  final _prescriptionCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _patientEmailCtrl = TextEditingController();

  // vitals
  final _bpCtrl = TextEditingController();
  final _sugarCtrl = TextEditingController();
  final _tempCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  String _reportType = 'General';
  bool _saving = false;

  static const _types = ['General', 'Lab', 'Prescription', 'Follow-up'];

  // Populate from completed appointments with this doctor
  List<Appointment> _patientAppointments = [];

  @override
  void initState() {
    super.initState();
    _patientAppointments = ref
        .read(appointmentProvider)
        .where((a) =>
            a.doctor.id == widget.doctor.id &&
            a.status == AppointmentStatus.completed)
        .toList();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _diagnosisCtrl.dispose();
    _prescriptionCtrl.dispose();
    _notesCtrl.dispose();
    _patientEmailCtrl.dispose();
    _bpCtrl.dispose();
    _sugarCtrl.dispose();
    _tempCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Report title is required.')));
      return;
    }
    if (_patientEmailCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Patient email is required.')));
      return;
    }

    setState(() => _saving = true);

    final Map<String, String> vitals = {};
    if (_bpCtrl.text.trim().isNotEmpty)
      vitals['BP'] = _bpCtrl.text.trim();
    if (_sugarCtrl.text.trim().isNotEmpty)
      vitals['Sugar'] = _sugarCtrl.text.trim();
    if (_tempCtrl.text.trim().isNotEmpty)
      vitals['Temp'] = _tempCtrl.text.trim();
    if (_weightCtrl.text.trim().isNotEmpty)
      vitals['Weight'] = _weightCtrl.text.trim();

    final report = MedicalReport(
      id: 'rpt_${DateTime.now().millisecondsSinceEpoch}',
      doctorId: widget.doctor.id as String,
      doctorName: widget.doctor.name as String,
      doctorSpecialty: widget.doctor.specialty as String,
      patientEmail: _patientEmailCtrl.text.trim(),
      title: _titleCtrl.text.trim(),
      diagnosis: _diagnosisCtrl.text.trim(),
      prescription: _prescriptionCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      reportType: _reportType,
      date: DateTime.now(),
      vitals: vitals,
    );

    await ref.read(reportProvider.notifier).addReport(report);

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report added for patient.'),
        backgroundColor: Color(0xFF4CAF50),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Add Patient Report',
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700)),
                TextButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF00695C)))
                      : const Text('Save',
                          style: TextStyle(
                              color: Color(0xFF00695C),
                              fontWeight: FontWeight.w700,
                              fontSize: 15)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Patient email (or pick from completed appointments)
                  _label('Patient Email *'),
                  if (_patientAppointments.isNotEmpty)
                    SizedBox(
                      height: 38,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _patientAppointments.length,
                        itemBuilder: (ctx, i) {
                          final apt = _patientAppointments[i];
                          return GestureDetector(
                            onTap: () => setState(
                                () => _patientEmailCtrl.text =
                                    apt.patientEmail),
                            child: Container(
                              margin:
                                  const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _primary.withAlpha(18),
                                borderRadius:
                                    BorderRadius.circular(20),
                                border: Border.all(
                                    color: _primary.withAlpha(50)),
                              ),
                              child: Text(apt.patientName,
                                  style: TextStyle(
                                      color: _primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 6),
                  _field(_patientEmailCtrl, 'Patient email address',
                      Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress),

                  const SizedBox(height: 14),
                  _label('Report Title *'),
                  _field(_titleCtrl, 'e.g. General Check-up Report',
                      Icons.title_outlined),

                  const SizedBox(height: 14),
                  _label('Report Type'),
                  Wrap(
                    spacing: 8,
                    children: _types.map((t) {
                      final sel = _reportType == t;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _reportType = t),
                        child: AnimatedContainer(
                          duration:
                              const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          margin:
                              const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: sel ? _primary : Colors.grey.shade100,
                            borderRadius:
                                BorderRadius.circular(20),
                            border: Border.all(
                              color: sel
                                  ? _primary
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Text(t,
                              style: TextStyle(
                                  color: sel
                                      ? Colors.white
                                      : Colors.black87,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 14),
                  _label('Diagnosis'),
                  _field(_diagnosisCtrl,
                      'Primary diagnosis / findings…',
                      Icons.biotech_outlined,
                      maxLines: 2),

                  const SizedBox(height: 14),
                  _label('Prescription'),
                  _field(_prescriptionCtrl,
                      'Medications prescribed…',
                      Icons.medication_outlined,
                      maxLines: 2),

                  const SizedBox(height: 14),
                  _label('Additional Notes'),
                  _field(_notesCtrl,
                      'Follow-up instructions, lifestyle advice…',
                      Icons.notes_outlined,
                      maxLines: 3),

                  const SizedBox(height: 14),
                  _label('Vitals (optional)'),
                  Row(
                    children: [
                      Expanded(
                          child: _field(
                              _bpCtrl, 'BP (mmHg)', Icons.favorite_outline)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _field(_sugarCtrl, 'Sugar (mg/dL)',
                              Icons.science_outlined)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                          child: _field(
                              _tempCtrl, 'Temp (°C)', Icons.thermostat_outlined)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _field(_weightCtrl, 'Weight (kg)',
                              Icons.monitor_weight_outlined)),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black54)),
    );
  }

  Widget _field(TextEditingController ctrl, String hint, IconData icon,
      {TextInputType keyboardType = TextInputType.text,
      int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: maxLines == 1
            ? Icon(icon, size: 18, color: Colors.grey)
            : null,
        filled: true,
        fillColor: const Color(0xFFF5F6FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
              color: Color(0xFF00695C), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 12),
      ),
    );
  }
}
