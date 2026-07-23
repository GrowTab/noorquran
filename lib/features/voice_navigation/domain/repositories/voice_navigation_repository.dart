import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/speech_recognition_update.dart';
import '../entities/voice_locale.dart';
import '../entities/voice_recognition_state.dart';

abstract class VoiceNavigationRepository {
  /// Emits partial and final recognition results for the current listening
  /// session. A new stream begins each time [startListening] is called.
  Stream<SpeechRecognitionUpdate> get recognitionUpdates;

  /// Emitted when the underlying speech engine reports an error (timeout,
  /// no match, audio error) while a session is active.
  Stream<VoiceErrorReason> get recognitionErrors;

  Future<bool> hasMicrophonePermission();

  Future<Either<Failure, Unit>> requestMicrophonePermission();

  /// Starts listening in [locale]. If [continuous] is true, the session
  /// keeps re-listening after each final result until [stopListening] is
  /// called; otherwise it stops automatically after one final result or
  /// after a period of silence (push-to-talk behavior).
  Future<Either<Failure, Unit>> startListening({required VoiceLocale locale, bool continuous = false});

  Future<void> stopListening();

  Future<void> cancelListening();

  Future<void> speak(String text, {required VoiceLocale locale});

  Future<void> stopSpeaking();
}
