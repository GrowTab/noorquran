import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../../features/prayer_times/data/datasources/prayer_times_local_datasource.dart';
import '../../features/prayer_times/data/models/prayer_timings_model.dart';
import '../database/hive_boxes.dart';
import 'home_widget_service.dart';
import 'notification_service.dart';

final _logger = Logger();

String _dateKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// Entry point run by `android_alarm_manager_plus` in a background isolate,
/// once a day, so scheduled prayer notifications keep existing even on days
/// the app is never opened in the foreground — including after a device
/// reboot, since the plugin re-registers its own boot receiver internally.
///
/// This only *re-schedules* using whatever prayer timings/settings are
/// already cached locally (no network call): the app itself refreshes the
/// cache with fresh API data whenever it's opened in the foreground. That
/// keeps this background isolate simple and avoids spinning up Dio/network
/// stacks off the main isolate.
@pragma('vm:entry-point')
Future<void> prayerAlarmDailyCallback() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    tz.initializeTimeZones();

    await Hive.initFlutter();
    final timingsBox = await Hive.openBox(HiveBoxes.prayerTimesCache);
    final monthlyBox = await Hive.openBox(HiveBoxes.prayerMonthlyCache);
    final settingsBox = await Hive.openBox(HiveBoxes.prayerSettings);
    final locationBox = await Hive.openBox(HiveBoxes.prayerLocation);

    final localDataSource = PrayerTimesLocalDataSourceImpl(
      timingsBox: timingsBox,
      monthlyBox: monthlyBox,
      settingsBox: settingsBox,
      locationBox: locationBox,
    );

    final settings = localDataSource.getSettings();
    final now = DateTime.now();

    final PrayerTimingsModel? today = localDataSource.getCachedTimings(_dateKey(now));
    final PrayerTimingsModel? tomorrow = localDataSource.getCachedTimings(_dateKey(now.add(const Duration(days: 1))));

    if (today == null) {
      _logger.w('prayerAlarmDailyCallback: no cached timings for today, skipping reschedule.');
      return;
    }

    final notificationService = NotificationService();
    await notificationService.init(requestPermissions: false);
    await notificationService.scheduleForDays(
      timingsByDay: [today, if (tomorrow != null) tomorrow],
      settings: settings,
    );

    await const HomeWidgetService().updateWidgetData(today);

    _logger.i('prayerAlarmDailyCallback: rescheduled prayer alarms and refreshed home widget.');
  } catch (e, stack) {
    _logger.e('prayerAlarmDailyCallback failed', error: e, stackTrace: stack);
  }
}
