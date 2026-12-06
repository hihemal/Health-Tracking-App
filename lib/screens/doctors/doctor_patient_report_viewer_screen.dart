import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../services/reports/medical_report_service.dart';

class DoctorPatientReportViewerScreen extends StatefulWidget {
  final Map<String, dynamic> report;
  final String patientId;

  const DoctorPatientReportViewerScreen({
    super.key,
    required this.report,
    required this.patientId,
  });

  @override
  State<DoctorPatientReportViewerScreen> createState() =>
      _DoctorPatientReportViewerScreenState();
}

class _DoctorPatientReportViewerScreenState
    extends State<DoctorPatientReportViewerScreen> {
  final MedicalReportService _reportService = MedicalReportService();

  late Future<String> _signedUrlFuture;

  @override
  void initState() {
    super.initState();
    _loadSignedUrl();
  }

  void _loadSignedUrl() {
    _signedUrlFuture = _reportService.createDoctorReportSignedUrl(
      patientId: widget.patientId,
      storagePath: widget.report['storage_path'] as String,
    );
  }

  void _retryLoading() {
    setState(() {
      _loadSignedUrl();
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.report['report_title'] as String;
    final mimeType = widget.report['mime_type'] as String;
    final isPdf = mimeType == 'application/pdf';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA),
      appBar: AppBar(title: Text(title), backgroundColor: Colors.white),
      body: FutureBuilder<String>(
        future: _signedUrlFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not open this patient report.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _retryLoading,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final signedUrl = snapshot.data!;

          if (isPdf) {
            return PdfViewer.uri(Uri.parse(signedUrl));
          }

          return InteractiveViewer(
            minScale: 0.5,
            maxScale: 4,
            child: Center(
              child: Image.network(
                signedUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Text('Could not display this image.');
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
