import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      const initSetting =
          InitializationSettings(android: androidInit, iOS: iosInit);
      await _plugin.initialize(initSetting);
      _initialized = true;
    } catch (_) {}
  }

  static Future<void> scheduleDailyReport() async {
    if (!_initialized) return;
    try {
      final location = tz.local;
      final now = tz.TZDateTime.now(location);

      var scheduledTime =
          tz.TZDateTime(location, now.year, now.month, now.day, 23, 0);
      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }

      const androidDetails = AndroidNotificationDetails(
        "daily_stat",
        "每日消费统计",
        importance: Importance.max,
        priority: Priority.high,
      );

      const detail = NotificationDetails(android: androidDetails);

      await _plugin.zonedSchedule(
        0,
        "今日消费统计",
        "点击查看当日花销与AI建议",
        scheduledTime,
        detail,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }

  static Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
