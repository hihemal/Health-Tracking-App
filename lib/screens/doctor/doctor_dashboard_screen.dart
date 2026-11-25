
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    final name = user?.userMetadata?['full_name'] ?? 'Doctor';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Htrack26 - Doctor'),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await supabase.auth.signOut();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 24),
            const Card(
              child: ListTile(
                leading: Icon(Icons.people, color: Colors.blue),
                title: Text('Patient Management'),
                subtitle: Text('Manage authorized patients'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.medical_information, color: Colors.teal),
                title: Text('Medical Records'),
                subtitle: Text('Review permitted patient records'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.description, color: Colors.orange),
                title: Text('Medical Reports'),
                subtitle: Text('Review permitted medical reports'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
