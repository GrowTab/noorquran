import 'package:equatable/equatable.dart';

import 'calculation_method.dart';
import 'madhab.dart';
import 'prayer_name.dart';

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

class PrayerSettings extends Equatable {
  final CalculationMethod calculationMethod;
  final Madhab madhab;
  final Map<PrayerName, PrayerNotificationSetting> notifications;
  final Map<PrayerName, int> tuneOffsetsMinutes;

  /// Master switch for playing the Azan sound with prayer notifications.
  /// When false, notifications (if enabled) fire silently regardless of
  /// each prayer's [PrayerNotificationSetting.silent] flag.
  final bool azanEnabled;

  /// Preview volume (0.0-1.0) used only for the in-app "Test Azan" playback.
  /// The actual scheduled Azan notification sound follows the device's
  /// notification/alarm volume, which apps cannot override on Android.
  final double azanVolume;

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
    this.azanEnabled = true,
    this.azanVolume = 1.0,
  });

  PrayerSettings copyWith({
    CalculationMethod? calculationMethod,
    Madhab? madhab,
    Map<PrayerName, PrayerNotificationSetting>? notifications,
    Map<PrayerName, int>? tuneOffsetsMinutes,
    bool? azanEnabled,
    double? azanVolume,
  }) =>
      PrayerSettings(
        calculationMethod: calculationMethod ?? this.calculationMethod,
        madhab: madhab ?? this.madhab,
        notifications: notifications ?? this.notifications,
        tuneOffsetsMinutes: tuneOffsetsMinutes ?? this.tuneOffsetsMinutes,
        azanEnabled: azanEnabled ?? this.azanEnabled,
        azanVolume: azanVolume ?? this.azanVolume,
      );

  @override
  List<Object?> get props =>
      [calculationMethod, madhab, notifications, tuneOffsetsMinutes, azanEnabled, azanVolume];
}
