import 'package:hive/hive.dart';

import '../models/app_settings_model.dart';

abstract class SettingsLocalDataSource {
  AppSettingsModel getSettings();
  Future<void> saveSettings(AppSettingsModel settings);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  static const String _key = 'app_settings';

  final Box settingsBox;

  const SettingsLocalDataSourceImpl(this.settingsBox);

  @override
  AppSettingsModel getSettings() {
    final raw = settingsBox.get(_key) as Map<dynamic, dynamic>?;
    if (raw == null) return const AppSettingsModel();
    return AppSettingsModel.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> saveSettings(AppSettingsModel settings) async {
    await settingsBox.put(_key, settings.toJson());
  }
}
