import '../../domain/entities/prayer_timings.dart';
import 'hijri_date_model.dart';

class PrayerTimingsModel extends PrayerTimings {
  const PrayerTimingsModel({
    required super.date,
    required super.imsak,
    required super.fajr,
    required super.sunrise,
    required super.dhuhr,
    required super.asr,
    required super.maghrib,
    required super.isha,
    required super.midnight,
    required super.hijriDate,
  });

  /// Parses one day's entry from AlAdhan's `/timings` or `/calendar`
  /// response (the object at `data` for `/timings`, or one element of the
  /// `data` array for `/calendar`).
  factory PrayerTimingsModel.fromAlAdhanJson(Map<String, dynamic> json) {
    final timings = json['timings'] as Map<String, dynamic>;
    final dateJson = json['date'] as Map<String, dynamic>;
    final gregorian = dateJson['gregorian'] as Map<String, dynamic>;
    final hijri = HijriDateModel.fromAlAdhanJson(dateJson['hijri'] as Map<String, dynamic>);

    final dateStr = gregorian['date'] as String; // DD-MM-YYYY
    final parts = dateStr.split('-');
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);
    final baseDate = DateTime(year, month, day);

    DateTime parseTime(String key) {
      final raw = (timings[key] as String).split(' ').first; // strip " (TZ)" suffix if present
      final hm = raw.split(':');
      return DateTime(year, month, day, int.parse(hm[0]), int.parse(hm[1]));
    }

    return PrayerTimingsModel(
      date: baseDate,
      imsak: parseTime('Imsak'),
      fajr: parseTime('Fajr'),
      sunrise: parseTime('Sunrise'),
      dhuhr: parseTime('Dhuhr'),
      asr: parseTime('Asr'),
      maghrib: parseTime('Maghrib'),
      isha: parseTime('Isha'),
      midnight: parseTime('Midnight'),
      hijriDate: hijri,
    );
  }

  factory PrayerTimingsModel.fromJson(Map<String, dynamic> json) => PrayerTimingsModel(
        date: DateTime.parse(json['date'] as String),
        imsak: DateTime.parse(json['imsak'] as String),
        fajr: DateTime.parse(json['fajr'] as String),
        sunrise: DateTime.parse(json['sunrise'] as String),
        dhuhr: DateTime.parse(json['dhuhr'] as String),
        asr: DateTime.parse(json['asr'] as String),
        maghrib: DateTime.parse(json['maghrib'] as String),
        isha: DateTime.parse(json['isha'] as String),
        midnight: DateTime.parse(json['midnight'] as String),
        hijriDate: HijriDateModel.fromJson(json['hijriDate'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'imsak': imsak.toIso8601String(),
        'fajr': fajr.toIso8601String(),
        'sunrise': sunrise.toIso8601String(),
        'dhuhr': dhuhr.toIso8601String(),
        'asr': asr.toIso8601String(),
        'maghrib': maghrib.toIso8601String(),
        'isha': isha.toIso8601String(),
        'midnight': midnight.toIso8601String(),
        'hijriDate': (hijriDate as HijriDateModel).toJson(),
      };
}
