import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/services/notification_service.dart';
import '../../../islamic_calendar/domain/hijri_calendar.dart';
import '../../domain/reminder_prefs.dart';

const String kReminderPrefsKey = 'reminder_prefs';

class ReminderPrefsNotifier extends Notifier<ReminderPrefs> {
  @override
  ReminderPrefs build() {
    try {
      final raw = ref.read(settingsBoxProvider).get(kReminderPrefsKey);
      return ReminderPrefs.fromMap(raw is Map ? raw : null);
    } catch (_) {
      return const ReminderPrefs();
    }
  }

  Future<void> update(ReminderPrefs prefs) async {
    final wasOff = !state.anyEnabled;
    final nowOn = prefs.anyEnabled;
    state = prefs;
    try {
      await ref.read(settingsBoxProvider).put(kReminderPrefsKey, prefs.toMap());
      if (wasOff && nowOn) {
        await ref.read(notificationServiceProvider).requestReminderPermission();
      }
    } catch (e) {
      debugPrint('Saving reminder prefs failed: $e');
    }
  }
}

final reminderPrefsProvider = NotifierProvider<ReminderPrefsNotifier, ReminderPrefs>(ReminderPrefsNotifier.new);

/// Hijri day adjustment shared by the calendar screen and reminders.
final hijriOffsetProvider = Provider<int>((ref) => ref.watch(reminderPrefsProvider.select((p) => p.hijriOffset)));

/// Keeps scheduled reminders in sync. Watch once from the app root. Runs at
/// start and whenever preferences or the app language change, and always
/// refills the rolling window of upcoming notifications.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final prefs = ref.watch(reminderPrefsProvider);
  final language = ref.watch(appLanguageProvider).name;
  final service = ref.read(notificationServiceProvider);
  try {
    if (prefs.verseEnabled) {
      await service.scheduleVerseReminders(
        hour: prefs.hour,
        minute: prefs.minute,
        verseFor: (date) {
          final v = reminderVerseFor(date);
          final ur = language == 'ur';
          return (
            title: ur ? 'آج کی آیت' : 'Verse of the day',
            body: ur
                ? 'آج کی آیت: سورۃ ${v.name}، آیت ${v.ayah}۔ پڑھنے کے لیے کھولیں۔'
                : 'Today: Surah ${v.name}, verse ${v.ayah}. Tap to read.',
          );
        },
      );
    } else {
      await service.cancelVerseReminders();
    }

    if (prefs.eventsEnabled || prefs.whiteDaysEnabled) {
      final plan = planCalendarReminders(
        now: DateTime.now(),
        events: prefs.eventsEnabled,
        whiteDays: prefs.whiteDaysEnabled,
        offsetDays: prefs.hijriOffset,
        languageCode: language,
      );
      await service.scheduleCalendarReminders(plan);
    } else {
      await service.cancelCalendarReminders();
    }

    final ur = language == 'ur';
    await service.scheduleFridayReminders(
      kahf: prefs.kahfEnabled,
      jumuah: prefs.jumuahEnabled,
      jumuahHour: prefs.jumuahHour,
      jumuahMinute: prefs.jumuahMinute,
      kahfTitle: ur ? 'جمعہ مبارک' : 'Jumuah Mubarak',
      kahfBody: ur ? 'آج سورۃ الکہف پڑھنا نہ بھولیں۔' : 'Do not forget to read Surah Al Kahf today.',
      jumuahTitle: ur ? 'جمعہ کی تیاری' : 'Jumuah prayer soon',
      jumuahBody: ur
          ? 'غسل، خوشبو اور جلدی مسجد پہنچنے کی کوشش کریں۔ درود کثرت سے پڑھیں۔'
          : 'Get ready for Jumuah and send plenty of blessings on the Prophet.',
    );

    if (prefs.zakatEnabled) {
      final due = nextHijriOccurrence(DateTime.now(), prefs.zakatMonth, prefs.zakatDay, offsetDays: prefs.hijriOffset);
      final at = DateTime(due.year, due.month, due.day - 1, 9);
      if (at.isAfter(DateTime.now())) {
        await service.scheduleReminderAt(
          NotificationService.zakatReminderId,
          at,
          ur ? 'زکوٰۃ کی یاد دہانی' : 'Zakat reminder',
          ur ? 'کل آپ کی زکوٰۃ کی تاریخ ہے۔ حساب لگانے کے لیے کھولیں۔' : 'Your zakat date is tomorrow. Open to calculate.',
        );
      }
    } else {
      await service.cancelReminder(NotificationService.zakatReminderId);
    }
  } catch (e) {
    debugPrint('Reminder sync failed: $e');
  }
});
