import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'doctor_profile_screen.dart';
import 'doctor_appointment_requests_screen.dart';
import 'doctor_patient_management_screen.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  final supabase = Supabase.instance.client;

  late Future<String?> _verificationFuture;

  @override
  void initState() {
    super.initState();
    _verificationFuture = _loadVerificationStatus();
  }

  // Fetch the logged-in doctor's verification status.
  Future<String?> _loadVerificationStatus() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    final response = await supabase
        .from('doctor_verifications')
        .select('status')
        .eq('user_id', user.id)
        .maybeSingle();

    return response?['status'] as String?;
  }

  void _refreshVerification() {
    setState(() {
      _verificationFuture = _loadVerificationStatus();
    });
  }

  // Dashboard feature card.
  Widget _buildFeatureCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool enabled,
    required String featureName,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(
          enabled ? icon : Icons.lock_outline,
          color: enabled ? color : Colors.grey,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: enabled
            ? const Icon(Icons.arrow_forward_ios, size: 16)
            : const Text('Locked', style: TextStyle(color: Colors.grey)),
        enabled: enabled,
        onTap: enabled
            ? () {
                if (featureName == 'Appointment Requests') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const DoctorAppointmentRequestsScreen(),
                    ),
                  );
                } else if (featureName == 'Patient Management' ||
                    featureName == 'Medical Records') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const DoctorPatientManagementScreen(),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '$featureName screen is not connected yet.',
                      ),
                    ),
                  );
                }
              }
            : null,
      ),
    );
  }

  Widget _buildStatusCard(String? status) {
    if (status == 'verified') {
      return Card(
        color: Colors.green.withValues(alpha: 0.10),
        child: const ListTile(
          leading: Icon(Icons.verified, color: Colors.green),
          title: Text('Verified Doctor'),
          subtitle: Text('Your professional credentials have been approved.'),
        ),
      );
    }

    if (status == 'rejected') {
      return Card(
        color: Colors.red.withValues(alpha: 0.10),
        child: const ListTile(
          leading: Icon(Icons.cancel_outlined, color: Colors.red),
          title: Text('Verification Rejected'),
          subtitle: Text(
            'Your professional credentials were not approved. '
            'Contact the administrator for further information.',
          ),
        ),
      );
    }

    if (status == null) {
      return Card(
        color: Colors.orange.withValues(alpha: 0.10),
        child: const ListTile(
          leading: Icon(Icons.warning_amber, color: Colors.orange),
          title: Text('Verification Record Missing'),
          subtitle: Text(
            'Your verification status could not be confirmed. '
            'Doctor features remain locked.',
          ),
        ),
      );
    }

    return Card(
      color: Colors.orange.withValues(alpha: 0.10),
      child: const ListTile(
        leading: Icon(Icons.hourglass_top, color: Colors.orange),
        title: Text('Unverified Doctor'),
        subtitle: Text(
          'Your professional credentials are awaiting '
          'administrator review.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    final name = user?.userMetadata?['full_name'] ?? 'Doctor';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Htrack26 - Doctor'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _refreshVerification,
          ),
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await supabase.auth.signOut();
            },
          ),
        ],
      ),
      body: FutureBuilder<String?>(
        future: _verificationFuture,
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
                      size: 45,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load doctor verification status.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _refreshVerification,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final status = snapshot.data;

          // Access is enabled only for an explicitly verified doctor.
          final isVerified = status == 'verified';

          return RefreshIndicator(
            onRefresh: () async {
              _refreshVerification();
              await _verificationFuture;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Welcome, $name!',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Doctor Dashboard'),
                const SizedBox(height: 20),

                _buildStatusCard(status),

                const SizedBox(height: 20),

                // Professional Profile button
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.person_outline,
                      color: Colors.blue,
                    ),
                    title: const Text('Professional Profile'),
                    subtitle: const Text(
                      'Add or update your professional information',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DoctorProfileScreen(),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Doctor Services',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                _buildFeatureCard(
                  icon: Icons.calendar_month,
                  color: Colors.deepPurple,
                  title: 'Appointment Requests',
                  subtitle: isVerified
                      ? 'View and respond to patient appointment requests'
                      : 'Available after doctor verification',
                  enabled: isVerified,
                  featureName: 'Appointment Requests',
                ),

                const SizedBox(height: 12),

                _buildFeatureCard(
                  icon: Icons.people,
                  color: Colors.blue,
                  title: 'Patient Management',
                  subtitle: isVerified
                      ? 'Manage patients who have authorized access'
                      : 'Available after doctor verification',
                  enabled: isVerified,
                  featureName: 'Patient Management',
                ),

                _buildFeatureCard(
                  icon: Icons.medical_information,
                  color: Colors.teal,
                  title: 'Medical Records',
                  subtitle: isVerified
                      ? 'Review records of approved patients'
                      : 'Available after doctor verification',
                  enabled: isVerified,
                  featureName: 'Medical Records',
                ),

                _buildFeatureCard(
                  icon: Icons.description,
                  color: Colors.orange,
                  title: 'Medical Reports',
                  subtitle: 'Unavailable until report-sharing permission is implemented',
                  enabled: false,
                  featureName: 'Medical Reports',
                ),

                const SizedBox(height: 20),

                if (!isVerified)
                  const Text(
                    'Your patient-related services will remain '
                    'locked until an administrator verifies your '
                    'professional credentials.',
                    style: TextStyle(color: Colors.grey),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
