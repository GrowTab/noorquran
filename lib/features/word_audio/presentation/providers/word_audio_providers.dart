import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../../core/di/core_providers.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../domain/arabic_word_utils.dart';

const _kHighlightKey = 'word_highlight_enabled';

/// Whether the reader highlights the word being recited while audio plays.
/// Tapping a word to hear it always works, regardless of this setting.
class WordHighlightEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    final raw = ref.watch(settingsBoxProvider).get(_kHighlightKey);
    return raw is bool ? raw : true;
  }

  Future<void> set(bool value) async {
    state = value;
    await ref.read(settingsBoxProvider).put(_kHighlightKey, value);
  }
}

final wordHighlightEnabledProvider =
    NotifierProvider<WordHighlightEnabledNotifier, bool>(WordHighlightEnabledNotifier.new);

class WordAudioState extends Equatable {
  /// `surah:ayah:word` of the word that is currently playing, if any.
  final String? activeKey;

  const WordAudioState({this.activeKey});

  @override
  List<Object?> get props => [activeKey];
}

/// Plays one word at a time from the Quran.com word by word recordings.
class WordAudioNotifier extends Notifier<WordAudioState> {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;

  @override
  WordAudioState build() {
    ref.onDispose(() {
      _stateSub?.cancel();
      _player?.dispose();
    });
    return const WordAudioState();
  }

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer();
    _stateSub = player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed || s.processingState == ProcessingState.idle) {
        if (state.activeKey != null) state = const WordAudioState();
      }
    });
    _player = player;
    return player;
  }

  /// [wordPosition] is 1 based within the ayah.
  Future<void> play({required int surahNumber, required int ayahNumber, required int wordPosition}) async {
    final key = '$surahNumber:$ayahNumber:$wordPosition';
    final url = wordAudioUrl(surahNumber: surahNumber, ayahNumber: ayahNumber, wordPosition: wordPosition);

    // Do not talk over the recitation.
    final main = ref.read(audioPlayerControllerProvider);
    if (main.isPlaying) {
      unawaited(ref.read(audioPlayerControllerProvider.notifier).togglePlayPause());
    }

    state = WordAudioState(activeKey: key);
    try {
      final player = _ensurePlayer();
      await player
          .setAudioSource(
            AudioSource.uri(Uri.parse(url), tag: MediaItem(id: url, title: 'Word $wordPosition')),
          )
          .timeout(const Duration(seconds: 8));
      await player.seek(Duration.zero);
      unawaited(player.play());
    } catch (_) {
      // Offline or the word recording is not available: stay silent.
      if (state.activeKey == key) state = const WordAudioState();
    }
  }
}

final wordAudioProvider = NotifierProvider<WordAudioNotifier, WordAudioState>(WordAudioNotifier.new);
