import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../features/prayer_times/domain/entities/prayer_name.dart';
import '../../features/prayer_times/domain/entities/prayer_settings.dart';
import '../../features/prayer_times/domain/entities/prayer_timings.dart';

/// Schedules local notifications for enabled prayers using their configured
/// per-prayer offset. Call [init] once in `main.dart` (after
/// `tz.initializeTimeZones()`), then [scheduleForToday] whenever today's
/// timings/settings are (re)loaded.
class NotificationService {
  static const String _adhanChannelId = 'prayer_adhan_channel';
  static const String _silentChannelId = 'prayer_silent_channel';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _plugin.initialize(const InitializationSettings(android: androidInit, iOS: iosInit));

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _adhanChannelId,
        'Prayer Reminders',
        description: 'Notifications for each prayer time.',
        importance: Importance.high,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _silentChannelId,
        'Prayer Reminders (Silent)',
        description: 'Silent notifications for each prayer time.',
        importance: Importance.defaultImportance,
        playSound: false,
      ),
    );
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();

    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Cancels any previously scheduled prayer notifications and schedules
  /// today's enabled ones, per their configured offset/silent setting.
  Future<void> scheduleForToday({required PrayerTimings timings, required PrayerSettings settings}) async {
    await cancelAll();

    for (final entry in timings.obligatoryTimesByPrayer.entries) {
      final config = settings.notifications[entry.key];
      if (config == null || !config.enabled) continue;

      final scheduledTime = entry.value.subtract(Duration(minutes: config.offsetMinutes));
      if (scheduledTime.isBefore(DateTime.now())) continue;

      await _plugin.zonedSchedule(
        entry.key.index,
        entry.key.label,
        config.offsetMinutes == 0 ? 'It\'s time for ${entry.key.label} prayer.' : '${entry.key.label} in ${config.offsetMinutes} minutes.',
        tz.TZDateTime.from(scheduledTime, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            config.silent ? _silentChannelId : _adhanChannelId,
            config.silent ? 'Prayer Reminders (Silent)' : 'Prayer Reminders',
            playSound: !config.silent,
          ),
          iOS: DarwinNotificationDetails(presentSound: !config.silent),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}
