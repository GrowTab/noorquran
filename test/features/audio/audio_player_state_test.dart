import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:noor_quran/features/audio/domain/entities/audio_track.dart';
import 'package:noor_quran/features/audio/domain/entities/repeat_mode.dart';
import 'package:noor_quran/features/audio/presentation/providers/audio_player_state.dart';

void main() {
  const tTrack1 = AudioTrack(
    globalAyahNumber: 1,
    surahNumber: 1,
    surahNameEnglish: 'Al-Faatiha',
    surahNameArabic: 'الفاتحة',
    ayahNumberInSurah: 1,
    audioUrl: 'https://example.com/1.mp3',
  );
  const tTrack2 = AudioTrack(
    globalAyahNumber: 2,
    surahNumber: 1,
    surahNameEnglish: 'Al-Faatiha',
    surahNameArabic: 'الفاتحة',
    ayahNumberInSurah: 2,
    audioUrl: 'https://example.com/2.mp3',
  );

  test('currentTrack is null for an empty queue', () {
    const state = AudioPlayerState();
    expect(state.currentTrack, isNull);
    expect(state.hasQueue, isFalse);
  });

  test('currentTrack reflects currentIndex within the queue', () {
    const state = AudioPlayerState(queue: [tTrack1, tTrack2], currentIndex: 1);
    expect(state.currentTrack, tTrack2);
    expect(state.hasQueue, isTrue);
  });

  test('currentTrack clamps an out-of-range index instead of throwing', () {
    const state = AudioPlayerState(queue: [tTrack1, tTrack2], currentIndex: 5);
    expect(state.currentTrack, tTrack2);
  });

  test('copyWith only overrides provided fields', () {
    const state = AudioPlayerState(queue: [tTrack1], isPlaying: false, speed: 1.0);
    final updated = state.copyWith(isPlaying: true);

    expect(updated.isPlaying, isTrue);
    expect(updated.queue, [tTrack1]);
    expect(updated.speed, 1.0);
  });

  test('RepeatMode maps to the expected just_audio LoopMode', () {
    expect(RepeatMode.none.toLoopMode(), LoopMode.off);
    expect(RepeatMode.repeatAyah.toLoopMode(), LoopMode.one);
    expect(RepeatMode.repeatSurah.toLoopMode(), LoopMode.all);
  });

  test('hasAbRepeatRange is true only when both bounds are set', () {
    const state = AudioPlayerState();
    expect(state.hasAbRepeatRange, isFalse);
    expect(state.copyWith(abRepeatStartIndex: 0).hasAbRepeatRange, isFalse);
    expect(state.copyWith(abRepeatStartIndex: 0, abRepeatEndIndex: 2).hasAbRepeatRange, isTrue);
  });

  test('copyWith(clearAbRepeat: true) resets both AB repeat bounds', () {
    const state = AudioPlayerState(abRepeatStartIndex: 0, abRepeatEndIndex: 2);
    final cleared = state.copyWith(clearAbRepeat: true);

    expect(cleared.abRepeatStartIndex, isNull);
    expect(cleared.abRepeatEndIndex, isNull);
  });

  test('hasSleepTimer and copyWith(clearSleepTimer: true)', () {
    final endAt = DateTime.now().add(const Duration(minutes: 10));
    final state = AudioPlayerState(sleepTimerEndAt: endAt);

    expect(state.hasSleepTimer, isTrue);
    expect(state.copyWith(clearSleepTimer: true).hasSleepTimer, isFalse);
  });
}
