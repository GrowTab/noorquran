import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../domain/entities/audio_track.dart';
import '../../domain/entities/repeat_mode.dart';
import 'audio_player_state.dart';

/// Owns the single `just_audio` [AudioPlayer] instance for the whole app and
/// exposes it as an immutable [AudioPlayerState] snapshot. A full Surah's
/// Ayahs are loaded as a [ConcatenatingAudioSource] so Next/Previous Ayah,
/// gapless auto-advance, and Repeat Ayah/Surah all come from `just_audio`
/// directly rather than being reimplemented here.
class AudioPlayerController extends Notifier<AudioPlayerState> {
  late final AudioPlayer _player;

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
      if (index != null) state = state.copyWith(currentIndex: index);
    });

    ref.onDispose(_player.dispose);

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
    await _player.play();
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> stop() async {
    await _player.stop();
    state = state.copyWith(queue: [], currentIndex: 0, position: Duration.zero);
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
}

final audioPlayerControllerProvider = NotifierProvider<AudioPlayerController, AudioPlayerState>(
  AudioPlayerController.new,
);
