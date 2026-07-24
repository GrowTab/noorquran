import 'package:flutter_tts/flutter_tts.dart';

/// Speaks Ayah translations for Translation-driven [ListeningMode]s, using
/// the device's on-board TTS voice for the selected language. This is the
/// "translation audio" source: it needs no network call and no per-Ayah
/// audio file, unlike Arabic recitation which streams from the reciter CDN.
class TranslationSpeechDataSource {
  final FlutterTts _tts;
  String? _lastLanguageCode;

  TranslationSpeechDataSource({FlutterTts? tts}) : _tts = tts ?? FlutterTts() {
    _tts.awaitSpeakCompletion(true);
  }

  Future<void> speak(String text, {required String languageCode}) async {
    if (text.isEmpty) return;
    if (_lastLanguageCode != languageCode) {
      await _tts.setLanguage(languageCode);
      _lastLanguageCode = languageCode;
    }
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
