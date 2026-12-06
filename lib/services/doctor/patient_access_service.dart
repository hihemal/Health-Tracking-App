import 'package:supabase_flutter/supabase_flutter.dart';

class PatientAccessService {
  final SupabaseClient _supabase = Supabase.instance.client;

  String get _currentUserId {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in.');
    }

    return user.id;
  }

  // Fetch patients who have approved access for this doctor.
  Future<List<Map<String, dynamic>>> fetchApprovedPatients() async {
    final response = await _supabase.rpc('get_doctor_approved_patients');

    return List<Map<String, dynamic>>.from(response);
  }

  // Doctor requests access to a patient's medical reports.
  Future<void> requestPatientAccess(String patientId) async {
    final doctorId = _currentUserId;

    final existingRequests = await _supabase
        .from('doctor_patient_access')
        .select('id, status')
        .eq('doctor_id', doctorId)
        .eq('patient_id', patientId)
        .inFilter('status', ['pending', 'approved'])
        .limit(1);

    if (existingRequests.isNotEmpty) {
      throw Exception(
        'An access request is already pending or access is already approved.',
      );
    }

    await _supabase.from('doctor_patient_access').insert({
      'doctor_id': doctorId,
      'patient_id': patientId,
      'status': 'pending',
    });
  }

  // Fetch access requests received by the logged-in patient.
  Future<List<Map<String, dynamic>>> fetchPatientAccessRequests() async {
    final patientId = _currentUserId;

    final response = await _supabase
        .from('doctor_patient_access')
        .select('id, doctor_id, status, requested_at, updated_at')
        .eq('patient_id', patientId)
        .order('requested_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Doctor can view the access requests they have sent.
  Future<List<Map<String, dynamic>>> fetchDoctorAccessRequests() async {
    final doctorId = _currentUserId;

    final response = await _supabase
        .from('doctor_patient_access')
        .select('id, patient_id, status, requested_at, updated_at')
        .eq('doctor_id', doctorId)
        .order('requested_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Patient approves or rejects a doctor's access request.
  Future<void> respondToAccessRequest({
    required String requestId,
    required String status,
  }) async {
    if (!['approved', 'rejected'].contains(status)) {
      throw Exception('Invalid response status.');
    }

    await _supabase
        .from('doctor_patient_access')
        .update({'status': status})
        .eq('id', requestId)
        .eq('patient_id', _currentUserId)
        .eq('status', 'pending');
  }

  // Patient revokes previously approved access.
  Future<void> revokeAccess(String requestId) async {
    await _supabase
        .from('doctor_patient_access')
        .update({'status': 'revoked'})
        .eq('id', requestId)
        .eq('patient_id', _currentUserId)
        .eq('status', 'approved');
  }

  Future<List<Map<String, dynamic>>> fetchPatientReports(
    String patientId,
  ) async {
    final response = await _supabase
        .from('medical_reports')
        .select()
        .eq('user_id', patientId)
        .order('uploaded_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }
}
