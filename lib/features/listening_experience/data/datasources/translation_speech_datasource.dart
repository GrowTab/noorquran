import 'package:flutter_tts/flutter_tts.dart';

import '../../domain/entities/tts_narrator.dart';

/// Speaks translation text aloud, defaulting to the best available male
/// voice for each language. The resolved voice is cached per language code
/// so the TTS engine is only reconfigured when the language actually
/// changes, never re-initialized per verse.
class TranslationSpeechDataSource {
  final FlutterTts _tts;
  String? _preparedLanguageCode;
  final Map<String, Map<String, String>?> _resolvedVoiceCache = {};

  TranslationSpeechDataSource({FlutterTts? tts}) : _tts = tts ?? FlutterTts() {
    _tts.awaitSpeakCompletion(true);
  }

  Future<void> speak(String text, {required String languageCode}) async {
    if (text.isEmpty) return;
    if (_preparedLanguageCode != languageCode) {
      await _prepareLanguage(languageCode);
      _preparedLanguageCode = languageCode;
    }
    await _tts.speak(text);
  }

  Future<void> _prepareLanguage(String languageCode) async {
    await _tts.setLanguage(languageCode);
    final voice = await _resolveBestMaleVoice(languageCode);
    if (voice != null) {
      try {
        await _tts.setVoice(voice);
      } catch (_) {
        // Device rejected the voice map (e.g. malformed entry) — the
        // language-level setLanguage above still applies, so continue.
      }
    }
  }

  Future<Map<String, String>?> _resolveBestMaleVoice(String languageCode) async {
    final key = languageCode.toLowerCase();
    if (_resolvedVoiceCache.containsKey(key)) return _resolvedVoiceCache[key];

    final voice = await _pickBestMaleVoice(key);
    _resolvedVoiceCache[key] = voice;
    return voice;
  }

  Future<Map<String, String>?> _pickBestMaleVoice(String languageKey) async {
    final available = await _availableVoicesFor(languageKey);
    if (available.isEmpty) return null;

    final curated = kCuratedMaleNarrators[languageKey.split('-').first] ?? const [];
    for (final narrator in curated) {
      final match = available
          .where((v) => (v['name'] ?? '').toLowerCase() == narrator.voiceName.toLowerCase())
          .firstOrNull;
      if (match != null) return match;
    }

    final explicitMale = available.where((v) {
      final name = (v['name'] ?? '').toLowerCase();
      return name.contains('male') && !name.contains('female');
    }).firstOrNull;
    if (explicitMale != null) return explicitMale;

    final nonFemale = available.where((v) {
      final name = (v['name'] ?? '').toLowerCase();
      return !kFemaleVoiceNameHints.any((hint) => name.contains(hint));
    }).firstOrNull;
    return nonFemale ?? available.first;
  }

  Future<List<Map<String, String>>> _availableVoicesFor(String languageKey) async {
    try {
      final dynamic raw = await _tts.getVoices;
      if (raw is! List) return [];
      // Match on the language subtag only (e.g. "en", "ur", "ar") — devices
      // report locale in inconsistent formats ("en-US", "en_US", "eng-USA"),
      // and requiring a full region match here was excluding every voice on
      // some devices, silently falling back to the OS default voice (often
      // female) instead of ever finding a male one.
      final targetLang = languageKey.split('-').first.split('_').first;
      final voices = <Map<String, String>>[];
      for (final entry in raw) {
        if (entry is! Map) continue;
        final map = entry.map((key, value) => MapEntry(key.toString(), value?.toString() ?? ''));
        final locale = (map['locale'] ?? '').toLowerCase().replaceAll('_', '-');
        final localeLang = locale.split('-').first;
        if (localeLang == targetLang) voices.add(map);
      }
      return voices;
    } catch (_) {
      // Voice catalog unavailable on this device — fall back to whatever
      // setLanguage above already configured.
      return [];
    }
  }

  Future<void> stop() => _tts.stop();
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
