import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/prayer_location.dart';
import '../entities/prayer_settings.dart';
import '../entities/prayer_timings.dart';
import '../repositories/prayer_times_repository.dart';

class GetMonthlyTimings {
  final PrayerTimesRepository repository;

  const GetMonthlyTimings(this.repository);

  Future<Either<Failure, List<PrayerTimings>>> call({
    required PrayerLocation location,
    required PrayerSettings settings,
    required int year,
    required int month,
  }) =>
      repository.getMonthlyTimings(location: location, settings: settings, year: year, month: month);
}
