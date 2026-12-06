import 'package:flutter/material.dart';

import '../../services/doctor/favorite_doctor_service.dart';
import '../../services/doctor/appointment_service.dart';

class DoctorDirectoryScreen extends StatefulWidget {
  const DoctorDirectoryScreen({super.key});

  @override
  State<DoctorDirectoryScreen> createState() => _DoctorDirectoryScreenState();
}

class _DoctorDirectoryScreenState extends State<DoctorDirectoryScreen> {
  final FavoriteDoctorService _doctorService = FavoriteDoctorService();
  final AppointmentService _appointmentService = AppointmentService();

  late Future<List<Map<String, dynamic>>> _doctorsFuture;

  final Set<String> _updatingDoctorIds = {};
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String? _selectedSpecialty;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  // Fetch doctors and identify which ones are already favourites.
  Future<List<Map<String, dynamic>>> _fetchDirectory() async {
    final results = await Future.wait([
      _doctorService.fetchDoctors(),
      _doctorService.fetchFavoriteDoctors(),
    ]);

    final doctors = results[0];

    final favorites = results[1];

    final favoriteIds = favorites
        .map((item) => item['doctor_id'] as String)
        .toSet();

    return doctors.map((doctor) {
      return {...doctor, 'is_favorite': favoriteIds.contains(doctor['id'])};
    }).toList();
  }

  void _loadDoctors() {
    _doctorsFuture = _fetchDirectory();
  }

  Future<void> _refreshDoctors() async {
    setState(_loadDoctors);
    await _doctorsFuture;
  }

  // Add or remove a doctor from favourites.
  Future<void> _toggleFavorite(String doctorId, bool isFavorite) async {
    if (_updatingDoctorIds.contains(doctorId)) return;

    setState(() {
      _updatingDoctorIds.add(doctorId);
    });

    try {
      if (isFavorite) {
        await _doctorService.removeFavoriteDoctor(doctorId);
      } else {
        await _doctorService.addFavoriteDoctor(doctorId);
      }

      if (!mounted) return;

      setState(() {
        _loadDoctors();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite
                ? 'Doctor removed from favourites.'
                : 'Doctor added to favourites.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update favourite: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingDoctorIds.remove(doctorId);
        });
      }
    }
  }

  Future<void> _requestAppointment({
    required String doctorId,
    required String doctorName,
  }) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );

    if (selectedDate == null || !mounted) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );

    if (selectedTime == null || !mounted) return;

    final appointmentDate = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    if (!appointmentDate.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a future appointment time.'),
        ),
      );
      return;
    }

    final reasonController = TextEditingController();

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Request appointment with $doctorName'),
          content: TextField(
            controller: reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Reason for appointment (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, reasonController.text.trim()),
              child: const Text('Send Request'),
            ),
          ],
        );
      },
    );

    reasonController.dispose();

    if (reason == null || !mounted) return;

    try {
      await _appointmentService.createAppointment(
        doctorId: doctorId,
        appointmentDate: appointmentDate,
        reason: reason.isEmpty ? null : reason,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment request sent successfully!')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send appointment request: $error')),
      );
    }
  }

  // Read the related professional profile safely.
  Map<String, dynamic> _getProfessionalProfile(Map<String, dynamic> doctor) {
    return doctor;
  }

  List<Map<String, dynamic>> _filterDoctors(
    List<Map<String, dynamic>> doctors,
  ) {
    return doctors.where((doctor) {
      final name = (doctor['full_name'] ?? '').toString().toLowerCase();

      final specialty = (doctor['specialty'] ?? '').toString();

      final matchesName = name.contains(_searchQuery.toLowerCase());

      final matchesSpecialty =
          _selectedSpecialty == null || specialty == _selectedSpecialty;

      return matchesName && matchesSpecialty;
    }).toList();
  }

  Widget _buildDoctorCard(Map<String, dynamic> doctor) {
    final doctorId = doctor['id'] as String;

    final doctorName = doctor['full_name'] as String? ?? 'Unknown Doctor';

    final professionalProfile = _getProfessionalProfile(doctor);

    final specialty = professionalProfile['specialty'] as String?;

    final qualifications = professionalProfile['qualifications'] as String?;

    final hospital = professionalProfile['hospital_clinic'] as String?;

    final location = professionalProfile['location'] as String?;

    final fee = professionalProfile['consultation_fee'];

    final isFavorite = doctor['is_favorite'] == true;

    final isUpdating = _updatingDoctorIds.contains(doctorId);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  child: Icon(Icons.medical_services, size: 27),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctorName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        specialty ?? 'Specialty not provided',
                        style: TextStyle(color: Colors.blue.shade700),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: isFavorite ? 'Remove favourite' : 'Add favourite',
                  onPressed: isUpdating
                      ? null
                      : () => _toggleFavorite(doctorId, isFavorite),
                  icon: isUpdating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.grey,
                        ),
                ),
              ],
            ),

            const Divider(height: 24),

            if (qualifications != null && qualifications.isNotEmpty)
              _buildDetail(Icons.school_outlined, qualifications),

            if (hospital != null && hospital.isNotEmpty)
              _buildDetail(Icons.local_hospital_outlined, hospital),

            if (location != null && location.isNotEmpty)
              _buildDetail(Icons.location_on_outlined, location),

            _buildDetail(
              Icons.payments_outlined,
              fee == null
                  ? 'Consultation fee not provided'
                  : 'Consultation fee: ৳${fee.toString()}',
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _requestAppointment(
                    doctorId: doctorId,
                    doctorName: doctorName,
                  );
                },
                icon: const Icon(Icons.calendar_month),
                label: const Text('Request Appointment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade700),
          const SizedBox(width: 9),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FA),
      appBar: AppBar(
        title: const Text('Doctor Directory'),
        backgroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _doctorsFuture,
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
                    const Text('Could not load doctors.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(_loadDoctors);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final doctors = snapshot.data ?? [];

          if (doctors.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.medical_services_outlined,
                      size: 65,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No Doctors Available',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Registered doctors will appear here.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final specialties =
              doctors
                  .map((doctor) => doctor['specialty'] as String?)
                  .whereType<String>()
                  .map((specialty) => specialty.trim())
                  .where((specialty) => specialty.isNotEmpty)
                  .toSet()
                  .toList()
                ..sort();

          final filteredDoctors = _filterDoctors(doctors);

          return RefreshIndicator(
            onRefresh: _refreshDoctors,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search doctors by name...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedSpecialty ?? '',
                        decoration: const InputDecoration(
                          labelText: 'Filter by specialty',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: '',
                            child: Text('All Specialties'),
                          ),
                          ...specialties.map((specialty) {
                            return DropdownMenuItem<String>(
                              value: specialty,
                              child: Text(specialty),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedSpecialty = value == null || value.isEmpty
                                ? null
                                : value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filteredDoctors.isEmpty
                      ? const Center(child: Text('No matching doctors found.'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredDoctors.length,
                          itemBuilder: (context, index) {
                            return _buildDoctorCard(filteredDoctors[index]);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
