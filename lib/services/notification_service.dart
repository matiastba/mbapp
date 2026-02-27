import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static void initTimeZone() {
    tz.setLocalLocation(tz.getLocation('Europe/Copenhagen'));
  }

  static Future<void> initializeNotifications() async {
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      iOS: iosSettings,
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // optional: handle taps
      },
    );

    // On iOS we still often want to explicitly request permissions at runtime
    // (e.g. to force the system permission dialog). Use the iOS-specific
    // implementation to request alert/badge/sound permissions.
    try {
      final iosImpl = _notifications
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

      final granted = await iosImpl?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Helpful small debug log while developing — if permissions are denied
      // notifications won't appear.
      // Note: `granted` can be `null` when not running on iOS.
      if (granted != null && !granted) {
        // ignore: avoid_print
        print('Notification permissions not granted on iOS');
      }
    } catch (e) {
      // ignore: avoid_print
      print('Failed to request iOS notification permissions: $e');
    }
  }

  /// Schedules a notification once per year (same month/day)
  static Future<void> scheduleYearlyAlert({
    required int id,
    required int month,
    required int day,
    int hour = 10,
    int minute = 0,
  }) async {
    final now = tz.TZDateTime.now(tz.local);

    final date = tz.TZDateTime(
      tz.local,
      now.year,
      month,
      day,
      hour,
      minute,
    );

    await _notifications.zonedSchedule(
      id,
      "Rød zone!",
      "Alle brødre bedes afholde sig fra korpolige glæder.",
      date,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'yearly_channel', 'Yearly Alerts',
          importance: Importance.max,
          priority: Priority.max,
        ),
        iOS: DarwinNotificationDetails(
          interruptionLevel: InterruptionLevel.critical,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Schedules a notification every Friday at a specific time
  static Future<void> scheduleWeeklyFriday({
    required int id,
    int hour = 15,
    int minute = 0,
  }) async {
    final now = tz.TZDateTime.now(tz.local);

    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    while (scheduled.weekday != DateTime.friday) {
      scheduled = scheduled.add(Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      id,
      "Friday Alert",
      "Your weekly Friday reminder.",
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_channel', 'Weekly Alerts',
          importance: Importance.max,
          priority: Priority.max,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> showTestNotification() async {
  
  try {
    // Wait 5 seconds so you can lock the screen
    await Future.delayed(Duration(seconds: 5));
    await _notifications.show(
      999,
      "Rød zone!",
      "Alle brødre bedes afholde sig fra korpolige glæder.",
      const NotificationDetails(
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      ),
    );
  } catch (e) {
    return;
  }
}
}
