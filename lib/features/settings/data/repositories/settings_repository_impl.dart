import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';
import '../models/app_settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;

  const SettingsRepositoryImpl(this.localDataSource);

  @override
  AppSettings getSettings() => localDataSource.getSettings();

  @override
  Future<void> saveSettings(AppSettings settings) =>
      localDataSource.saveSettings(AppSettingsModel.fromEntity(settings));
}
