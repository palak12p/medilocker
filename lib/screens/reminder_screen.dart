import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/reminder_service.dart';
import '../utils/date_time_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/primary_button.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final TextEditingController _medicineController = TextEditingController();
  final TextEditingController _durationController = TextEditingController(
    text: '7',
  );
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  bool _isSaving = false;

  @override
  void dispose() {
    _medicineController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );

    if (time != null) {
      setState(() => _selectedTime = time);
    }
  }

  Future<void> _saveReminder() async {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      await ReminderService.instance.createReminder(
        userId: user.uid,
        medicineName: _medicineController.text.trim(),
        timeOfDay: DateTimeUtils.formatTimeOfDay(_selectedTime),
        durationDays: int.tryParse(_durationController.text.trim()) ?? 1,
      );

      if (!mounted) {
        return;
      }

      _medicineController.clear();
      _durationController.text = '7';
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medicine reminder scheduled.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create reminder: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please sign in first.')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Medicine Reminder')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  TextField(
                    controller: _medicineController,
                    decoration: const InputDecoration(
                      labelText: 'Medicine name',
                      prefixIcon: Icon(Icons.medication_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Duration (days)',
                      prefixIcon: Icon(Icons.calendar_month_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.access_time_outlined),
                    title: const Text('Reminder time'),
                    subtitle: Text(_selectedTime.format(context)),
                    trailing: TextButton(
                      onPressed: _pickTime,
                      child: const Text('Select'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: 'Save Reminder',
                    icon: Icons.notifications_active_outlined,
                    isLoading: _isSaving,
                    onPressed: _saveReminder,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Your active reminders',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          StreamBuilder(
            stream: ReminderService.instance.streamReminders(user.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.only(top: 36),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final reminders = snapshot.data ?? [];
              if (reminders.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: EmptyState(
                    icon: Icons.alarm_off_outlined,
                    title: 'No reminders yet',
                    subtitle:
                        'Add a medicine schedule to receive notifications on your phone.',
                  ),
                );
              }

              return Column(
                children: reminders.map((reminder) {
                  final time = DateTimeUtils.parseTimeOfDay(reminder.timeOfDay);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.medication_outlined),
                      ),
                      title: Text(reminder.medicineName),
                      subtitle: Text(
                        '${TimeOfDay(hour: time.hour, minute: time.minute).format(context)} for ${reminder.durationDays} day(s)',
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
