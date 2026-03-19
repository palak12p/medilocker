import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/medical_report.dart';
import '../services/auth_service.dart';
import '../services/report_service.dart';
import '../widgets/primary_button.dart';
import 'report_detail_screen.dart';

class UploadReportScreen extends StatefulWidget {
  const UploadReportScreen({super.key});

  @override
  State<UploadReportScreen> createState() => _UploadReportScreenState();
}

class _UploadReportScreenState extends State<UploadReportScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  File? _selectedFile;
  String? _fileName;
  String? _mimeType;
  ReportType _reportType = ReportType.prescription;
  bool _isUploading = false;

  Future<void> _captureFromCamera() async {
    final result = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (result == null) {
      return;
    }

    setState(() {
      _selectedFile = File(result.path);
      _fileName = result.name;
      _mimeType = 'image/jpeg';
    });
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
    );

    final picked = result?.files.single;
    if (picked == null || picked.path == null) {
      return;
    }

    setState(() {
      _selectedFile = File(picked.path!);
      _fileName = picked.name;
      _mimeType = picked.extension == 'pdf'
          ? 'application/pdf'
          : 'image/${picked.extension ?? 'jpeg'}';
    });
  }

  Future<void> _upload() async {
    final user = AuthService.instance.currentUser;
    final file = _selectedFile;

    if (user == null ||
        file == null ||
        _fileName == null ||
        _mimeType == null) {
      return;
    }

    setState(() => _isUploading = true);

    try {
      final outcome = await ReportService.instance.uploadReport(
        userId: user.uid,
        reportType: _reportType,
        file: file,
        fileName: _fileName!,
        mimeType: _mimeType!,
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ReportDetailScreen(report: outcome.report),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: $error')));
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Medical Report')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose report type',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: ReportType.values.map((type) {
                      return ChoiceChip(
                        label: Text(type.label),
                        selected: _reportType == type,
                        onSelected: (_) => setState(() => _reportType = type),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_selectedFile != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selected file',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(_fileName ?? ''),
                    const SizedBox(height: 4),
                    Text(_mimeType ?? ''),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Take Photo of Report',
            icon: Icons.camera_alt_outlined,
            onPressed: _captureFromCamera,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickFile,
            icon: const Icon(Icons.attach_file),
            label: const Text('Upload PDF or Image'),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Upload, Extract & Summarize',
            icon: Icons.auto_awesome_outlined,
            isLoading: _isUploading,
            onPressed: _selectedFile == null ? null : _upload,
          ),
          const SizedBox(height: 16),
          const Text(
            'Images are processed with OCR. PDFs are uploaded directly and can still be shared and organized.',
          ),
        ],
      ),
    );
  }
}
