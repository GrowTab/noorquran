import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../../features/prayer_times/domain/entities/prayer_name.dart';
import '../../features/prayer_times/domain/entities/prayer_timings.dart';

/// Bridges today's prayer data to the native Android home-screen widget
/// (`PrayerWidgetProvider`) via `home_widget`'s shared-preferences-backed
/// data channel. iOS WidgetKit needs a Xcode extension target that can't be
/// created from file edits alone — see the module's known limitations.
class HomeWidgetService {
  const HomeWidgetService();

  static const String _androidWidgetProviderName = 'PrayerWidgetProvider';

  Future<void> updateWidgetData(PrayerTimings timings) async {
    await HomeWidget.saveWidgetData<String>('next_prayer_name', _nextPrayerLabel(timings));
    await HomeWidget.saveWidgetData<String>('next_prayer_time', _nextPrayerTime(timings));
    await HomeWidget.saveWidgetData<String>('fajr_time', DateFormat.Hm().format(timings.fajr));
    await HomeWidget.saveWidgetData<String>('dhuhr_time', DateFormat.Hm().format(timings.dhuhr));
    await HomeWidget.saveWidgetData<String>('asr_time', DateFormat.Hm().format(timings.asr));
    await HomeWidget.saveWidgetData<String>('maghrib_time', DateFormat.Hm().format(timings.maghrib));
    await HomeWidget.saveWidgetData<String>('isha_time', DateFormat.Hm().format(timings.isha));
    await HomeWidget.updateWidget(androidName: _androidWidgetProviderName);
  }

  String _nextPrayerLabel(PrayerTimings timings) {
    final now = DateTime.now();
    for (final entry in timings.obligatoryTimesByPrayer.entries) {
      if (now.isBefore(entry.value)) return entry.key.label;
    }
    return 'Fajr';
  }

  String _nextPrayerTime(PrayerTimings timings) {
    final now = DateTime.now();
    for (final entry in timings.obligatoryTimesByPrayer.entries) {
      if (now.isBefore(entry.value)) return DateFormat.Hm().format(entry.value);
    }
    return DateFormat.Hm().format(timings.fajr);
  }
}
