import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);

    await _plugin.initialize(settings: settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> scheduleMedicineReminder({
    required int notificationId,
    required String medicineName,
    required DateTime startDateTime,
    required int durationDays,
  }) async {
    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'medilocker_medicine_channel',
        'Medicine Reminders',
        channelDescription: 'Daily reminders for medicines.',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    for (var offset = 0; offset < durationDays; offset++) {
      final scheduled = tz.TZDateTime.from(
        startDateTime.add(Duration(days: offset)),
        tz.local,
      );

      await _plugin.zonedSchedule(
        id: notificationId + offset,
        title: 'Medicine Reminder',
        body: 'Time to take $medicineName',
        scheduledDate: scheduled,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }
}
