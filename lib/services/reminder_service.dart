import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/medicine_reminder.dart';
import '../utils/app_constants.dart';
import '../utils/date_time_utils.dart';
import 'notification_service.dart';

class ReminderService {
  ReminderService._();

  static final ReminderService instance = ReminderService._();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<MedicineReminder>> streamReminders(String userId) {
    return _firestore
        .collection(AppConstants.remindersCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MedicineReminder.fromMap(doc.id, doc.data()))
              .toList();
        });
  }

  Future<void> createReminder({
    required String userId,
    required String medicineName,
    required String timeOfDay,
    required int durationDays,
  }) async {
    final doc = _firestore.collection(AppConstants.remindersCollection).doc();
    final reminder = MedicineReminder(
      id: doc.id,
      userId: userId,
      medicineName: medicineName,
      timeOfDay: timeOfDay,
      durationDays: durationDays,
      createdAt: DateTime.now(),
    );

    await doc.set(reminder.toMap());

    final time = DateTimeUtils.parseTimeOfDay(timeOfDay);
    var start = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      time.hour,
      time.minute,
    );

    if (start.isBefore(DateTime.now())) {
      start = start.add(const Duration(days: 1));
    }

    await NotificationService.instance.scheduleMedicineReminder(
      notificationId: reminder.id.hashCode & 0x7fffffff,
      medicineName: medicineName,
      startDateTime: start,
      durationDays: durationDays,
    );
  }
}
