import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class SaveAppSettings {
  final SettingsRepository repository;

  const SaveAppSettings(this.repository);

  Future<void> call(AppSettings settings) => repository.saveSettings(settings);
}
