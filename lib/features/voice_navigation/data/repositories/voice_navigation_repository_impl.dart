import 'package:dartz/dartz.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/services/microphone_permission_service.dart';
import '../../domain/entities/speech_recognition_update.dart';
import '../../domain/entities/voice_locale.dart';
import '../../domain/entities/voice_recognition_state.dart';
import '../../domain/repositories/voice_navigation_repository.dart';
import '../datasources/speech_recognition_datasource.dart';
import '../datasources/tts_datasource.dart';

class VoiceNavigationRepositoryImpl implements VoiceNavigationRepository {
  final SpeechRecognitionDataSource speechDataSource;
  final TtsDataSource ttsDataSource;
  final MicrophonePermissionService permissionService;

  const VoiceNavigationRepositoryImpl({
    required this.speechDataSource,
    required this.ttsDataSource,
    required this.permissionService,
  });

  @override
  Stream<SpeechRecognitionUpdate> get recognitionUpdates => speechDataSource.updates;

  @override
  Stream<VoiceErrorReason> get recognitionErrors => speechDataSource.errors;

  @override
  Future<bool> hasMicrophonePermission() async => (await permissionService.checkPermission()).isGranted;

  @override
  Future<Either<Failure, Unit>> requestMicrophonePermission() async {
    final granted = await permissionService.ensurePermission();
    return granted ? const Right(unit) : const Left(MicrophonePermissionFailure());
  }

  @override
  Future<Either<Failure, Unit>> startListening({required VoiceLocale locale, bool continuous = false}) async {
    if (!await permissionService.ensurePermission()) {
      return const Left(MicrophonePermissionFailure());
    }

    final available = await speechDataSource.initialize();
    if (!available) {
      return const Left(SpeechRecognitionUnavailableFailure());
    }

    await speechDataSource.listen(locale: locale, continuous: continuous);
    return const Right(unit);
  }

  @override
  Future<void> stopListening() => speechDataSource.stop();

  @override
  Future<void> cancelListening() => speechDataSource.cancel();

  @override
  Future<void> speak(String text, {required VoiceLocale locale}) => ttsDataSource.speak(text, locale: locale);

  @override
  Future<void> stopSpeaking() => ttsDataSource.stop();
}
