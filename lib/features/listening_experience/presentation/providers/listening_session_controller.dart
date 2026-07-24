import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../audio/domain/entities/audio_track.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../translations/domain/entities/translation_edition.dart';
import '../../../translations/presentation/providers/translation_providers.dart';
import '../../data/listening_experience_di.dart';
import '../../domain/entities/listening_mode.dart';
import '../../domain/entities/listening_settings.dart';
import '../../domain/entities/reflection_duration.dart';
import 'listening_session_state.dart';
import 'listening_settings_providers.dart';

/// Drives a Premium Listening Experience session: walks a queue of Ayahs,
/// playing each one through whatever sequence of steps its [ListeningMode]
/// calls for (Arabic recitation via the existing [AudioPlayerController],
/// spoken translation via [TranslationSpeechDataSource], pauses, and
/// reflection), then advances to the next Ayah.
///
/// Reuses the single `just_audio` player already owned by
/// [AudioPlayerController] instead of creating a second one — Arabic
/// playback for each Ayah goes through
/// [AudioPlayerController.playSingleAndWaitCompletion], so the Mini Player,
/// Now Playing screen, and Reader auto-highlight/auto-scroll (which all key
/// off [AudioPlayerState.currentTrack]) keep working unchanged during a
/// session.
class ListeningSessionController extends Notifier<ListeningSessionState> {
  int _generation = 0;
  Completer<void>? _manualContinueCompleter;

  @override
  ListeningSessionState build() {
    ref.onDispose(() => _generation++);
    return const ListeningSessionState();
  }

  Future<void> start(List<AudioTrack> queue, {int startIndex = 0}) async {
    if (queue.isEmpty) return;
    final gen = ++_generation;
    state = ListeningSessionState(queue: queue, currentIndex: startIndex, isActive: true);
    await _run(gen);
  }

  Future<void> stop() async {
    _generation++;
    _manualContinueCompleter?.complete();
    _manualContinueCompleter = null;
    await ref.read(audioPlayerControllerProvider.notifier).stop();
    await ref.read(translationSpeechDataSourceProvider).stop();
    state = const ListeningSessionState();
  }

  /// Resumes an active Reflection Mode step waiting on manual continue.
  /// No-ops otherwise.
  void continueManually() {
    _manualContinueCompleter?.complete();
    _manualContinueCompleter = null;
  }

  bool _stale(int gen) => gen != _generation;

  Future<void> _run(int gen) async {
    final settings = ref.read(listeningSettingsProvider);
    for (var i = state.currentIndex; i < state.queue.length; i++) {
      if (_stale(gen)) return;
      state = state.copyWith(currentIndex: i);
      await _playAyah(state.queue[i], settings, gen);
      if (_stale(gen)) return;

      if (settings.mode != ListeningMode.reflection && settings.pauseBetweenAyahsSeconds > 0) {
        state = state.copyWith(phase: ListeningStepPhase.pausing);
        await Future.delayed(Duration(seconds: settings.pauseBetweenAyahsSeconds));
        if (_stale(gen)) return;
      }
    }
    if (!_stale(gen)) state = state.copyWith(isActive: false, phase: ListeningStepPhase.idle);
  }

  Future<void> _playAyah(AudioTrack track, ListeningSettings settings, int gen) async {
    switch (settings.mode) {
      case ListeningMode.quranOnly:
        await _playArabic(track, gen);
      case ListeningMode.translationOnly:
        await _playTranslation(track, settings, gen);
      case ListeningMode.quranToTranslation:
        await _playArabic(track, gen);
        if (_stale(gen)) return;
        await _pauseBetweenSteps(settings, gen);
        if (_stale(gen)) return;
        await _playTranslation(track, settings, gen);
      case ListeningMode.translationToQuran:
        await _playTranslation(track, settings, gen);
        if (_stale(gen)) return;
        await _pauseBetweenSteps(settings, gen);
        if (_stale(gen)) return;
        await _playArabic(track, gen);
      case ListeningMode.learning:
        await _playArabic(track, gen);
        if (_stale(gen)) return;
        await _pauseBetweenSteps(settings, gen);
        if (_stale(gen)) return;
        await _playTranslation(track, settings, gen);
      case ListeningMode.repeatLearning:
        await _playArabic(track, gen);
        if (_stale(gen)) return;
        await _playArabic(track, gen);
        if (_stale(gen)) return;
        await _pauseBetweenSteps(settings, gen);
        if (_stale(gen)) return;
        await _playTranslation(track, settings, gen);
      case ListeningMode.reflection:
        await _playArabic(track, gen);
        if (_stale(gen)) return;
        await _pauseBetweenSteps(settings, gen);
        if (_stale(gen)) return;
        await _playTranslation(track, settings, gen);
        if (_stale(gen)) return;
        await _reflect(settings, gen);
    }
  }

  Future<void> _playArabic(AudioTrack track, int gen) async {
    state = state.copyWith(phase: ListeningStepPhase.playingArabic);
    await ref.read(audioPlayerControllerProvider.notifier).playSingleAndWaitCompletion(track);
  }

  Future<void> _playTranslation(AudioTrack track, ListeningSettings settings, int gen) async {
    if (track.translationText.isEmpty) return;
    state = state.copyWith(phase: ListeningStepPhase.playingTranslation);
    final language = translationByIdentifier(settings.translationEdition).ttsLanguageCode;
    await ref.read(translationSpeechDataSourceProvider).speak(
          track.translationText,
          languageCode: language,
          preferredVoiceId: settings.preferredNarratorVoiceId,
        );
  }

  Future<void> _pauseBetweenSteps(ListeningSettings settings, int gen) async {
    if (settings.pauseBetweenArabicAndTranslationSeconds <= 0) return;
    state = state.copyWith(phase: ListeningStepPhase.pausing);
    await Future.delayed(Duration(seconds: settings.pauseBetweenArabicAndTranslationSeconds));
  }

  Future<void> _reflect(ListeningSettings settings, int gen) async {
    final duration = settings.reflectionDuration;
    if (duration == ReflectionDuration.none) return;

    state = state.copyWith(phase: ListeningStepPhase.reflecting);
    if (duration == ReflectionDuration.manual) {
      final completer = Completer<void>();
      _manualContinueCompleter = completer;
      state = state.copyWith(awaitingManualContinue: true);
      await completer.future;
      if (!_stale(gen)) state = state.copyWith(awaitingManualContinue: false);
    } else {
      await Future.delayed(Duration(seconds: duration.seconds!));
    }
  }
}

final listeningSessionControllerProvider = NotifierProvider<ListeningSessionController, ListeningSessionState>(
  ListeningSessionController.new,
);
