import 'package:flutter/material.dart';

import '../../services/doctor/patient_access_service.dart';

class PatientAccessRequestsScreen extends StatefulWidget {
  const PatientAccessRequestsScreen({super.key});

  @override
  State<PatientAccessRequestsScreen> createState() =>
      _PatientAccessRequestsScreenState();
}

class _PatientAccessRequestsScreenState
    extends State<PatientAccessRequestsScreen> {
  final PatientAccessService _accessService = PatientAccessService();

  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final requests = await _accessService.fetchPatientAccessRequests();

      if (!mounted) return;

      setState(() {
        _requests = requests;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _respondToRequest(String requestId, String status) async {
    try {
      await _accessService.respondToAccessRequest(
        requestId: requestId,
        status: status,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'approved'
                ? 'Access request approved.'
                : 'Access request rejected.',
          ),
        ),
      );

      await _loadRequests();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _revokeAccess(String requestId) async {
    try {
      await _accessService.revokeAccess(requestId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Doctor access has been revoked.')),
      );

      await _loadRequests();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    final requestId = request['id'].toString();
    final doctorId = request['doctor_id'].toString();
    final status = request['status'].toString();

    final requestedAt = request['requested_at'] != null
        ? DateTime.tryParse(request['requested_at'].toString())
        : null;

    final formattedDate = requestedAt == null
        ? 'Date unavailable'
        : '${requestedAt.day}/${requestedAt.month}/${requestedAt.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Doctor Access Request',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Doctor ID: $doctorId'),
            const SizedBox(height: 4),
            Text('Requested: $formattedDate'),
            const SizedBox(height: 8),
            Text(
              'Status: ${status.toUpperCase()}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: status == 'approved'
                    ? Colors.green
                    : status == 'pending'
                    ? Colors.orange
                    : Colors.grey,
              ),
            ),
            const SizedBox(height: 12),

            if (status == 'pending')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _respondToRequest(requestId, 'approved'),
                      child: const Text('Approve'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _respondToRequest(requestId, 'rejected'),
                      child: const Text('Reject'),
                    ),
                  ),
                ],
              ),

            if (status == 'approved')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _revokeAccess(requestId),
                  child: const Text('Revoke Access'),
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
      appBar: AppBar(title: const Text('Medical Records Access')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_errorMessage!),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadRequests,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            )
          : _requests.isEmpty
          ? const Center(child: Text('No medical records access requests.'))
          : RefreshIndicator(
              onRefresh: _loadRequests,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _requests.length,
                itemBuilder: (context, index) {
                  return _buildRequestCard(_requests[index]);
                },
              ),
            ),
    );
  }
}
