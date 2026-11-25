
import 'package:flutter/material.dart';

import '../../services/reports/medical_report_service.dart';
import 'report_viewer_screen.dart';

class ReportHistoryScreen extends StatefulWidget {
  const ReportHistoryScreen({super.key});

  @override
  State<ReportHistoryScreen> createState() =>
      _ReportHistoryScreenState();
}

class _ReportHistoryScreenState
    extends State<ReportHistoryScreen> {
  final MedicalReportService _reportService =
      MedicalReportService();

  late Future<List<Map<String, dynamic>>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _reportsFuture = _reportService.fetchReports();
  }

  void _refreshReports() {
    setState(() {
      _reportsFuture = _reportService.fetchReports();
    });
  }

  Future<void> _openReport(
    Map<String, dynamic> report,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReportViewerScreen(
          report: report,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA),
      appBar: AppBar(
        title: const Text('Medical Reports'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh reports',
            icon: const Icon(Icons.refresh),
            onPressed: _refreshReports,
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 45,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Text('Could not load reports.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refreshReports,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          final reports = snapshot.data ?? [];

          if (reports.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_open,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No medical reports uploaded yet.',
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final future = _reportService.fetchReports();

              setState(() {
                _reportsFuture = future;
              });

              await future;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];

                final title =
                    report['report_title'] as String;

                final fileName =
                    report['file_name'] as String;

                final mimeType =
                    report['mime_type'] as String;

                final uploadedAt = DateTime.parse(
                  report['uploaded_at'] as String,
                );

                final isPdf =
                    mimeType == 'application/pdf';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      backgroundColor:
                          Colors.teal.withValues(alpha: 0.1),
                      child: Icon(
                        isPdf
                            ? Icons.picture_as_pdf
                            : Icons.image,
                        color: Colors.teal,
                      ),
                    ),
                    title: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text(fileName),
                        const SizedBox(height: 4),
                        Text(
                          'Uploaded: ${uploadedAt.day}/'
                          '${uploadedAt.month}/'
                          '${uploadedAt.year}',
                        ),
                      ],
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                    ),
                    isThreeLine: true,
                    onTap: () => _openReport(report),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
