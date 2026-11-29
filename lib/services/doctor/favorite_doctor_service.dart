
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteDoctorService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get the currently logged-in patient.
  String get _patientId {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to continue.');
    }

    return user.id;
  }

  // Add a doctor to the patient's favourites.
  Future<void> addFavoriteDoctor(String doctorId) async {
    await _supabase.from('patient_favorite_doctors').insert({
      'patient_id': _patientId,
      'doctor_id': doctorId,
    });
  }

  // Fetch all favourite doctors with their profile information.
  Future<List<Map<String, dynamic>>> fetchFavoriteDoctors() async {
    final response = await _supabase
        .from('patient_favorite_doctors')
        .select('''
          id,
          doctor_id,
          created_at,
          doctor:profiles!patient_favorite_doctors_doctor_id_fkey(
            id,
            full_name,
            role
          )
        ''')
        .eq('patient_id', _patientId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

       
  // Fetch all registered doctors with their professional information.
  Future<List<Map<String, dynamic>>> fetchDoctors() async {
    final response = await _supabase
        .from('profiles')
        .select('''
          id,
          full_name,
          role,
          doctor_profiles (
            specialty,
            qualifications,
            hospital_clinic,
            consultation_fee,
            location,
            availability
          )
        ''')
        .eq('role', 'doctor')
        .order('full_name');

    return List<Map<String, dynamic>>.from(response);
  }




  // Remove a doctor from the patient's favourites.
  Future<void> removeFavoriteDoctor(String doctorId) async {
    await _supabase
        .from('patient_favorite_doctors')
        .delete()
        .eq('patient_id', _patientId)
        .eq('doctor_id', doctorId);
  }
}
