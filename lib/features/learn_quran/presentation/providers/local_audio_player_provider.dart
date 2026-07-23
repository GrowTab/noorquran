import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/// Snapshot of a single local-asset playback session: which asset is
/// loaded/playing, and any error encountered (missing asset, decode
/// failure, etc.) so the UI can show inline feedback instead of crashing.
class LocalAudioPlayerState extends Equatable {
  final String? assetPath;
  final bool isLoading;
  final bool isPlaying;
  final String? error;

  const LocalAudioPlayerState({
    this.assetPath,
    this.isLoading = false,
    this.isPlaying = false,
    this.error,
  });

  LocalAudioPlayerState copyWith({
    String? assetPath,
    bool? isLoading,
    bool? isPlaying,
    String? error,
    bool clearError = false,
  }) =>
      LocalAudioPlayerState(
        assetPath: assetPath ?? this.assetPath,
        isLoading: isLoading ?? this.isLoading,
        isPlaying: isPlaying ?? this.isPlaying,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [assetPath, isLoading, isPlaying, error];
}

/// Thin, reusable wrapper around a single `just_audio` [AudioPlayer] for
/// playing short local asset clips (letter/word pronunciations) with
/// unlimited replay. Reused as-is by the Harakat/Tajweed/Pronunciation
/// lesson screens once those modules exist — nothing here is Alphabet-
/// specific.
class LocalAudioPlayerNotifier extends Notifier<LocalAudioPlayerState> {
  late final AudioPlayer _player;

  @override
  LocalAudioPlayerState build() {
    _player = AudioPlayer();

    _player.playerStateStream.listen((playerState) {
      state = state.copyWith(isPlaying: playerState.playing);
      if (playerState.processingState == ProcessingState.completed) {
        state = state.copyWith(isPlaying: false);
        _player.seek(Duration.zero);
      }
    });

    ref.onDispose(_player.dispose);

    return const LocalAudioPlayerState();
  }

  /// Plays [assetPath] (e.g. `assets/audio/learn_quran/letters/alif.mp3`)
  /// from the start. Safe to call repeatedly for unlimited replay.
  Future<void> play(String assetPath) async {
    state = state.copyWith(assetPath: assetPath, isLoading: true, clearError: true);
    try {
      await _player.setAsset(assetPath);
      await _player.seek(Duration.zero);
      await _player.play();
      state = state.copyWith(isLoading: false);
    } on PlayerException catch (e) {
      state = state.copyWith(isLoading: false, isPlaying: false, error: 'Audio unavailable (${e.code}).');
    } catch (_) {
      // Covers missing-asset errors, which surface as a generic Exception
      // (not PlayerException) on some platforms when the asset simply
      // doesn't exist in the bundle.
      state = state.copyWith(isLoading: false, isPlaying: false, error: 'Audio unavailable.');
    }
  }

  Future<void> stop() async {
    await _player.stop();
    state = state.copyWith(isPlaying: false);
  }
}

final localAudioPlayerProvider =
    NotifierProvider<LocalAudioPlayerNotifier, LocalAudioPlayerState>(LocalAudioPlayerNotifier.new);
