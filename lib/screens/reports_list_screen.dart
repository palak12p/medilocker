import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/report_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/report_tile.dart';
import 'report_detail_screen.dart';

class ReportsListScreen extends StatelessWidget {
  const ReportsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please sign in first.')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Reports')),
      body: StreamBuilder(
        stream: ReportService.instance.streamReports(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reports = snapshot.data ?? [];
          if (reports.isEmpty) {
            return const EmptyState(
              icon: Icons.folder_off_outlined,
              title: 'No reports uploaded yet',
              subtitle:
                  'Upload a prescription, lab report, or X-ray to see it here.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final report = reports[index];
              return ReportTile(
                report: report,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReportDetailScreen(report: report),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
