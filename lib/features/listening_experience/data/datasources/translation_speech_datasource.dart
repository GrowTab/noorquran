import 'package:flutter_tts/flutter_tts.dart';

import '../../domain/entities/tts_narrator.dart';

/// Speaks Ayah translations for Translation-driven [ListeningMode]s, using
/// the device's on-board TTS voice for the selected language. This is the
/// "translation audio" source: it needs no network call and no per-Ayah
/// audio file, unlike Arabic recitation which streams from the reciter CDN.
///
/// Voice selection is best-effort: `flutter_tts`'s `getVoices()` payload
/// varies by platform and doesn't always expose a gender field, so
/// [speak] prefers (in order) an explicitly selected voice, a curated
/// known-male voice for the language, any device voice whose name doesn't
/// match a common female-voice hint, and only then the OS default.
class TranslationSpeechDataSource {
  final FlutterTts _tts;
  String? _lastLanguageCode;
  String? _lastVoiceId;
  Map<String, String>? _preferredVoice;

  TranslationSpeechDataSource({FlutterTts? tts}) : _tts = tts ?? FlutterTts() {
    _tts.awaitSpeakCompletion(true);
  }

  /// Sets the voice the next [speak] call should try to use for its
  /// language. Pass `null` to clear an explicit selection and fall back to
  /// the curated/heuristic resolution in [speak].
  void setPreferredVoiceSelection(Map<String, String>? voice) {
    _preferredVoice = voice;
  }

  /// Returns the device's available voices whose locale matches
  /// [languageCode] (e.g. `en` matches `en-US`, `en-GB`, ...), each as the
  /// raw `Map<String, String>` shape `flutter_tts` reports.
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

  /// Applies [voice] (a `Map<String, String>` in the shape returned by
  /// [availableVoicesFor]) as the active TTS voice.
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

  /// Best-effort voice resolution for [languageCode], tried in order:
  /// 1. The explicitly selected voice ([preferredVoiceId] or one set via
  ///    [setPreferredVoiceSelection]), if it's actually available.
  /// 2. A curated known-male voice ([kCuratedMaleNarrators]) available on
  ///    this device for the language.
  /// 3. Any device voice for the language whose name doesn't match a
  ///    common female-voice hint ([kFemaleVoiceNameHints]).
  /// 4. The OS default (no-op — whatever `setLanguage` already selected).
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
