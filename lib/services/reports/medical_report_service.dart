import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MedicalReportService {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const String _bucketName = 'medical-reports';
  static const int _maxFileSize = 10 * 1024 * 1024; // 10 MB
  static const int _signedUrlExpirySeconds = 300; // 5 minutes

  // Determine MIME type from the file extension.
  String _getMimeType(String extension) {
    switch (extension) {
      case 'pdf':
        return 'application/pdf';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        throw Exception('Unsupported file format.');
    }
  }

  // Upload a medical report and save its details.
  Future<Map<String, dynamic>> uploadReport({
    required PlatformFile file,
    required String reportTitle,
    DateTime? reportDate,
    String? notes,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in before uploading a report.');
    }

    final extension = file.extension?.toLowerCase();

    if (extension == null || extension.isEmpty) {
      throw Exception('File extension could not be identified.');
    }

    final mimeType = _getMimeType(extension);

    if (file.size <= 0 || file.size > _maxFileSize) {
      throw Exception('File must be between 1 byte and 10 MB.');
    }

    final fileBytes = file.bytes;

    if (fileBytes == null || fileBytes.isEmpty) {
      throw Exception('Could not read the selected file.');
    }

    if (fileBytes.length > _maxFileSize) {
      throw Exception('File size cannot exceed 10 MB.');
    }

    if (reportTitle.trim().isEmpty) {
      throw Exception('Please enter a report title.');
    }

    // Create a unique path inside the user's own folder.
    final storagePath =
        '${user.id}/${DateTime.now().microsecondsSinceEpoch}.$extension';

    bool fileUploaded = false;

    try {
      // Upload the actual file to Supabase Storage.
      await _supabase.storage
          .from(_bucketName)
          .uploadBinary(
            storagePath,
            fileBytes,
            fileOptions: FileOptions(contentType: mimeType, upsert: false),
          );

      fileUploaded = true;

      // Save report information in the database.
      final reportData = {
        'user_id': user.id,
        'report_title': reportTitle.trim(),
        'file_name': file.name,
        'storage_path': storagePath,
        'mime_type': mimeType,
        'file_size': fileBytes.length,
        'report_date': reportDate?.toIso8601String().split('T').first,
        'notes': notes?.trim().isNotEmpty == true ? notes!.trim() : null,
      };

      await _supabase.from('medical_reports').insert(reportData);

      return reportData;
    } catch (error) {
      // Remove the uploaded file if database insertion fails.
      if (fileUploaded) {
        try {
          await _supabase.storage.from(_bucketName).remove([storagePath]);
        } catch (cleanupError) {
          // Keep the original error for the caller.
        }
      }

      throw Exception('Report upload failed: $error');
    }
  }

  Future<List<Map<String, dynamic>>> fetchReports() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to view your reports.');
    }

    final response = await _supabase
        .from('medical_reports')
        .select(
          'id, user_id, report_title, file_name, storage_path, '
          'mime_type, file_size, report_date, notes, uploaded_at',
        )
        .eq('user_id', user.id)
        .order('uploaded_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Generate a temporary URL for viewing a private report.
  Future<String> createReportSignedUrl({required String storagePath}) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to open this report.');
    }

    // Check that the file belongs to the logged-in user.
    if (!storagePath.startsWith('${user.id}/')) {
      throw Exception('You are not allowed to access this report.');
    }

    try {
      final signedUrl = await _supabase.storage
          .from(_bucketName)
          .createSignedUrl(storagePath, _signedUrlExpirySeconds);

      return signedUrl;
    } catch (error) {
      throw Exception('Could not generate report access link: $error');
    }
  }

  // Generate a temporary URL for a doctor's approved patient report.
  Future<String> createDoctorReportSignedUrl({
    required String patientId,
    required String storagePath,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to open this report.');
    }

    if (!storagePath.startsWith('$patientId/')) {
      throw Exception('Invalid patient report path.');
    }

    try {
      // Verify that the patient has approved this doctor's access.
      final access = await _supabase
          .from('doctor_patient_access')
          .select('id')
          .eq('doctor_id', user.id)
          .eq('patient_id', patientId)
          .eq('status', 'approved')
          .maybeSingle();

      if (access == null) {
        throw Exception(
          'The patient has not approved your access to these reports.',
        );
      }

      // Storage RLS also checks that the doctor has approved access.
      final signedUrl = await _supabase.storage
          .from(_bucketName)
          .createSignedUrl(storagePath, _signedUrlExpirySeconds);

      return signedUrl;
    } catch (error) {
      throw Exception('Could not open patient report: $error');
    }
  }
}
