import 'package:flutter/material.dart';

import '../../services/doctor/patient_access_service.dart';
import 'doctor_patient_report_viewer_screen.dart';

class DoctorPatientReportsScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const DoctorPatientReportsScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<DoctorPatientReportsScreen> createState() =>
      _DoctorPatientReportsScreenState();
}

class _DoctorPatientReportsScreenState
    extends State<DoctorPatientReportsScreen> {
  final PatientAccessService _accessService = PatientAccessService();

  late Future<List<Map<String, dynamic>>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    _reportsFuture = _accessService.fetchPatientReports(widget.patientId);
  }

  Future<void> _refreshReports() async {
    setState(_loadReports);
    await _reportsFuture;
  }

  void _openReport(Map<String, dynamic> report) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DoctorPatientReportViewerScreen(
          report: report,
          patientId: widget.patientId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA),
      appBar: AppBar(
        title: Text("${widget.patientName}'s Reports"),
        backgroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshReports,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _reportsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 100),
                  Center(
                    child: Text(
                      'Could not load medical reports.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            }

            final reports = snapshot.data ?? [];

            if (reports.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(
                    Icons.folder_open_outlined,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'No medical reports available.',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];

                final title =
                    report['report_title'] as String? ?? 'Medical Report';

                final mimeType = report['mime_type'] as String? ?? '';

                final isPdf = mimeType == 'application/pdf';

                final uploadedAt = report['uploaded_at'] as String?;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        isPdf ? Icons.picture_as_pdf : Icons.image_outlined,
                      ),
                    ),
                    title: Text(title),
                    subtitle: Text(
                      uploadedAt == null
                          ? 'Medical report'
                          : 'Uploaded: ${uploadedAt.substring(0, 10)}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openReport(report),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
