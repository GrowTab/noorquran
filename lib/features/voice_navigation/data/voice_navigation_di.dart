import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../../../core/services/microphone_permission_service.dart';
import '../domain/repositories/voice_navigation_repository.dart';
import '../domain/usecases/parse_voice_command.dart';
import '../domain/usecases/resolve_page_to_location.dart';
import 'datasources/speech_recognition_datasource.dart';
import 'datasources/tts_datasource.dart';
import 'datasources/voice_command_local_datasource.dart';
import 'repositories/voice_navigation_repository_impl.dart';

final microphonePermissionServiceProvider = Provider((ref) => const MicrophonePermissionService());

final speechRecognitionDataSourceProvider = Provider<SpeechRecognitionDataSource>((ref) {
  return SpeechRecognitionDataSourceImpl();
});

final ttsDataSourceProvider = Provider<TtsDataSource>((ref) => TtsDataSourceImpl());

final voiceCommandLocalDataSourceProvider = Provider<VoiceCommandLocalDataSource>((ref) {
  return VoiceCommandLocalDataSourceImpl(historyBox: ref.watch(voiceCommandsBoxProvider));
});

final voiceNavigationRepositoryProvider = Provider<VoiceNavigationRepository>((ref) {
  return VoiceNavigationRepositoryImpl(
    speechDataSource: ref.watch(speechRecognitionDataSourceProvider),
    ttsDataSource: ref.watch(ttsDataSourceProvider),
    permissionService: ref.watch(microphonePermissionServiceProvider),
  );
});

final parseVoiceCommandProvider = Provider((ref) => const ParseVoiceCommand());
final resolvePageToLocationProvider = Provider((ref) => const ResolvePageToLocation());
