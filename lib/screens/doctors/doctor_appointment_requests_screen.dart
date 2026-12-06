import 'package:flutter/material.dart';

import '../../services/doctor/appointment_service.dart';
import '../../services/doctor/patient_access_service.dart';

class DoctorAppointmentRequestsScreen extends StatefulWidget {
  const DoctorAppointmentRequestsScreen({super.key});

  @override
  State<DoctorAppointmentRequestsScreen> createState() =>
      _DoctorAppointmentRequestsScreenState();
}

class _DoctorAppointmentRequestsScreenState
    extends State<DoctorAppointmentRequestsScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  final PatientAccessService _accessService = PatientAccessService();

  late Future<List<Map<String, dynamic>>> _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    _appointmentsFuture = _loadAppointments();
  }

  Future<List<Map<String, dynamic>>> _loadAppointments() {
    return _appointmentService.fetchDoctorAppointments();
  }

  Future<void> _refreshAppointments() async {
    setState(() {
      _appointmentsFuture = _loadAppointments();
    });

    await _appointmentsFuture;
  }

  Future<void> _respondToAppointment(
    String appointmentId,
    String status,
  ) async {
    try {
      await _appointmentService.respondToAppointment(
        appointmentId: appointmentId,
        status: status,
      );

      if (!mounted) return;

      setState(() {
        _appointmentsFuture = _loadAppointments();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'accepted'
                ? 'Appointment accepted successfully.'
                : 'Appointment rejected.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update appointment: $error')),
      );
    }
  }

  Future<void> _requestMedicalRecordsAccess(String patientId) async {
    try {
      await _accessService.requestPatientAccess(patientId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medical records access request sent to patient.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send access request: $error')),
      );
    }
  }

  String _formatDateTime(String? value) {
    if (value == null) return 'Date not available';

    final date = DateTime.tryParse(value)?.toLocal();

    if (date == null) return 'Invalid date';

    final dateText = MaterialLocalizations.of(context).formatMediumDate(date);

    final timeText = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(date));

    return '$dateText at $timeText';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment) {
    final patient = appointment['patient'] as Map<String, dynamic>?;

    final patientName = patient?['full_name'] ?? 'Unknown Patient';
    final status = appointment['status'] as String? ?? 'pending';
    final appointmentId = appointment['id'] as String;
    final patientId = appointment['patient_id'] as String;

    final reason = appointment['reason'] as String?;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.person)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    patientName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: _statusColor(status),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _formatDateTime(appointment['appointment_date'] as String?),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.notes, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reason == null || reason.trim().isEmpty
                        ? 'No reason provided'
                        : reason,
                  ),
                ),
              ],
            ),

            if (status == 'pending') ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _respondToAppointment(appointmentId, 'rejected'),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _respondToAppointment(appointmentId, 'accepted'),
                      icon: const Icon(Icons.check),
                      label: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _requestMedicalRecordsAccess(patientId),
                icon: const Icon(Icons.lock_open),
                label: const Text('Request Medical Records Access'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appointment Requests')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _appointmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load appointment requests.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refreshAppointments,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          final appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshAppointments,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 180),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 55,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Center(child: Text('No appointment requests yet.')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshAppointments,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Total Requests: ${appointments.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...appointments.map(_buildAppointmentCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
