import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/medical_report.dart';
import '../utils/app_constants.dart';
import 'ai_summary_service.dart';
import 'ocr_service.dart';
import 'storage_service.dart';

class UploadOutcome {
  const UploadOutcome({
    required this.report,
    required this.summary,
    required this.extractedText,
  });

  final MedicalReport report;
  final String summary;
  final String extractedText;
}

class ReportService {
  ReportService._();

  static final ReportService instance = ReportService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  bool _seeded = false;

  Stream<List<MedicalReport>> streamReports(String userId) {
    return _firestore
        .collection(AppConstants.reportsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('uploadDate', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MedicalReport.fromMap(doc.id, doc.data()))
              .toList();
        });
  }

  Future<UploadOutcome> uploadReport({
    required String userId,
    required ReportType reportType,
    required File file,
    required String fileName,
    required String mimeType,
  }) async {
    final reportId = _uuid.v4();
    final fileUrl = await StorageService.instance.uploadReport(
      userId: userId,
      reportId: reportId,
      file: file,
      fileName: fileName,
    );

    var extractedText = '';
    if (mimeType.startsWith('image/')) {
      extractedText = await OcrService.instance.extractTextFromImage(file);
    }

    final summary = await AiSummaryService.instance.summarizeReport(
      extractedText,
    );
    final report = MedicalReport(
      id: reportId,
      userId: userId,
      reportType: reportType,
      uploadDate: DateTime.now(),
      fileUrl: fileUrl,
      fileName: fileName,
      mimeType: mimeType,
      extractedText: extractedText,
      aiSummary: summary,
    );

    await _firestore
        .collection(AppConstants.reportsCollection)
        .doc(reportId)
        .set(report.toMap());

    return UploadOutcome(
      report: report,
      summary: summary,
      extractedText: extractedText,
    );
  }

  Future<void> seedPreviewData() async {
    if (_seeded || kReleaseMode) {
      return;
    }

    _seeded = true;
  }
}
