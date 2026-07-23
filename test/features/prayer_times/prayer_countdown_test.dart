import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/hijri_date.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/prayer_name.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/prayer_timings.dart';

void main() {
  PrayerTimings makeTimings(DateTime day) => PrayerTimings(
        date: DateTime(day.year, day.month, day.day),
        imsak: DateTime(day.year, day.month, day.day, 4, 50),
        fajr: DateTime(day.year, day.month, day.day, 5, 0),
        sunrise: DateTime(day.year, day.month, day.day, 6, 30),
        dhuhr: DateTime(day.year, day.month, day.day, 12, 15),
        asr: DateTime(day.year, day.month, day.day, 15, 30),
        maghrib: DateTime(day.year, day.month, day.day, 18, 45),
        isha: DateTime(day.year, day.month, day.day, 20, 0),
        midnight: DateTime(day.year, day.month, day.day, 23, 59),
        hijriDate: const HijriDate(day: 1, month: 1, monthNameEn: 'Muharram', monthNameAr: 'محرم', year: 1447, weekdayEn: 'Monday'),
      );

  group('computePrayerCountdown', () {
    test('before Fajr: current is null, next is Fajr', () {
      final today = makeTimings(DateTime(2026, 1, 1));
      final now = DateTime(2026, 1, 1, 3, 0);

      final result = computePrayerCountdown(today: today, now: now);

      expect(result.currentPrayer, isNull);
      expect(result.nextPrayer, PrayerName.fajr);
      expect(result.isNextDayWrap, isFalse);
      expect(result.remaining, const Duration(hours: 2));
    });

    test('between Dhuhr and Asr: current is Dhuhr, next is Asr', () {
      final today = makeTimings(DateTime(2026, 1, 1));
      final now = DateTime(2026, 1, 1, 13, 0);

      final result = computePrayerCountdown(today: today, now: now);

      expect(result.currentPrayer, PrayerName.dhuhr);
      expect(result.nextPrayer, PrayerName.asr);
      expect(result.isNextDayWrap, isFalse);
    });

    test('after Isha (day-wrap): current is Isha, next is tomorrow\'s Fajr', () {
      final today = makeTimings(DateTime(2026, 1, 1));
      final tomorrow = makeTimings(DateTime(2026, 1, 2));
      final now = DateTime(2026, 1, 1, 21, 30);

      final result = computePrayerCountdown(today: today, now: now, tomorrowFajr: tomorrow.fajr);

      expect(result.currentPrayer, PrayerName.isha);
      expect(result.nextPrayer, PrayerName.fajr);
      expect(result.isNextDayWrap, isTrue);
      expect(result.nextPrayerTime, tomorrow.fajr);
      expect(result.remaining, tomorrow.fajr.difference(now));
    });

    test('after Isha with no tomorrowFajr falls back to +1 day same time-of-day', () {
      final today = makeTimings(DateTime(2026, 1, 1));
      final now = DateTime(2026, 1, 1, 21, 30);

      final result = computePrayerCountdown(today: today, now: now);

      expect(result.isNextDayWrap, isTrue);
      expect(result.nextPrayerTime, today.fajr.add(const Duration(days: 1)));
    });

    test('Ramadan detection reads Hijri month 9', () {
      final ramadanDate = const HijriDate(day: 1, month: 9, monthNameEn: 'Ramadan', monthNameAr: 'رمضان', year: 1447, weekdayEn: 'Monday');
      expect(ramadanDate.isRamadan, isTrue);

      final other = const HijriDate(day: 1, month: 3, monthNameEn: 'Rabi al-Awwal', monthNameAr: 'ربيع الأول', year: 1447, weekdayEn: 'Monday');
      expect(other.isRamadan, isFalse);
    });
  });
}
