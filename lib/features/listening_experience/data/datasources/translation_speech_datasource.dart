import 'package:flutter_tts/flutter_tts.dart';

import '../../domain/entities/tts_narrator.dart';

class TranslationSpeechDataSource {
  final FlutterTts _tts;
  String? _lastLanguageCode;
  String? _lastVoiceId;
  Map<String, String>? _preferredVoice;

  TranslationSpeechDataSource({FlutterTts? tts}) : _tts = tts ?? FlutterTts() {
    _tts.awaitSpeakCompletion(true);
  }

  void setPreferredVoiceSelection(Map<String, String>? voice) {
    _preferredVoice = voice;
  }

  Future<List<Map<String, String>>> availableVoicesFor(String languageCode) async {
    final dynamic raw = await _tts.getVoices;
    if (raw is! List) return [];
    final prefix = languageCode.toLowerCase();
    final voices = <Map<String, String>>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final map = entry.map((key, value) => MapEntry(key.toString(), value?.toString() ?? ''));
      final locale = (map['locale'] ?? '').toLowerCase();
      if (locale.startsWith(prefix)) voices.add(map);
    }
    return voices;
  }

  Future<void> setPreferredVoice(Map<String, String> voice) => _tts.setVoice(voice);

  Future<void> speak(String text, {required String languageCode, String? preferredVoiceId}) async {
    if (text.isEmpty) return;
    if (_lastLanguageCode != languageCode || _lastVoiceId != preferredVoiceId) {
      if (_lastLanguageCode != languageCode) {
        await _tts.setLanguage(languageCode);
      }
      await _applyBestVoice(languageCode, preferredVoiceId);
      _lastLanguageCode = languageCode;
      _lastVoiceId = preferredVoiceId;
    }
    await _tts.speak(text);
  }

  Future<void> _applyBestVoice(String languageCode, String? preferredVoiceId) async {
    final available = await availableVoicesFor(languageCode);
    if (available.isEmpty) return;

    final explicit = preferredVoiceId != null
        ? available.where((v) => v['name'] == preferredVoiceId).firstOrNull
        : _preferredVoice != null && available.any((v) => v['name'] == _preferredVoice!['name'])
            ? _preferredVoice
            : null;
    if (explicit != null) {
      await setPreferredVoice(explicit);
      return;
    }

    final curated = kCuratedMaleNarrators[languageCode.toLowerCase()] ?? const [];
    for (final narrator in curated) {
      final match = available.where((v) => v['name'] == narrator.voiceName).firstOrNull;
      if (match != null) {
        await setPreferredVoice(match);
        return;
      }
    }

    final nonFemale = available.where((v) {
      final name = (v['name'] ?? '').toLowerCase();
      return !kFemaleVoiceNameHints.any((hint) => name.contains(hint));
    }).firstOrNull;
    if (nonFemale != null) {
      await setPreferredVoice(nonFemale);
    }
  }

  Future<void> stop() => _tts.stop();
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
