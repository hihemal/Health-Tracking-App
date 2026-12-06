import 'package:flutter/material.dart';

import '../../services/doctor/doctor_profile_service.dart';

class DoctorProfileScreen extends StatefulWidget {
  const DoctorProfileScreen({super.key});

  @override
  State<DoctorProfileScreen> createState() =>
      _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = DoctorProfileService();

  final _qualificationsController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _feeController = TextEditingController();
  final _locationController = TextEditingController();
  final _availabilityController = TextEditingController();

  final List<String> _specialties = [
    'Cardiologist',
    'Neurologist',
    'Dermatologist',
    'Pediatrician',
    'Orthopedic Surgeon',
    'General Physician',
    'Gynecologist',
    'Psychiatrist',
    'Dentist',
    'Other',
  ];

  String? _selectedSpecialty;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _qualificationsController.dispose();
    _hospitalController.dispose();
    _feeController.dispose();
    _locationController.dispose();
    _availabilityController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _service.fetchDoctorProfile();

      if (profile != null) {
        _selectedSpecialty = profile['specialty'] as String?;
        _qualificationsController.text =
            profile['qualifications']?.toString() ?? '';
        _hospitalController.text =
            profile['hospital_clinic']?.toString() ?? '';
        _feeController.text =
            profile['consultation_fee']?.toString() ?? '';
        _locationController.text =
            profile['location']?.toString() ?? '';
        _availabilityController.text =
            profile['availability']?.toString() ?? '';
      }
    } catch (e) {
      _showMessage('Could not load profile: $e');
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedSpecialty == null) {
      _showMessage('Please select your specialty.');
      return;
    }

    final fee = double.tryParse(_feeController.text.trim());

    if (fee == null) {
      _showMessage('Please enter a valid consultation fee.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _service.saveDoctorProfile(
        specialty: _selectedSpecialty!,
        qualifications: _qualificationsController.text.trim(),
        hospitalClinic: _hospitalController.text.trim(),
        consultationFee: fee,
        location: _locationController.text.trim(),
        availability: _availabilityController.text.trim(),
      );

      _showMessage('Professional profile saved successfully.');
    } catch (e) {
      _showMessage('Could not save profile: $e');
    }

    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label.';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Professional Profile'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Add your professional information',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      initialValue: _specialties.contains(_selectedSpecialty)
                          ? _selectedSpecialty
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Specialty',
                        border: OutlineInputBorder(),
                      ),
                      items: _specialties.map((specialty) {
                        return DropdownMenuItem<String>(
                          value: specialty,
                          child: Text(specialty),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedSpecialty = value);
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select your specialty.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Qualifications',
                      controller: _qualificationsController,
                      hint: 'Enter your actual qualifications',
                    ),
                    _buildTextField(
                      label: 'Hospital / Clinic',
                      controller: _hospitalController,
                      hint: 'Enter workplace name',
                    ),
                    _buildTextField(
                      label: 'Consultation Fee (BDT)',
                      controller: _feeController,
                      hint: 'Enter consultation fee',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                    _buildTextField(
                      label: 'Location',
                      controller: _locationController,
                      hint: 'Enter your location',
                    ),
                    _buildTextField(
                      label: 'Availability',
                      controller: _availabilityController,
                      hint: 'Enter available days and times',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _saveProfile,
                      child: _isSaving
                          ? const CircularProgressIndicator()
                          : const Text('Save Profile'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}