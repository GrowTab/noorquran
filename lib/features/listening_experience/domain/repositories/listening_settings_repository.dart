import '../entities/listening_settings.dart';

abstract class ListeningSettingsRepository {
  ListeningSettings getSettings();
  Future<void> saveSettings(ListeningSettings settings);
}
