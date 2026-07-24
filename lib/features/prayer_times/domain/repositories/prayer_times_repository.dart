import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/prayer_location.dart';
import '../entities/prayer_settings.dart';
import '../entities/prayer_timings.dart';

abstract class PrayerTimesRepository {

  Future<Either<Failure, PrayerTimings>> getTodayTimings({
    required PrayerLocation location,
    required PrayerSettings settings,
    DateTime? date,
  });

  Future<Either<Failure, List<PrayerTimings>>> getMonthlyTimings({
    required PrayerLocation location,
    required PrayerSettings settings,
    required int year,
    required int month,
  });

  PrayerSettings getPrayerSettings();

  Future<void> savePrayerSettings(PrayerSettings settings);

  PrayerLocation? getPrayerLocation();

  Future<void> savePrayerLocation(PrayerLocation location);
}
