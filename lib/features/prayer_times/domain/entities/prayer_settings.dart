import 'package:equatable/equatable.dart';

import 'calculation_method.dart';
import 'madhab.dart';
import 'prayer_name.dart';

/// Per-prayer notification config: enabled + reminder offset in minutes
/// before the prayer time (0 = at the prayer time).
class PrayerNotificationSetting extends Equatable {
  final bool enabled;
  final int offsetMinutes;
  final bool silent;

  const PrayerNotificationSetting({this.enabled = true, this.offsetMinutes = 0, this.silent = false});

  PrayerNotificationSetting copyWith({bool? enabled, int? offsetMinutes, bool? silent}) => PrayerNotificationSetting(
        enabled: enabled ?? this.enabled,
        offsetMinutes: offsetMinutes ?? this.offsetMinutes,
        silent: silent ?? this.silent,
      );

  @override
  List<Object?> get props => [enabled, offsetMinutes, silent];
}

/// User-configurable Prayer Times preferences, persisted to Hive.
class PrayerSettings extends Equatable {
  final CalculationMethod calculationMethod;
  final Madhab madhab;
  final Map<PrayerName, PrayerNotificationSetting> notifications;
  final Map<PrayerName, int> tuneOffsetsMinutes;

  const PrayerSettings({
    this.calculationMethod = CalculationMethod.mwl,
    this.madhab = Madhab.shafi,
    this.notifications = const {
      PrayerName.fajr: PrayerNotificationSetting(),
      PrayerName.dhuhr: PrayerNotificationSetting(),
      PrayerName.asr: PrayerNotificationSetting(),
      PrayerName.maghrib: PrayerNotificationSetting(),
      PrayerName.isha: PrayerNotificationSetting(),
    },
    this.tuneOffsetsMinutes = const {},
  });

  PrayerSettings copyWith({
    CalculationMethod? calculationMethod,
    Madhab? madhab,
    Map<PrayerName, PrayerNotificationSetting>? notifications,
    Map<PrayerName, int>? tuneOffsetsMinutes,
  }) =>
      PrayerSettings(
        calculationMethod: calculationMethod ?? this.calculationMethod,
        madhab: madhab ?? this.madhab,
        notifications: notifications ?? this.notifications,
        tuneOffsetsMinutes: tuneOffsetsMinutes ?? this.tuneOffsetsMinutes,
      );

  @override
  List<Object?> get props => [calculationMethod, madhab, notifications, tuneOffsetsMinutes];
}
