import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/audio/domain/entities/audio_track.dart';
import 'package:noor_quran/features/listening_experience/data/services/translation_playback_service.dart';
import 'package:noor_quran/features/listening_experience/domain/services/translation_playback_source.dart';

class _FakeSource implements TranslationPlaybackSource {
  final String name;
  final bool Function(String language) supportsLanguage;
  final bool throwsOnPlay;
  final List<String> calls;

  _FakeSource(
    this.name,
    this.calls, {
    this.supportsLanguage = _alwaysTrue,
    this.throwsOnPlay = false,
  });

  static bool _alwaysTrue(String language) => true;

  @override
  bool supports(String language) => supportsLanguage(language);

  @override
  Future<void> play({
    required AudioTrack track,
    required String language,
    required Future<String> Function() textProvider,
  }) async {
    calls.add(name);
    if (throwsOnPlay) throw StateError('$name failed to play');
  }

  @override
  Future<void> stop() async => calls.add('$name.stop');
}

void main() {
  AudioTrack buildTrack() => const AudioTrack(
        globalAyahNumber: 1,
        surahNumber: 1,
        surahNameEnglish: 'Al-Faatiha',
        surahNameArabic: 'الفاتحة',
        ayahNumberInSurah: 1,
        audioUrl: 'https://example.com/1.mp3',
      );

  test('uses the first source that supports the language', () async {
    final calls = <String>[];
    final human = _FakeSource('human', calls);
    final tts = _FakeSource('tts', calls);
    final service = TranslationPlaybackService([human, tts]);

    await service.play(track: buildTrack(), language: 'English', textProvider: () async => 'text');

    expect(calls, ['human']);
  });

  test('skips unsupported sources and falls through to the next one', () async {
    final calls = <String>[];
    final human = _FakeSource('human', calls, supportsLanguage: (l) => l == 'English');
    final tts = _FakeSource('tts', calls);
    final service = TranslationPlaybackService([human, tts]);

    await service.play(track: buildTrack(), language: 'Arabic', textProvider: () async => 'text');

    expect(calls, ['tts']);
  });

  test('falls through to the next source when the preferred one fails', () async {
    final calls = <String>[];
    final human = _FakeSource('human', calls, throwsOnPlay: true);
    final tts = _FakeSource('tts', calls);
    final service = TranslationPlaybackService([human, tts]);

    await service.play(track: buildTrack(), language: 'English', textProvider: () async => 'text');

    expect(calls, ['human', 'tts']);
  });

  test('silently gives up (skips this ayah only) when every source fails', () async {
    final calls = <String>[];
    final human = _FakeSource('human', calls, throwsOnPlay: true);
    final tts = _FakeSource('tts', calls, throwsOnPlay: true);
    final service = TranslationPlaybackService([human, tts]);

    await expectLater(
      service.play(track: buildTrack(), language: 'English', textProvider: () async => 'text'),
      completes,
    );
    expect(calls, ['human', 'tts']);
  });

  test('stop() stops every source', () async {
    final calls = <String>[];
    final human = _FakeSource('human', calls);
    final tts = _FakeSource('tts', calls);
    final service = TranslationPlaybackService([human, tts]);

    await service.stop();

    expect(calls, ['human.stop', 'tts.stop']);
  });
}
