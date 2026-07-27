import '../../domain/entities/calculation_method.dart';
import '../../domain/entities/madhab.dart';
import '../../domain/entities/prayer_name.dart';
import '../../domain/entities/prayer_settings.dart';

class PrayerSettingsModel extends PrayerSettings {
  const PrayerSettingsModel({
    required super.calculationMethod,
    required super.madhab,
    required super.notifications,
    required super.tuneOffsetsMinutes,
    super.azanEnabled,
    super.azanVolume,
  });

  factory PrayerSettingsModel.fromEntity(PrayerSettings settings) => PrayerSettingsModel(
        calculationMethod: settings.calculationMethod,
        madhab: settings.madhab,
        notifications: settings.notifications,
        tuneOffsetsMinutes: settings.tuneOffsetsMinutes,
        azanEnabled: settings.azanEnabled,
        azanVolume: settings.azanVolume,
      );

  factory PrayerSettingsModel.fromJson(Map<String, dynamic> json) {
    final notificationsJson = Map<String, dynamic>.from(json['notifications'] as Map? ?? {});
    final tuneJson = Map<String, dynamic>.from(json['tuneOffsetsMinutes'] as Map? ?? {});

    return PrayerSettingsModel(
      calculationMethod: CalculationMethod.fromApiValue(json['calculationMethod'] as int? ?? 3),
      madhab: Madhab.fromApiValue(json['madhab'] as int? ?? 0),
      notifications: {
        for (final name in PrayerName.values.where((n) => n.isObligatory))
          name: notificationsJson.containsKey(name.name)
              ? PrayerNotificationSetting(
                  enabled: (notificationsJson[name.name] as Map)['enabled'] as bool? ?? true,
                  offsetMinutes: (notificationsJson[name.name] as Map)['offsetMinutes'] as int? ?? 0,
                  silent: (notificationsJson[name.name] as Map)['silent'] as bool? ?? false,
                )
              : const PrayerNotificationSetting(),
      },
      tuneOffsetsMinutes: {
        for (final entry in tuneJson.entries) PrayerName.values.byName(entry.key): entry.value as int,
      },
      azanEnabled: json['azanEnabled'] as bool? ?? true,
      azanVolume: (json['azanVolume'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'calculationMethod': calculationMethod.apiValue,
        'madhab': madhab.apiValue,
        'notifications': {
          for (final entry in notifications.entries)
            entry.key.name: {
              'enabled': entry.value.enabled,
              'offsetMinutes': entry.value.offsetMinutes,
              'silent': entry.value.silent,
            },
        },
        'tuneOffsetsMinutes': {for (final entry in tuneOffsetsMinutes.entries) entry.key.name: entry.value},
        'azanEnabled': azanEnabled,
        'azanVolume': azanVolume,
      };
}
