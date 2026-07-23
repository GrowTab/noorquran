import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/prayer_location.dart';
import '../entities/prayer_settings.dart';
import '../entities/prayer_timings.dart';
import '../repositories/prayer_times_repository.dart';

class GetTodayTimings {
  final PrayerTimesRepository repository;

  const GetTodayTimings(this.repository);

  Future<Either<Failure, PrayerTimings>> call({
    required PrayerLocation location,
    required PrayerSettings settings,
    DateTime? date,
  }) =>
      repository.getTodayTimings(location: location, settings: settings, date: date);
}
