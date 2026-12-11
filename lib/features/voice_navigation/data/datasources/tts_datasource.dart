import '../../../listening_experience/data/datasources/translation_speech_datasource.dart';
import '../../domain/entities/voice_locale.dart';

abstract class TtsDataSource {
  Future<void> speak(String text, {required VoiceLocale locale});
  Future<void> stop();
}

/// Spoken feedback for voice commands. Uses the same male-voice selection as
/// the rest of the app's text to speech instead of the phone's default voice.
class TtsDataSourceImpl implements TtsDataSource {
  final TranslationSpeechDataSource _speech;

  TtsDataSourceImpl({TranslationSpeechDataSource? speech}) : _speech = speech ?? TranslationSpeechDataSource();

  @override
  Future<void> speak(String text, {required VoiceLocale locale}) async {
    if (text.isEmpty) return;
    await _speech.speak(text, languageCode: locale.ttsLanguageCode);
  }

  @override
  Future<void> stop() => _speech.stop();
}
