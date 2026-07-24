import '../entities/listening_settings.dart';
import '../repositories/listening_settings_repository.dart';

class SaveListeningSettings {
  final ListeningSettingsRepository _repository;

  const SaveListeningSettings(this._repository);

  Future<void> call(ListeningSettings settings) => _repository.saveSettings(settings);
}
