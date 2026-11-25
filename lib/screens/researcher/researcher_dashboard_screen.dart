
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResearcherDashboardScreen extends StatelessWidget {
  const ResearcherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    final name = user?.userMetadata?['full_name'] ?? 'Researcher';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Htrack26 - Researcher'),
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
            const Text('Researcher Dashboard'),
            const SizedBox(height: 24),
            const Card(
              child: ListTile(
                leading: Icon(Icons.dataset, color: Colors.blue),
                title: Text('Research Datasets'),
                subtitle: Text('Explore approved research datasets'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.analytics, color: Colors.teal),
                title: Text('Research Analytics'),
                subtitle: Text('Analyze aggregated health statistics'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.bar_chart, color: Colors.orange),
                title: Text('Health Trends'),
                subtitle: Text('Explore health trends and patterns'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
