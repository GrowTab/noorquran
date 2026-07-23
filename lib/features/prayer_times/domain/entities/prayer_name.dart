/// The five daily obligatory prayers, ordered Fajr → Isha. Sunrise is
/// tracked separately (not a prayer) for the "current prayer" window logic.
enum PrayerName { fajr, sunrise, dhuhr, asr, maghrib, isha }

extension PrayerNameX on PrayerName {
  String get label => switch (this) {
        PrayerName.fajr => 'Fajr',
        PrayerName.sunrise => 'Sunrise',
        PrayerName.dhuhr => 'Dhuhr',
        PrayerName.asr => 'Asr',
        PrayerName.maghrib => 'Maghrib',
        PrayerName.isha => 'Isha',
      };

  /// Whether this counts as one of the five obligatory prayers (excludes Sunrise).
  bool get isObligatory => this != PrayerName.sunrise;
}
