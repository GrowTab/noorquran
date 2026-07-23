import 'package:equatable/equatable.dart';

import 'hijri_date.dart';
import 'prayer_name.dart';

/// One day's full set of prayer timings for a location, as returned by
/// AlAdhan's `/timings` endpoint (already resolved to local wall-clock time).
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

  /// Iftar time is simply Maghrib.
  DateTime get iftar => maghrib;

  Map<PrayerName, DateTime> get timesByPrayer => {
        PrayerName.fajr: fajr,
        PrayerName.sunrise: sunrise,
        PrayerName.dhuhr: dhuhr,
        PrayerName.asr: asr,
        PrayerName.maghrib: maghrib,
        PrayerName.isha: isha,
      };

  /// The five obligatory prayers in order (excludes Sunrise).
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

/// Result of the pure "what's happening right now" computation.
class PrayerCountdown extends Equatable {
  /// The prayer whose window we are currently in (null before Fajr with no
  /// prior day's Isha available).
  final PrayerName? currentPrayer;

  /// The next upcoming prayer.
  final PrayerName nextPrayer;

  /// Absolute time of [nextPrayer].
  final DateTime nextPrayerTime;

  /// Time remaining until [nextPrayerTime].
  final Duration remaining;

  /// Whether [nextPrayerTime] falls on the following day (after Isha).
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

/// Pure domain logic for "current prayer" / "next prayer" / "time
/// remaining", kept free of any I/O so it's trivially unit-testable.
///
/// [today] must be the timings for the calendar day containing [now].
/// [tomorrowFajr] is required to compute the countdown after today's Isha
/// (the day-wrap case) — pass the next day's Fajr time if available; if
/// omitted, the countdown falls back to "tomorrow same Fajr time-of-day".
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

  // After Isha: next prayer is tomorrow's Fajr.
  final nextFajr = tomorrowFajr ?? today.fajr.add(const Duration(days: 1));
  return PrayerCountdown(
    currentPrayer: PrayerName.isha,
    nextPrayer: PrayerName.fajr,
    nextPrayerTime: nextFajr,
    remaining: nextFajr.difference(now),
    isNextDayWrap: true,
  );
}
