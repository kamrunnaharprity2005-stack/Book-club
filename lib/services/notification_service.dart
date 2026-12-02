import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin notifications =
  FlutterLocalNotificationsPlugin();

  static const int dailyNotificationId = 100;

  static Future<void> initialize() async {
    // Initialize timezone database
    tz.initializeTimeZones();

    // Get device timezone
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();

      tz.setLocalLocation(
        tz.getLocation(timezoneInfo.identifier),
      );
    } catch (e) {
      // Bangladesh fallback
      tz.setLocalLocation(
        tz.getLocation('Asia/Dhaka'),
      );
    }

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(
      settings: settings,
    );

    // Notification permission
    await notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Exact alarm permission
    await notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  // =====================================================
  // SCHEDULE DAILY NOTIFICATION
  // =====================================================

  static Future<void> scheduleDailyNotification({
    required int hour,
    required int minute,
  }) async {
    // Cancel previous daily notification
    await cancelDailyNotification();

    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If today's time has already passed,
    // start from tomorrow.
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(
        const Duration(days: 1),
      );
    }

    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'book_club_daily_channel',
      'Book Club Daily Reminder',
      channelDescription: 'Daily reminder to read books',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await notifications.zonedSchedule(
      id: dailyNotificationId,
      title: 'Book Club 📚',
      body: 'Don’t forget to read your favorite book today!',
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // =====================================================
  // CANCEL DAILY NOTIFICATION
  // =====================================================

  static Future<void> cancelDailyNotification() async {
    await notifications.cancel(
      id: dailyNotificationId,
    );
  }

  // =====================================================
  // TEST NOTIFICATION
  // =====================================================

  static Future<void> showTestNotification() async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'book_club_test_channel',
      'Book Club Test Notification',
      channelDescription: 'Test notification',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await notifications.show(
      id: 200,
      title: 'Book Club 📚',
      body: 'This is a test notification.',
      notificationDetails: details,
    );
  }
}