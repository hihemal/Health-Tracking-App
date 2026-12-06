import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorProfileService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Save or update the logged-in doctor's professional profile.
  Future<void> saveDoctorProfile({
    required String specialty,
    required String qualifications,
    required String hospitalClinic,
    required double consultationFee,
    required String location,
    required String availability,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    await _supabase.from('doctor_profiles').upsert({
      'user_id': user.id,
      'specialty': specialty,
      'qualifications': qualifications,
      'hospital_clinic': hospitalClinic,
      'consultation_fee': consultationFee,
      'location': location,
      'availability': availability,
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id');
  }

  // Fetch the logged-in doctor's professional profile.
  Future<Map<String, dynamic>?> fetchDoctorProfile() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    final response = await _supabase
        .from('doctor_profiles')
        .select()
        .eq('user_id', user.id)
        .maybeSingle();

    return response;
  }
}
