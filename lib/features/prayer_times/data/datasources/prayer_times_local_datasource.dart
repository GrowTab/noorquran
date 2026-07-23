import 'package:hive/hive.dart';

import '../../domain/entities/calculation_method.dart';
import '../../domain/entities/madhab.dart';
import '../../domain/entities/prayer_name.dart';
import '../../domain/entities/prayer_settings.dart';
import '../models/prayer_location_model.dart';
import '../models/prayer_settings_model.dart';
import '../models/prayer_timings_model.dart';

/// Hive-backed cache for today's timings, the current month's calendar,
/// and the user's Prayer Times settings/location — mirrors the Settings
/// feature's single-box-per-concern pattern.
abstract class PrayerTimesLocalDataSource {
  PrayerTimingsModel? getCachedTimings(String dateKey);
  Future<void> cacheTimings(String dateKey, PrayerTimingsModel timings);

  List<PrayerTimingsModel>? getCachedMonth(String monthKey);
  Future<void> cacheMonth(String monthKey, List<PrayerTimingsModel> timings);

  PrayerSettingsModel getSettings();
  Future<void> saveSettings(PrayerSettingsModel settings);

  PrayerLocationModel? getLocation();
  Future<void> saveLocation(PrayerLocationModel location);
}

class PrayerTimesLocalDataSourceImpl implements PrayerTimesLocalDataSource {
  static const String _settingsKey = 'prayer_settings';
  static const String _locationKey = 'prayer_location';

  final Box timingsBox;
  final Box monthlyBox;
  final Box settingsBox;
  final Box locationBox;

  const PrayerTimesLocalDataSourceImpl({
    required this.timingsBox,
    required this.monthlyBox,
    required this.settingsBox,
    required this.locationBox,
  });

  @override
  PrayerTimingsModel? getCachedTimings(String dateKey) {
    final raw = timingsBox.get(dateKey) as Map?;
    if (raw == null) return null;
    return PrayerTimingsModel.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> cacheTimings(String dateKey, PrayerTimingsModel timings) async {
    await timingsBox.put(dateKey, timings.toJson());
  }

  @override
  List<PrayerTimingsModel>? getCachedMonth(String monthKey) {
    final raw = monthlyBox.get(monthKey) as List<dynamic>?;
    if (raw == null) return null;
    return raw.map((e) => PrayerTimingsModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<void> cacheMonth(String monthKey, List<PrayerTimingsModel> timings) async {
    await monthlyBox.put(monthKey, timings.map((t) => t.toJson()).toList());
  }

  @override
  PrayerSettingsModel getSettings() {
    final raw = settingsBox.get(_settingsKey) as Map?;
    if (raw == null) {
      return const PrayerSettingsModel(
        calculationMethod: _defaultMethod,
        madhab: _defaultMadhab,
        notifications: _defaultNotifications,
        tuneOffsetsMinutes: {},
      );
    }
    return PrayerSettingsModel.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> saveSettings(PrayerSettingsModel settings) async {
    await settingsBox.put(_settingsKey, settings.toJson());
  }

  @override
  PrayerLocationModel? getLocation() {
    final raw = locationBox.get(_locationKey) as Map?;
    if (raw == null) return null;
    return PrayerLocationModel.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> saveLocation(PrayerLocationModel location) async {
    await locationBox.put(_locationKey, location.toJson());
  }
}

// Defaults kept local to avoid importing domain enums' defaults twice.
const _defaultMethod = CalculationMethod.mwl;
const _defaultMadhab = Madhab.shafi;
const _defaultNotifications = <PrayerName, PrayerNotificationSetting>{
  PrayerName.fajr: PrayerNotificationSetting(),
  PrayerName.dhuhr: PrayerNotificationSetting(),
  PrayerName.asr: PrayerNotificationSetting(),
  PrayerName.maghrib: PrayerNotificationSetting(),
  PrayerName.isha: PrayerNotificationSetting(),
};
