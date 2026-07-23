import '../entities/prayer_location.dart';
import '../repositories/prayer_times_repository.dart';

class GetPrayerLocation {
  final PrayerTimesRepository repository;

  const GetPrayerLocation(this.repository);

  PrayerLocation? call() => repository.getPrayerLocation();
}
