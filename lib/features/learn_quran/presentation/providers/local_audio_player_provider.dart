import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

const _kPlayTimeout = Duration(seconds: 8);
const _kNotAvailableMessage = 'Recording not available yet.';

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

  Future<void> play(String assetPath) async {
    state = state.copyWith(assetPath: assetPath, isLoading: true, clearError: true);
    try {
      await Future(() async {
        await _player.setAsset(assetPath);
        await _player.seek(Duration.zero);
        await _player.play();
      }).timeout(_kPlayTimeout);
      state = state.copyWith(isLoading: false);
    } on TimeoutException {
      state = state.copyWith(isLoading: false, isPlaying: false, error: _kNotAvailableMessage);
    } on PlayerException catch (e) {
      final message = _looksLikeMissingAsset(e) ? _kNotAvailableMessage : 'Audio playback failed (${e.code}).';
      state = state.copyWith(isLoading: false, isPlaying: false, error: message);
    } catch (_) {
      state = state.copyWith(isLoading: false, isPlaying: false, error: _kNotAvailableMessage);
    }
  }

  bool _looksLikeMissingAsset(PlayerException e) {
    final message = e.message?.toLowerCase() ?? '';
    return message.contains('asset') ||
        message.contains('not found') ||
        message.contains('no such file') ||
        message.contains('unable to load');
  }

  Future<void> stop() async {
    await _player.stop();
    state = state.copyWith(isPlaying: false);
  }
}

final localAudioPlayerProvider =
    NotifierProvider<LocalAudioPlayerNotifier, LocalAudioPlayerState>(LocalAudioPlayerNotifier.new);
