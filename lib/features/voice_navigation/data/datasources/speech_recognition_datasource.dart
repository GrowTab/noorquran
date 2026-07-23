import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../domain/entities/speech_recognition_update.dart';
import '../../domain/entities/voice_locale.dart';
import '../../domain/entities/voice_recognition_state.dart';

/// Wraps `speech_to_text` behind a plain Stream-based API so the repository
/// (and everything above it) never touches the plugin directly. Handles
/// engine initialization once, then starts/stops listen sessions on demand.
abstract class SpeechRecognitionDataSource {
  Stream<SpeechRecognitionUpdate> get updates;
  Stream<VoiceErrorReason> get errors;

  Future<bool> initialize();

  /// [continuous] keeps the underlying engine listening (via a long
  /// `listenFor`) instead of stopping after the first pause, approximating
  /// "continuous listening" — `speech_to_text` itself always stops after a
  /// final result, so true multi-utterance continuity is achieved by the
  /// repository/controller restarting the session on each final result.
  Future<void> listen({required VoiceLocale locale, bool continuous = false});

  Future<void> stop();

  Future<void> cancel();
}

class SpeechRecognitionDataSourceImpl implements SpeechRecognitionDataSource {
  final stt.SpeechToText _speech;
  final _updatesController = StreamController<SpeechRecognitionUpdate>.broadcast();
  final _errorsController = StreamController<VoiceErrorReason>.broadcast();
  bool _initialized = false;

  SpeechRecognitionDataSourceImpl({stt.SpeechToText? speechToText}) : _speech = speechToText ?? stt.SpeechToText();

  @override
  Stream<SpeechRecognitionUpdate> get updates => _updatesController.stream;

  @override
  Stream<VoiceErrorReason> get errors => _errorsController.stream;

  @override
  Future<bool> initialize() async {
    if (_initialized) return true;
    _initialized = await _speech.initialize(
      onError: (error) => _errorsController.add(_mapError(error.errorMsg)),
      onStatus: (_) {},
    );
    return _initialized;
  }

  @override
  Future<void> listen({required VoiceLocale locale, bool continuous = false}) async {
    if (!_initialized && !await initialize()) {
      _errorsController.add(VoiceErrorReason.microphoneUnavailable);
      return;
    }

    await _speech.listen(
      onResult: (result) {
        _updatesController.add(
          SpeechRecognitionUpdate(
            text: result.recognizedWords,
            confidence: result.confidence < 0 ? 0.8 : result.confidence,
            isFinal: result.finalResult,
          ),
        );
      },
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.confirmation,
        localeId: locale.speechLocaleId,
        pauseFor: const Duration(seconds: 3),
        listenFor: continuous ? const Duration(minutes: 5) : const Duration(seconds: 15),
      ),
    );
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();

  VoiceErrorReason _mapError(String errorMsg) {
    if (errorMsg.contains('permission')) return VoiceErrorReason.permissionDenied;
    if (errorMsg.contains('network')) return VoiceErrorReason.networkUnavailable;
    if (errorMsg.contains('timeout') || errorMsg.contains('no_match')) return VoiceErrorReason.recognitionTimeout;
    return VoiceErrorReason.microphoneUnavailable;
  }
}
