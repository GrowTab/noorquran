import '../entities/app_settings.dart';

/// Settings are purely local (Hive) — synchronous reads/writes, no
/// network, no failure states worth modeling.
abstract class SettingsRepository {
  AppSettings getSettings();

  Future<void> saveSettings(AppSettings settings);
}
