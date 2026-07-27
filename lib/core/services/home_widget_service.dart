import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../../features/home/domain/entities/last_read.dart';
import '../../features/prayer_times/domain/entities/prayer_name.dart';
import '../../features/prayer_times/domain/entities/prayer_timings.dart';

class HomeWidgetService {
  const HomeWidgetService();

  static const String _androidWidgetProviderName = 'PrayerWidgetProvider';

  Future<void> updateWidgetData(PrayerTimings timings) async {
    final now = DateTime.now();
    final obligatory = timings.obligatoryTimesByPrayer.entries.toList();

    PrayerName? currentPrayer;
    PrayerName nextPrayer = PrayerName.fajr;
    DateTime nextPrayerTime = timings.fajr;
    for (var i = 0; i < obligatory.length; i++) {
      if (now.isBefore(obligatory[i].value)) {
        currentPrayer = i == 0 ? null : obligatory[i - 1].key;
        nextPrayer = obligatory[i].key;
        nextPrayerTime = obligatory[i].value;
        break;
      }
      if (i == obligatory.length - 1) {
        // Past Isha — still "in" Isha until Fajr tomorrow.
        currentPrayer = obligatory[i].key;
      }
    }

    await HomeWidget.saveWidgetData<String>('current_prayer_name', currentPrayer?.label ?? '');
    await HomeWidget.saveWidgetData<String>('next_prayer_name', nextPrayer.label);
    await HomeWidget.saveWidgetData<String>('next_prayer_time', DateFormat.Hm().format(nextPrayerTime));
    await HomeWidget.saveWidgetData<String>('fajr_time', DateFormat.Hm().format(timings.fajr));
    await HomeWidget.saveWidgetData<String>('dhuhr_time', DateFormat.Hm().format(timings.dhuhr));
    await HomeWidget.saveWidgetData<String>('asr_time', DateFormat.Hm().format(timings.asr));
    await HomeWidget.saveWidgetData<String>('maghrib_time', DateFormat.Hm().format(timings.maghrib));
    await HomeWidget.saveWidgetData<String>('isha_time', DateFormat.Hm().format(timings.isha));
    await HomeWidget.updateWidget(androidName: _androidWidgetProviderName);
  }

  Future<void> updateLastRead(LastRead? lastRead) async {
    await HomeWidget.saveWidgetData<String>('last_read_surah_name', lastRead?.surahNameEnglish);
    await HomeWidget.saveWidgetData<String>('last_read_surah_number', lastRead?.surahNumber.toString());
    await HomeWidget.saveWidgetData<String>('last_read_ayah', lastRead?.ayahNumber.toString());
    await HomeWidget.updateWidget(androidName: _androidWidgetProviderName);
  }
}
