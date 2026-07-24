import 'package:equatable/equatable.dart';

import 'hijri_date.dart';
import 'prayer_name.dart';

class PrayerTimings extends Equatable {
  final DateTime date;
  final DateTime imsak;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime midnight;
  final HijriDate hijriDate;

  const PrayerTimings({
    required this.date,
    required this.imsak,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.midnight,
    required this.hijriDate,
  });

  DateTime get iftar => maghrib;

  Map<PrayerName, DateTime> get timesByPrayer => {
        PrayerName.fajr: fajr,
        PrayerName.sunrise: sunrise,
        PrayerName.dhuhr: dhuhr,
        PrayerName.asr: asr,
        PrayerName.maghrib: maghrib,
        PrayerName.isha: isha,
      };

  Map<PrayerName, DateTime> get obligatoryTimesByPrayer => {
        PrayerName.fajr: fajr,
        PrayerName.dhuhr: dhuhr,
        PrayerName.asr: asr,
        PrayerName.maghrib: maghrib,
        PrayerName.isha: isha,
      };

  @override
  List<Object?> get props => [date, imsak, fajr, sunrise, dhuhr, asr, maghrib, isha, midnight, hijriDate];
}

class PrayerCountdown extends Equatable {

  final PrayerName? currentPrayer;

  final PrayerName nextPrayer;

  final DateTime nextPrayerTime;

  final Duration remaining;

  final bool isNextDayWrap;

  const PrayerCountdown({
    required this.currentPrayer,
    required this.nextPrayer,
    required this.nextPrayerTime,
    required this.remaining,
    required this.isNextDayWrap,
  });

  @override
  List<Object?> get props => [currentPrayer, nextPrayer, nextPrayerTime, remaining, isNextDayWrap];
}

PrayerCountdown computePrayerCountdown({
  required PrayerTimings today,
  required DateTime now,
  DateTime? tomorrowFajr,
}) {
  final ordered = <MapEntry<PrayerName, DateTime>>[
    MapEntry(PrayerName.fajr, today.fajr),
    MapEntry(PrayerName.sunrise, today.sunrise),
    MapEntry(PrayerName.dhuhr, today.dhuhr),
    MapEntry(PrayerName.asr, today.asr),
    MapEntry(PrayerName.maghrib, today.maghrib),
    MapEntry(PrayerName.isha, today.isha),
  ];

  for (var i = 0; i < ordered.length; i++) {
    final entry = ordered[i];
    if (now.isBefore(entry.value)) {
      final current = i == 0 ? null : ordered[i - 1].key;
      return PrayerCountdown(
        currentPrayer: current,
        nextPrayer: entry.key,
        nextPrayerTime: entry.value,
        remaining: entry.value.difference(now),
        isNextDayWrap: false,
      );
    }
  }

  final nextFajr = tomorrowFajr ?? today.fajr.add(const Duration(days: 1));
  return PrayerCountdown(
    currentPrayer: PrayerName.isha,
    nextPrayer: PrayerName.fajr,
    nextPrayerTime: nextFajr,
    remaining: nextFajr.difference(now),
    isNextDayWrap: true,
  );
}
