import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/feature_card.dart';
import 'profile_screen.dart';
import 'reminder_screen.dart';
import 'reports_list_screen.dart';
import 'upload_report_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentAppUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0F766E),
                    Color(0xFF14B8A6),
                    Color(0xFF5EEAD4),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back${user == null ? '' : ', ${user.name.split(' ').first}'}',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Keep your medical records organized, accessible, and easy to understand.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.95,
              children: [
                FeatureCard(
                  title: 'Upload Report',
                  subtitle: 'Scan or upload prescriptions and reports',
                  icon: Icons.upload_file_rounded,
                  colors: const [Color(0xFF0F766E), Color(0xFF14B8A6)],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const UploadReportScreen(),
                      ),
                    );
                  },
                ),
                FeatureCard(
                  title: 'My Reports',
                  subtitle: 'View summaries and document history',
                  icon: Icons.folder_copy_outlined,
                  colors: const [Color(0xFF2563EB), Color(0xFF38BDF8)],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ReportsListScreen(),
                      ),
                    );
                  },
                ),
                FeatureCard(
                  title: 'Medicine Reminder',
                  subtitle: 'Schedule daily medicine notifications',
                  icon: Icons.alarm_add_outlined,
                  colors: const [Color(0xFFEA580C), Color(0xFFFB923C)],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ReminderScreen()),
                    );
                  },
                ),
                FeatureCard(
                  title: 'Profile',
                  subtitle: 'Manage account and review app setup',
                  icon: Icons.person_outline_rounded,
                  colors: const [Color(0xFF7C3AED), Color(0xFFA78BFA)],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const UploadReportScreen()));
        },
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Upload'),
      ),
    );
  }
}
