import '../entities/prayer_settings.dart';
import '../repositories/prayer_times_repository.dart';

class SavePrayerSettings {
  final PrayerTimesRepository repository;

  const SavePrayerSettings(this.repository);

  Future<void> call(PrayerSettings settings) => repository.savePrayerSettings(settings);
}
