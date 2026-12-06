import 'package:supabase_flutter/supabase_flutter.dart';

class AppointmentService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get the currently logged-in user.
  String get _userId {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to continue.');
    }

    return user.id;
  }

  // Patient sends an appointment request to a verified doctor.
  Future<void> createAppointment({
    required String doctorId,
    required DateTime appointmentDate,
    String? reason,
  }) async {
    await _supabase.from('appointments').insert({
      'patient_id': _userId,
      'doctor_id': doctorId,
      'appointment_date': appointmentDate.toUtc().toIso8601String(),
      'reason': reason,
      'status': 'pending',
    });
  }

  Future<List<Map<String, dynamic>>> fetchPatientAppointments() async {
    final response = await _supabase
        .from('appointments')
        .select()
        .eq('patient_id', _userId)
        .order('requested_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Fetch incoming appointment requests with patient information.
  Future<List<Map<String, dynamic>>> fetchDoctorAppointments() async {
    final response = await _supabase
        .from('appointments')
        .select('''
        id,
        patient_id,
        doctor_id,
        appointment_date,
        reason,
        status,
        requested_at,
        patient:profiles!appointments_patient_id_fkey(
          id,
          full_name
        )
      ''')
        .eq('doctor_id', _userId)
        .order('requested_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Doctor accepts or rejects a pending appointment.
  Future<void> respondToAppointment({
    required String appointmentId,
    required String status,
  }) async {
    if (status != 'accepted' && status != 'rejected') {
      throw Exception('Invalid appointment response.');
    }

    await _supabase
        .from('appointments')
        .update({'status': status})
        .eq('id', appointmentId);
  }

  // Patient cancels a pending or accepted appointment.
  Future<void> cancelAppointment(String appointmentId) async {
    await _supabase
        .from('appointments')
        .update({'status': 'cancelled'})
        .eq('id', appointmentId);
  }
}
