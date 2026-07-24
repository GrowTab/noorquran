import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/speech_recognition_update.dart';
import '../entities/voice_locale.dart';
import '../entities/voice_recognition_state.dart';

abstract class VoiceNavigationRepository {

  Stream<SpeechRecognitionUpdate> get recognitionUpdates;

  Stream<VoiceErrorReason> get recognitionErrors;

  Future<bool> hasMicrophonePermission();

  Future<Either<Failure, Unit>> requestMicrophonePermission();

  Future<Either<Failure, Unit>> startListening({required VoiceLocale locale, bool continuous = false});

  Future<void> stopListening();

  Future<void> cancelListening();

  Future<void> speak(String text, {required VoiceLocale locale});

  Future<void> stopSpeaking();
}
