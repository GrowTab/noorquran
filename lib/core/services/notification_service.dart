import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../features/islamic_calendar/domain/hijri_calendar.dart';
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
  static const String _adhanChannelId = 'prayer_adhan_channel_v2';
  static const String _silentChannelId = 'prayer_silent_channel';
  static const String _remindersChannelId = 'noor_reminders_channel';
  static const int verseReminderIdBase = 7000;
  static const int verseReminderDays = 14;

  /// Base file name (no extension) of the Azan raw resource under
  /// android/app/src/main/res/raw/. Must be added by the project owner.
  static const String _azanRawResourceName = 'azan';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// [requestPermissions] must be false when called from a background isolate
  /// (no Activity is available there to show permission prompts).
  Future<void> init({bool requestPermissions = true}) async {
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
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _remindersChannelId,
        'Daily verse and Islamic events',
        description: 'Gentle reminders: verse of the day, Eid, Laylat al Qadr and white days.',
        importance: Importance.defaultImportance,
      ),
    );
    if (!requestPermissions) return;

    await androidPlugin?.requestNotificationsPermission();
    // Only open the system exact-alarm screen when it is actually missing,
    // instead of on every app launch.
    final canExact = await androidPlugin?.canScheduleExactNotifications() ?? true;
    if (!canExact) {
      await androidPlugin?.requestExactAlarmsPermission();
    }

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

        Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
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
          androidScheduleMode: mode,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );

        try {
          await schedule(AndroidScheduleMode.exactAllowWhileIdle);
        } on PlatformException catch (e) {
          if (e.code != 'exact_alarms_not_permitted') rethrow;
          // Exact alarms were denied by the user/OS: fall back to an inexact
          // alarm so the reminder still fires (possibly a few minutes late).
          await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
        }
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

  // ---------------------------------------------------------------------
  // Gentle reminders (verse of the day, Islamic events)
  // ---------------------------------------------------------------------

  /// Asks for notification permission (call when the user turns a reminder on).
  Future<void> requestReminderPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(alert: true, badge: true, sound: true);
  }

  // The device time zone is not configured for the timezone package, so an
  // absolute instant is scheduled (as UTC) from the local wall clock time.
  Future<void> _scheduleAbsolute(int id, DateTime localTime, String title, String body) {
    return _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(localTime, tz.UTC),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _remindersChannelId,
          'Daily verse and Islamic events',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelVerseReminders() async {
    for (var i = 0; i < verseReminderDays; i++) {
      await _plugin.cancel(verseReminderIdBase + i);
    }
  }

  Future<void> cancelCalendarReminders() async {
    for (var i = 0; i < 100; i++) {
      await _plugin.cancel(kEventReminderIdBase + i);
    }
  }

  /// Schedules one "verse of the day" notification per day for the next
  /// [verseReminderDays] days at [hour]:[minute]. [verseFor] returns the
  /// title and body for a given date.
  Future<void> scheduleVerseReminders({
    required int hour,
    required int minute,
    required ({String title, String body}) Function(DateTime date) verseFor,
  }) async {
    await cancelVerseReminders();
    final now = DateTime.now();
    for (var i = 0; i < verseReminderDays; i++) {
      final date = DateTime(now.year, now.month, now.day + i);
      final at = DateTime(date.year, date.month, date.day, hour, minute);
      if (!at.isAfter(now)) continue;
      final v = verseFor(date);
      await _scheduleAbsolute(verseReminderIdBase + i, at, v.title, v.body);
    }
  }

  Future<void> scheduleCalendarReminders(List<PlannedReminder> plan) async {
    await cancelCalendarReminders();
    for (final r in plan) {
      await _scheduleAbsolute(r.id, r.at, r.title, r.body);
    }
  }

  static const int fridayReminderWeeks = 4;
  static const int kahfReminderIdBase = 7200;
  static const int jumuahReminderIdBase = 7210;
  static const int zakatReminderId = 7300;

  /// Schedules a single reminder at an absolute local time.
  Future<void> scheduleReminderAt(int id, DateTime localTime, String title, String body) =>
      _scheduleAbsolute(id, localTime, title, body);

  Future<void> cancelReminder(int id) => _plugin.cancel(id);

  /// Friday reminders for the next [fridayReminderWeeks] Fridays: Surah Al Kahf
  /// in the morning and a Jumuah reminder at [jumuahHour]:[jumuahMinute].
  Future<void> scheduleFridayReminders({
    required bool kahf,
    required bool jumuah,
    required int jumuahHour,
    required int jumuahMinute,
    required String kahfTitle,
    required String kahfBody,
    required String jumuahTitle,
    required String jumuahBody,
  }) async {
    for (var i = 0; i < fridayReminderWeeks; i++) {
      await _plugin.cancel(kahfReminderIdBase + i);
      await _plugin.cancel(jumuahReminderIdBase + i);
    }
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    while (day.weekday != DateTime.friday) {
      day = DateTime(day.year, day.month, day.day + 1);
    }
    for (var i = 0; i < fridayReminderWeeks; i++) {
      final friday = DateTime(day.year, day.month, day.day + 7 * i);
      if (kahf) {
        final at = DateTime(friday.year, friday.month, friday.day, 8);
        if (at.isAfter(now)) await _scheduleAbsolute(kahfReminderIdBase + i, at, kahfTitle, kahfBody);
      }
      if (jumuah) {
        final at = DateTime(friday.year, friday.month, friday.day, jumuahHour, jumuahMinute);
        if (at.isAfter(now)) await _scheduleAbsolute(jumuahReminderIdBase + i, at, jumuahTitle, jumuahBody);
      }
    }
  }
}
