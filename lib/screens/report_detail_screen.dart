import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/medical_report.dart';
import '../utils/date_time_utils.dart';

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({super.key, required this.report});

  final MedicalReport report;

  Future<void> _shareDirectLink() async {
    await SharePlus.instance.share(
      ShareParams(
        text: 'Medical report link: ${report.fileUrl}',
        subject: report.fileName,
      ),
    );
  }

  Future<void> _shareViaEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      queryParameters: {
        'subject': 'Medical report: ${report.fileName}',
        'body': 'Here is the report link: ${report.fileUrl}',
      },
    );
    await launchUrl(uri);
  }

  Future<void> _shareViaWhatsApp() async {
    final uri = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent('Medical report: ${report.fileUrl}')}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(report.reportType.label)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 220,
              child: report.isPdf
                  ? Container(
                      color: const Color(0xFFFEF2F2),
                      child: const Icon(
                        Icons.picture_as_pdf,
                        size: 88,
                        color: Color(0xFFB91C1C),
                      ),
                    )
                  : Image.network(
                      report.fileUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: const Color(0xFFE0F2FE),
                        child: const Icon(
                          Icons.broken_image_outlined,
                          size: 70,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Type: ${report.reportType.label}'),
                  const SizedBox(height: 8),
                  Text(
                    'Date: ${DateTimeUtils.longDateTime.format(report.uploadDate)}',
                  ),
                  const SizedBox(height: 8),
                  Text('File: ${report.fileName}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Summary',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(report.aiSummary ?? 'Summary is not available yet.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Extracted Text',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    report.extractedText?.isNotEmpty == true
                        ? report.extractedText!
                        : 'OCR text is only available for image-based reports.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: _shareDirectLink,
                icon: const Icon(Icons.link_outlined),
                label: const Text('Direct Link'),
              ),
              OutlinedButton.icon(
                onPressed: _shareViaWhatsApp,
                icon: const Icon(Icons.message_outlined),
                label: const Text('WhatsApp'),
              ),
              OutlinedButton.icon(
                onPressed: _shareViaEmail,
                icon: const Icon(Icons.email_outlined),
                label: const Text('Email'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
