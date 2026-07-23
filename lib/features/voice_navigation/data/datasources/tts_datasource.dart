import 'package:flutter_tts/flutter_tts.dart';

import '../../domain/entities/voice_locale.dart';

abstract class TtsDataSource {
  Future<void> speak(String text, {required VoiceLocale locale});
  Future<void> stop();
}

class TtsDataSourceImpl implements TtsDataSource {
  final FlutterTts _tts;
  VoiceLocale? _lastLanguage;

  TtsDataSourceImpl({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  @override
  Future<void> speak(String text, {required VoiceLocale locale}) async {
    if (text.isEmpty) return;
    if (_lastLanguage != locale) {
      await _tts.setLanguage(locale.ttsLanguageCode);
      _lastLanguage = locale;
    }
    await _tts.speak(text);
  }

  @override
  Future<void> stop() => _tts.stop();
}
