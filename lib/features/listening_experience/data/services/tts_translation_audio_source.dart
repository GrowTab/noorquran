import '../../../audio/domain/entities/audio_track.dart';
import '../../../translations/domain/entities/translation_edition.dart' show ttsLanguageCodeFor;
import '../../domain/services/translation_playback_source.dart';
import '../datasources/translation_speech_datasource.dart';

/// Fallback source for languages without a recorded human narrator — wraps
/// the existing on-device TTS engine unchanged.
class TtsTranslationAudioSource implements TranslationPlaybackSource {
  final TranslationSpeechDataSource _tts;

  TtsTranslationAudioSource(this._tts);

  @override
  bool supports(String language) => true;

  @override
  Future<void> play({
    required AudioTrack track,
    required String language,
    required Future<String> Function() textProvider,
  }) async {
    final text = await textProvider();
    if (text.isEmpty) return;
    await _tts.speak(text, languageCode: ttsLanguageCodeFor(language));
  }

  @override
  Future<void> stop() => _tts.stop();
}
