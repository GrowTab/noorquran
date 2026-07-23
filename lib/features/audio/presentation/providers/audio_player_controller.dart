import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../domain/entities/audio_track.dart';
import '../../domain/entities/repeat_mode.dart';
import 'audio_player_state.dart';

const Duration _kFadeDuration = Duration(milliseconds: 600);

/// Owns the single `just_audio` [AudioPlayer] instance for the whole app and
/// exposes it as an immutable [AudioPlayerState] snapshot. A full Surah's
/// Ayahs are loaded as a [ConcatenatingAudioSource] so Next/Previous Ayah,
/// gapless auto-advance, and Repeat Ayah/Surah all come from `just_audio`
/// directly rather than being reimplemented here. AB-range repeat and the
/// sleep timer are the two behaviors `just_audio` has no native support for,
/// so they're layered on top by watching the existing streams.
class AudioPlayerController extends Notifier<AudioPlayerState> {
  late final AudioPlayer _player;
  Timer? _sleepTimer;

  @override
  AudioPlayerState build() {
    _player = AudioPlayer();

    _player.playerStateStream.listen((playerState) {
      state = state.copyWith(
        isPlaying: playerState.playing,
        isBuffering: playerState.processingState == ProcessingState.buffering ||
            playerState.processingState == ProcessingState.loading,
      );
    });
    _player.positionStream.listen((position) {
      state = state.copyWith(position: position);
    });
    _player.durationStream.listen((duration) {
      state = state.copyWith(duration: duration);
    });
    _player.currentIndexStream.listen((index) {
      if (index == null) return;
      state = state.copyWith(currentIndex: index);
      if (state.hasAbRepeatRange && index > state.abRepeatEndIndex!) {
        _player.seek(Duration.zero, index: state.abRepeatStartIndex);
      }
    });

    ref.onDispose(() {
      _sleepTimer?.cancel();
      _player.dispose();
    });

    return const AudioPlayerState();
  }

  Future<void> playQueue(List<AudioTrack> queue, {int startIndex = 0}) async {
    state = state.copyWith(queue: queue, currentIndex: startIndex, position: Duration.zero);

    final source = ConcatenatingAudioSource(
      children: [
        for (final track in queue)
          AudioSource.uri(
            Uri.parse(track.audioUrl),
            tag: MediaItem(
              id: track.globalAyahNumber.toString(),
              title: 'Ayah ${track.ayahNumberInSurah}',
              album: track.surahNameEnglish,
            ),
          ),
      ],
    );

    await _player.setAudioSource(source, initialIndex: startIndex);
    await _player.setVolume(0);
    // `play()` doesn't resolve until playback stops/pauses/completes, so it
    // must never be awaited here — doing so previously left the fade-in
    // running only after the Ayah had already finished playing at volume 0,
    // i.e. silently. Fire it and let the fade run concurrently.
    unawaited(_player.play());
    await _fadeVolume(from: 0, to: 1);
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _fadeVolume(from: _player.volume, to: 0);
      await _player.pause();
    } else {
      await _player.setVolume(0);
      unawaited(_player.play());
      await _fadeVolume(from: 0, to: 1);
    }
  }

  Future<void> stop() async {
    await _fadeVolume(from: _player.volume, to: 0);
    await _player.stop();
    _sleepTimer?.cancel();
    _sleepTimer = null;
    state = state.copyWith(
      queue: [],
      currentIndex: 0,
      position: Duration.zero,
      clearAbRepeat: true,
      clearSleepTimer: true,
    );
  }

  /// Linearly ramps the player's volume over [_kFadeDuration] — used on
  /// play/pause/stop so tracks don't start or end abruptly.
  Future<void> _fadeVolume({required double from, required double to}) async {
    const steps = 12;
    final stepDuration = _kFadeDuration ~/ steps;
    for (var i = 1; i <= steps; i++) {
      await Future.delayed(stepDuration);
      await _player.setVolume(from + (to - from) * (i / steps));
    }
  }

  Future<void> seekToNext() => _player.seekToNext();

  Future<void> seekToPrevious() => _player.seekToPrevious();

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    state = state.copyWith(speed: speed);
  }

  Future<void> setRepeatMode(RepeatMode mode) async {
    await _player.setLoopMode(mode.toLoopMode());
    state = state.copyWith(repeatMode: mode);
  }

  /// Marks the current Ayah as the start of an AB-repeat range.
  void setAbRepeatStart() {
    state = state.copyWith(abRepeatStartIndex: state.currentIndex, clearAbRepeat: false, abRepeatEndIndex: null);
  }

  /// Marks the current Ayah as the end of an AB-repeat range and begins
  /// looping between the two. No-ops if a start hasn't been set, or if the
  /// current Ayah is before it.
  void setAbRepeatEnd() {
    final start = state.abRepeatStartIndex;
    if (start == null || state.currentIndex < start) return;
    state = state.copyWith(abRepeatEndIndex: state.currentIndex);
  }

  void clearAbRepeat() {
    state = state.copyWith(clearAbRepeat: true);
  }

  /// Stops playback after [duration]. Pass `null` to cancel an active timer.
  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    if (duration == null) {
      state = state.copyWith(clearSleepTimer: true);
      return;
    }
    state = state.copyWith(sleepTimerEndAt: DateTime.now().add(duration));
    _sleepTimer = Timer(duration, () {
      togglePlayPause();
      state = state.copyWith(clearSleepTimer: true);
    });
  }
}

final audioPlayerControllerProvider = NotifierProvider<AudioPlayerController, AudioPlayerState>(
  AudioPlayerController.new,
);
