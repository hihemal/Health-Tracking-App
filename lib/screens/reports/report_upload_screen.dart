
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../services/reports/medical_report_service.dart';

class ReportUploadScreen extends StatefulWidget {
  const ReportUploadScreen({super.key});

  @override
  State<ReportUploadScreen> createState() =>
      _ReportUploadScreenState();
}

class _ReportUploadScreenState
    extends State<ReportUploadScreen> {

  // Form and text controllers
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  // Selected file and report date
  PlatformFile? _selectedFile;
  DateTime? _reportDate;

  bool _isUploading = false;

  // Select a PDF or image from the device.
  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'jpg',
          'jpeg',
          'png',
          'webp',
        ],
        withData: true,
      );

      // User cancelled the file picker.
      if (result == null) return;

      final file = result.files.single;

      // Check file size.
      if (file.size > 10 * 1024 * 1024) {
        _showMessage('File size cannot exceed 10 MB.');
        return;
      }

      // Check whether file bytes are available.
      if (file.bytes == null || file.bytes!.isEmpty) {
        _showMessage('Unable to read the selected file.');
        return;
      }

      setState(() {
        _selectedFile = file;
      });

    } catch (error) {
      _showMessage('File selection failed: $error');
    }
  }

  // Select the date of the medical report.
  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _reportDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (selectedDate != null && mounted) {
      setState(() {
        _reportDate = selectedDate;
      });
    }
  }

  // Display messages to the user.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Upload the selected report.
  Future<void> _uploadReport() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedFile == null) {
      _showMessage('Please select a medical report first.');
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      await MedicalReportService().uploadReport(
        file: _selectedFile!,
        reportTitle: _titleController.text,
        reportDate: _reportDate,
        notes: _notesController.text,
      );

      if (!mounted) return;

      _showMessage('Medical report uploaded successfully!');

      Navigator.pop(context, true);

    } catch (error) {
      if (!mounted) return;

      _showMessage(error.toString());

    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Medical Report'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'Report Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // Report title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Report Title',
                  hintText: 'Example: Blood Test',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a report title.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // Report date
              OutlinedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _reportDate == null
                      ? 'Select Report Date'
                      : '${_reportDate!.day}/'
                        '${_reportDate!.month}/'
                        '${_reportDate!.year}',
                ),
              ),

              const SizedBox(height: 18),

              // Additional notes
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'Add some information about this report',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Select Medical Report',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // File selection area
              InkWell(
                onTap: _isUploading ? null : _pickFile,
                borderRadius: BorderRadius.circular(12),

                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.teal,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Column(
                    children: [
                      const Icon(
                        Icons.cloud_upload_outlined,
                        size: 45,
                        color: Colors.teal,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        _selectedFile == null
                            ? 'Tap to select a file'
                            : _selectedFile!.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'PDF, JPG, PNG or WebP (Maximum 10 MB)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Upload button
              SizedBox(
                width: double.infinity,
                height: 50,

                child: ElevatedButton.icon(
                  onPressed: _isUploading
                      ? null
                      : _uploadReport,

                  icon: _isUploading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.upload),

                  label: Text(
                    _isUploading
                        ? 'Uploading...'
                        : 'Upload Report',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
