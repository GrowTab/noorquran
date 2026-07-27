import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../features/prayer_times/domain/entities/prayer_name.dart';
import '../../features/prayer_times/domain/entities/prayer_settings.dart';
import '../../features/prayer_times/domain/entities/prayer_timings.dart';

/// Schedules and shows prayer-time notifications, optionally playing the
/// full Azan as the notification's sound.
///
/// Playback is driven entirely by the Android notification channel's sound
/// (a raw resource at `android/app/src/main/res/raw/azan.mp3`) rather than a
/// custom foreground service/audio player. This lets Android itself own
/// waking the device, playing the full-length Azan, and stopping it when the
/// file ends — reliably, even when the app is closed or the device rebooted
/// (once alarms are rescheduled), without extra background-execution risk.
///
/// NOTE: Android notification channel sound/importance is immutable after
/// creation. If `azan.mp3` is added/changed after the app has already run
/// once on a device, bump [_adhanChannelId] (e.g. `_v2`) so Android creates
/// a fresh channel with the new sound instead of keeping the old cached one.
class NotificationService {
  static const String _adhanChannelId = 'prayer_adhan_channel_v1';
  static const String _silentChannelId = 'prayer_silent_channel';

  /// Base file name (no extension) of the Azan raw resource under
  /// android/app/src/main/res/raw/. Must be added by the project owner.
  static const String _azanRawResourceName = 'azan';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _plugin.initialize(const InitializationSettings(android: androidInit, iOS: iosInit));

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _adhanChannelId,
        'Prayer Reminders (Azan)',
        description: 'Plays the Azan when a prayer time is reached.',
        importance: Importance.max,
        sound: RawResourceAndroidNotificationSound(_azanRawResourceName),
        audioAttributesUsage: AudioAttributesUsage.alarm,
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

  /// Maximum number of upcoming days [scheduleForDays] will accept. Each day
  /// gets its own block of notification ids (see [_idFor]) so today's and
  /// tomorrow's alarm for the same prayer never collide/overwrite one another.
  static const int _maxDays = 2;
  static const int _idsPerDay = 10;

  int _idFor(int dayIndex, PrayerName prayer) => dayIndex * _idsPerDay + prayer.index;

  /// Schedules notifications for every obligatory prayer, for each entry in
  /// [timingsByDay] (in chronological order, e.g. `[today, tomorrow]`),
  /// whose computed time is still in the future. Any previously scheduled
  /// prayer notifications are cancelled first so re-running this (e.g.
  /// after a settings change, app resume, or daily background refresh)
  /// never produces duplicate alarms.
  Future<void> scheduleForDays({required List<PrayerTimings> timingsByDay, required PrayerSettings settings}) async {
    assert(timingsByDay.length <= _maxDays, 'Increase _maxDays/_idsPerDay if scheduling further ahead.');
    await cancelAll();

    for (var dayIndex = 0; dayIndex < timingsByDay.length; dayIndex++) {
      final timings = timingsByDay[dayIndex];

      for (final entry in timings.obligatoryTimesByPrayer.entries) {
        final config = settings.notifications[entry.key];
        if (config == null || !config.enabled) continue;

        final scheduledTime = entry.value.subtract(Duration(minutes: config.offsetMinutes));
        if (scheduledTime.isBefore(DateTime.now())) continue;

        final playAzan = settings.azanEnabled && !config.silent;

        await _plugin.zonedSchedule(
          _idFor(dayIndex, entry.key),
          'Prayer Time',
          config.offsetMinutes == 0
              ? "It's time for ${entry.key.label}"
              : '${entry.key.label} in ${config.offsetMinutes} minutes',
          tz.TZDateTime.from(scheduledTime, tz.local),
          NotificationDetails(
            android: AndroidNotificationDetails(
              playAzan ? _adhanChannelId : _silentChannelId,
              playAzan ? 'Prayer Reminders (Azan)' : 'Prayer Reminders (Silent)',
              playSound: playAzan,
              category: AndroidNotificationCategory.alarm,
              fullScreenIntent: false,
            ),
            iOS: DarwinNotificationDetails(presentSound: playAzan),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  /// Convenience wrapper for scheduling a single day.
  Future<void> scheduleForToday({required PrayerTimings timings, required PrayerSettings settings}) =>
      scheduleForDays(timingsByDay: [timings], settings: settings);

  /// Cancels only the obligatory-prayer notification ids used by
  /// [scheduleForDays], leaving any other app notifications untouched.
  Future<void> cancelAll() async {
    for (var dayIndex = 0; dayIndex < _maxDays; dayIndex++) {
      for (final prayer in PrayerName.values.where((n) => n.isObligatory)) {
        await _plugin.cancel(_idFor(dayIndex, prayer));
      }
    }
  }
}
