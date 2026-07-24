import 'package:hive/hive.dart';

import '../models/listening_settings_model.dart';

abstract class ListeningSettingsLocalDataSource {
  ListeningSettingsModel getSettings();
  Future<void> saveSettings(ListeningSettingsModel settings);
}

class ListeningSettingsLocalDataSourceImpl implements ListeningSettingsLocalDataSource {
  static const String _key = 'listening_settings';

  final Box settingsBox;

  const ListeningSettingsLocalDataSourceImpl(this.settingsBox);

  @override
  ListeningSettingsModel getSettings() {
    final raw = settingsBox.get(_key) as Map<dynamic, dynamic>?;
    if (raw == null) return const ListeningSettingsModel();
    return ListeningSettingsModel.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> saveSettings(ListeningSettingsModel settings) async {
    await settingsBox.put(_key, settings.toJson());
  }
}
