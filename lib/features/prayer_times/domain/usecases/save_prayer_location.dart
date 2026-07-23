import '../entities/prayer_location.dart';
import '../repositories/prayer_times_repository.dart';

class SavePrayerLocation {
  final PrayerTimesRepository repository;

  const SavePrayerLocation(this.repository);

  Future<void> call(PrayerLocation location) => repository.savePrayerLocation(location);
}
