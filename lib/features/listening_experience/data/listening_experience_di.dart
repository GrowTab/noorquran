import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/listening_settings_repository.dart';
import '../domain/usecases/get_listening_settings.dart';
import '../domain/usecases/save_listening_settings.dart';
import 'datasources/listening_settings_local_datasource.dart';
import 'datasources/translation_speech_datasource.dart';
import 'repositories/listening_settings_repository_impl.dart';

final listeningSettingsLocalDataSourceProvider = Provider<ListeningSettingsLocalDataSource>((ref) {
  return ListeningSettingsLocalDataSourceImpl(ref.watch(settingsBoxProvider));
});

final listeningSettingsRepositoryProvider = Provider<ListeningSettingsRepository>((ref) {
  return ListeningSettingsRepositoryImpl(ref.watch(listeningSettingsLocalDataSourceProvider));
});

final getListeningSettingsProvider =
    Provider((ref) => GetListeningSettings(ref.watch(listeningSettingsRepositoryProvider)));
final saveListeningSettingsProvider =
    Provider((ref) => SaveListeningSettings(ref.watch(listeningSettingsRepositoryProvider)));

/// Single shared TTS engine for spoken translations, kept alive for the app
/// session so voice/language selection doesn't reset between Ayahs.
final translationSpeechDataSourceProvider = Provider<TranslationSpeechDataSource>((ref) {
  final dataSource = TranslationSpeechDataSource();
  ref.onDispose(dataSource.stop);
  return dataSource;
});
