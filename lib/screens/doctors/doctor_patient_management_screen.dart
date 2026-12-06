import 'package:flutter/material.dart';

import '../../services/doctor/patient_access_service.dart';
import 'doctor_patient_reports_screen.dart';

class DoctorPatientManagementScreen extends StatefulWidget {
  const DoctorPatientManagementScreen({super.key});

  @override
  State<DoctorPatientManagementScreen> createState() =>
      _DoctorPatientManagementScreenState();
}

class _DoctorPatientManagementScreenState
    extends State<DoctorPatientManagementScreen> {
  final PatientAccessService _accessService = PatientAccessService();

  late Future<List<Map<String, dynamic>>> _patientsFuture;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  void _loadPatients() {
    _patientsFuture = _accessService.fetchApprovedPatients();
  }

  Future<void> _refreshPatients() async {
    setState(_loadPatients);
    await _patientsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA),
      appBar: AppBar(
        title: const Text('Patient Management'),
        backgroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshPatients,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _patientsFuture,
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
                      'Could not load patients.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            }

            final patients = snapshot.data ?? [];

            if (patients.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(Icons.people_outline, size: 65, color: Colors.grey),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'No approved patients yet.',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Patients who approve your access requests '
                      'will appear here.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: patients.length,
              itemBuilder: (context, index) {
                final patient = patients[index];
                final patientId = patient['patient_id'] as String;
                final patientName =
                    patient['full_name'] as String? ?? 'Patient';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person_outline),
                    ),
                    title: Text(patientName),
                    subtitle: const Text('Medical records access approved'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DoctorPatientReportsScreen(
                            patientId: patientId,
                            patientName: patientName,
                          ),
                        ),
                      );
                    },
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
