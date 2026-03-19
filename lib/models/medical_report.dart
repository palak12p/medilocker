import 'package:cloud_firestore/cloud_firestore.dart';

enum ReportType {
  prescription('Prescription'),
  labReport('Lab Report'),
  xray('X-ray');

  const ReportType(this.label);

  final String label;
}

class MedicalReport {
  const MedicalReport({
    required this.id,
    required this.userId,
    required this.reportType,
    required this.uploadDate,
    required this.fileUrl,
    required this.fileName,
    required this.mimeType,
    this.extractedText,
    this.aiSummary,
  });

  final String id;
  final String userId;
  final ReportType reportType;
  final DateTime uploadDate;
  final String fileUrl;
  final String fileName;
  final String mimeType;
  final String? extractedText;
  final String? aiSummary;

  bool get isPdf =>
      mimeType.toLowerCase().contains('pdf') || fileName.endsWith('.pdf');
  bool get isImage => mimeType.startsWith('image/') || !isPdf;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'reportType': reportType.name,
      'uploadDate': Timestamp.fromDate(uploadDate),
      'fileURL': fileUrl,
      'fileName': fileName,
      'mimeType': mimeType,
      'extractedText': extractedText,
      'aiSummary': aiSummary,
    };
  }

  factory MedicalReport.fromMap(String id, Map<String, dynamic> map) {
    return MedicalReport(
      id: id,
      userId: map['userId'] as String? ?? '',
      reportType: ReportType.values.firstWhere(
        (type) => type.name == map['reportType'],
        orElse: () => ReportType.prescription,
      ),
      uploadDate: (map['uploadDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fileUrl: map['fileURL'] as String? ?? '',
      fileName: map['fileName'] as String? ?? 'medical-report',
      mimeType: map['mimeType'] as String? ?? 'application/octet-stream',
      extractedText: map['extractedText'] as String?,
      aiSummary: map['aiSummary'] as String?,
    );
  }
}
