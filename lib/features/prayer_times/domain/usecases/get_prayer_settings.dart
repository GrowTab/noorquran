import '../entities/prayer_settings.dart';
import '../repositories/prayer_times_repository.dart';

class GetPrayerSettings {
  final PrayerTimesRepository repository;

  const GetPrayerSettings(this.repository);

  PrayerSettings call() => repository.getPrayerSettings();
}
