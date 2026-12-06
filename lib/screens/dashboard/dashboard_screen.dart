import '../education/health_education_screen.dart';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/reports/medical_report_service.dart';
import '../../widgets/health_card.dart';
import '../../widgets/report_card.dart';

import '../profile/profile_screen.dart';
import '../reports/report_history_screen.dart';
import '../reports/report_upload_screen.dart';
import '../doctors/doctor_directory_screen.dart';
import '../doctors/favorite_doctors_screen.dart';
import '../doctors/patient_appointments_screen.dart';
import '../doctors/patient_access_requests_screen.dart';
import '../analytics/health_analytics_screen.dart';
import '../tracking/health_records_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final supabase = Supabase.instance.client;
  final MedicalReportService _reportService = MedicalReportService();

  late Future<Map<String, dynamic>?> _profileFuture;
  late Future<List<Map<String, dynamic>>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
    _reportsFuture = _loadReports();
  }

  // Load the logged-in patient's profile.
  Future<Map<String, dynamic>?> _loadProfile() async {
    final user = supabase.auth.currentUser;

    if (user == null) return null;

    return await supabase
        .from('profiles')
        .select('full_name, role')
        .eq('id', user.id)
        .maybeSingle();
  }

  // Load actual reports belonging to the logged-in patient.
  Future<List<Map<String, dynamic>>> _loadReports() {
    return _reportService.fetchReports();
  }

  // Refresh dashboard information.
  void _refreshDashboard() {
    setState(() {
      _profileFuture = _loadProfile();
      _reportsFuture = _loadReports();
    });
  }

  // Format report dates for display.
  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return 'Date unavailable';

    final date = DateTime.tryParse(dateValue.toString());

    if (date == null) return 'Date unavailable';

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // Navigate to another screen.
  Future<void> _openScreen(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

    if (mounted) {
      _refreshDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Htrack26',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'My Profile',
              icon: const CircleAvatar(child: Icon(Icons.person)),
              onPressed: () {
                _openScreen(const ProfileScreen());
              },
            ),
          ),
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              try {
                await supabase.auth.signOut();
              } catch (error) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not sign out. Please try again.'),
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          _refreshDashboard();

          try {
            await Future.wait([_profileFuture, _reportsFuture]);
          } catch (_) {
            // FutureBuilder displays the loading error.
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dynamic patient information.
              FutureBuilder<Map<String, dynamic>?>(
                future: _profileFuture,
                builder: (context, snapshot) {
                  final authUser = supabase.auth.currentUser;

                  final metadataName =
                      authUser?.userMetadata?['full_name'] as String?;

                  final profileName = snapshot.data?['full_name'] as String?;

                  final name = profileName ?? metadataName ?? 'Patient';

                  final role = snapshot.data?['role'] as String? ?? 'patient';

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LinearProgressIndicator();
                  }

                  if (snapshot.hasError) {
                    return const Text('Could not load profile information.');
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $name!',
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Role: ${role[0].toUpperCase()}${role.substring(1)}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Welcome to your health dashboard.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // Doctor Directory.
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.medical_services),
                  ),
                  title: const Text(
                    'Doctor Directory',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('Find doctors and view their profiles'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _openScreen(const DoctorDirectoryScreen());
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Favourite Doctors.
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.favorite, color: Colors.red),
                  ),
                  title: const Text(
                    'Favourite Doctors',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('View your saved doctors'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _openScreen(const FavoriteDoctorsScreen());
                  },
                ),
              ),

              const SizedBox(height: 12),

              // My Appointments.
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.calendar_month, color: Colors.blue),
                  ),
                  title: const Text(
                    'My Appointments',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'View and manage your appointment requests',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _openScreen(const PatientAppointmentsScreen());
                  },
                ),
              ),

              const SizedBox(height: 12),
              // Medical Records Access.
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.security, color: Colors.teal),
                  ),
                  title: const Text(
                    'Medical Records Access',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Manage doctors requesting access to your medical reports',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _openScreen(const PatientAccessRequestsScreen());
                  },
                ),
              ),

              // Health Education Library.
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.menu_book, color: Colors.teal),
                  ),
                  title: const Text(
                    'Health Education',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Learn about health, nutrition, diabetes and more',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _openScreen(const HealthEducationScreen());
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Health Overview.
              const Text(
                'Health Overview',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 14),

              FutureBuilder<List<Map<String, dynamic>>>(
                future: _reportsFuture,
                builder: (context, snapshot) {
                  String reportCount = '...';

                  if (snapshot.hasData) {
                    reportCount = snapshot.data!.length.toString();
                  } else if (snapshot.hasError) {
                    reportCount = '--';
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: HealthCard(
                          title: 'Reports',
                          value: reportCount,
                          icon: Icons.description,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: HealthCard(
                          title: 'Health Status',
                          value: 'Not assessed',
                          icon: Icons.favorite,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),

              // Recent Reports heading.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Reports',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      _openScreen(const ReportHistoryScreen());
                    },
                    child: const Text('View all'),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Actual reports from Supabase.
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _reportsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Card(
                      child: ListTile(
                        leading: Icon(Icons.error_outline),
                        title: Text('Could not load reports'),
                        subtitle: Text('Pull down to refresh and try again.'),
                      ),
                    );
                  }

                  final reports = snapshot.data ?? [];

                  if (reports.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.folder_open,
                                size: 40,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'No reports uploaded yet.',
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                'Your uploaded reports will appear here.',
                                style: TextStyle(color: Colors.grey),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  final recentReports = reports.take(3).toList();

                  return Column(
                    children: recentReports.map((report) {
                      final title =
                          report['report_title']?.toString() ??
                          'Untitled Report';

                      final date =
                          report['report_date'] ?? report['uploaded_at'];

                      return ReportCard(
                        title: title,
                        date: _formatDate(date),
                        icon: Icons.description,
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      // Upload Report.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _openScreen(const ReportUploadScreen());
        },
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload Report'),
      ),

      // Existing bottom navigation.
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            _openScreen(const ReportHistoryScreen());
          } else if (index == 2) {
            _openScreen(const HealthRecordsScreen());
          } else if (index == 3) {
            _openScreen(const HealthAnalyticsScreen());
          } else if (index == 4) {
            _openScreen(const ProfileScreen());
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.description),
            label: 'Reports',
          ),
          NavigationDestination(icon: Icon(Icons.add_chart), label: 'Tracking'),
          NavigationDestination(
            icon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
