import 'package:flutter/material.dart';

import '../models/medical_report.dart';
import '../utils/date_time_utils.dart';

class ReportTile extends StatelessWidget {
  const ReportTile({super.key, required this.report, required this.onTap});

  final MedicalReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        leading: _ReportThumbnail(report: report),
        title: Text(
          report.reportType.label,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(DateTimeUtils.longDate.format(report.uploadDate)),
              const SizedBox(height: 6),
              Text(
                report.aiSummary ?? 'Summary will appear after analysis.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _ReportThumbnail extends StatelessWidget {
  const _ReportThumbnail({required this.report});

  final MedicalReport report;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 64,
        height: 64,
        child: report.isPdf
            ? Container(
                color: const Color(0xFFFCE7F3),
                child: const Icon(
                  Icons.picture_as_pdf,
                  color: Color(0xFFBE185D),
                ),
              )
            : Image.network(
                report.fileUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) {
                  return Container(
                    color: const Color(0xFFE0F2FE),
                    child: const Icon(
                      Icons.image_outlined,
                      color: Color(0xFF0369A1),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
