import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../../audio/presentation/providers/audio_player_controller.dart';
import '../domain/repositories/listening_settings_repository.dart';
import '../domain/services/translation_playback_source.dart';
import '../domain/usecases/get_listening_settings.dart';
import '../domain/usecases/save_listening_settings.dart';
import 'datasources/listening_settings_local_datasource.dart';
import 'datasources/translation_audio_cache_datasource.dart';
import 'datasources/translation_speech_datasource.dart';
import 'repositories/listening_settings_repository_impl.dart';
import 'services/human_translation_audio_source.dart';
import 'services/translation_playback_service.dart';
import 'services/tts_translation_audio_source.dart';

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

final translationSpeechDataSourceProvider = Provider<TranslationSpeechDataSource>((ref) {
  final dataSource = TranslationSpeechDataSource();
  ref.onDispose(dataSource.stop);
  return dataSource;
});

final translationAudioCacheDataSourceProvider = Provider<TranslationAudioCacheDataSource>((ref) {
  return TranslationAudioCacheDataSource(ref.watch(dioProvider));
});

final humanTranslationAudioSourceProvider = Provider<TranslationPlaybackSource>((ref) {
  return HumanTranslationAudioSource(
    ref.watch(translationAudioCacheDataSourceProvider),
    ref.watch(audioPlayerControllerProvider.notifier),
  );
});

final ttsTranslationAudioSourceProvider = Provider<TranslationPlaybackSource>((ref) {
  return TtsTranslationAudioSource(ref.watch(translationSpeechDataSourceProvider));
});

final translationPlaybackServiceProvider = Provider<TranslationPlaybackService>((ref) {
  return TranslationPlaybackService([
    ref.watch(humanTranslationAudioSourceProvider),
    ref.watch(ttsTranslationAudioSourceProvider),
  ]);
});
