import '../../domain/entities/listening_settings.dart';
import '../../domain/repositories/listening_settings_repository.dart';
import '../datasources/listening_settings_local_datasource.dart';
import '../models/listening_settings_model.dart';

class ListeningSettingsRepositoryImpl implements ListeningSettingsRepository {
  final ListeningSettingsLocalDataSource _localDataSource;

  const ListeningSettingsRepositoryImpl(this._localDataSource);

  @override
  ListeningSettings getSettings() => _localDataSource.getSettings();

  @override
  Future<void> saveSettings(ListeningSettings settings) =>
      _localDataSource.saveSettings(ListeningSettingsModel.fromEntity(settings));
}
