import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/usecases/get_app_settings.dart';
import '../domain/usecases/save_app_settings.dart';
import 'datasources/settings_local_datasource.dart';
import 'repositories/settings_repository_impl.dart';

final settingsLocalDataSourceProvider = Provider<SettingsLocalDataSource>((ref) {
  return SettingsLocalDataSourceImpl(ref.watch(settingsBoxProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(ref.watch(settingsLocalDataSourceProvider));
});

final getAppSettingsProvider = Provider((ref) => GetAppSettings(ref.watch(settingsRepositoryProvider)));
final saveAppSettingsProvider = Provider((ref) => SaveAppSettings(ref.watch(settingsRepositoryProvider)));
