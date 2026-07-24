import '../entities/listening_settings.dart';
import '../repositories/listening_settings_repository.dart';

class GetListeningSettings {
  final ListeningSettingsRepository _repository;

  const GetListeningSettings(this._repository);

  ListeningSettings call() => _repository.getSettings();
}
