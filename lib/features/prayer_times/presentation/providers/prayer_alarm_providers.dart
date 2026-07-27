import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../../../../core/di/core_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import 'prayer_settings_providers.dart';
import 'prayer_times_providers.dart';

final _prayerAlarmLogger = Logger();

/// Keeps the device's scheduled Azan/notification alarms in sync with the
/// latest fetched (or cached) prayer timings and the user's prayer settings.
///
/// Watching this provider anywhere in the widget tree (it is watched once
/// from the app root) is enough to (re)schedule notifications:
/// - on cold start,
/// - whenever today's or tomorrow's timings finish loading/refreshing,
/// - whenever the user changes calculation method, madhab, per-prayer
///   notification config, or the Azan toggle.
///
/// [NotificationService.scheduleForDays] cancels-then-reschedules every time,
/// so re-entering this provider never creates duplicate alarms.
final prayerAlarmSyncProvider = FutureProvider<void>((ref) async {
  final settings = ref.watch(prayerSettingsNotifierProvider);
  final today = await ref.watch(todayTimingsProvider.future);

  // Tomorrow's timings are best-effort: if they fail to load (e.g. offline
  // and not cached yet) we still schedule today's remaining prayers.
  final tomorrow = await AsyncValue.guard(() => ref.watch(tomorrowTimingsProvider.future));

  final notificationService = ref.watch(notificationServiceProvider);

  try {
    await notificationService.scheduleForDays(
      timingsByDay: [today, if (tomorrow.hasValue) tomorrow.value!],
      settings: settings,
    );
  } catch (e, stack) {
    _prayerAlarmLogger.e('Failed to schedule prayer alarms', error: e, stackTrace: stack);
  }
});

/// Pushes today's prayer timings to the Android home-screen widget.
///
/// This was previously dead code: [HomeWidgetService.updateWidgetData]
/// existed but nothing ever called it, so `PrayerWidgetProvider` always
/// rendered its layout defaults ("--:--"). Watching this provider (done once
/// from the app root, alongside [prayerAlarmSyncProvider]) is what actually
/// populates the widget, and keeps it refreshed whenever today's timings
/// reload (app open, daily rollover, cache refresh).
final prayerHomeWidgetSyncProvider = FutureProvider<void>((ref) async {
  final today = await ref.watch(todayTimingsProvider.future);
  final lastRead = ref.watch(lastReadNotifierProvider).valueOrNull;
  final homeWidgetService = ref.watch(homeWidgetServiceProvider);

  try {
    await homeWidgetService.updateWidgetData(today);
    await homeWidgetService.updateLastRead(lastRead);
  } catch (e, stack) {
    _prayerAlarmLogger.e('Failed to update home widget', error: e, stackTrace: stack);
  }
});
