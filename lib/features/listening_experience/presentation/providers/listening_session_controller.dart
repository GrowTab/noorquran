import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../audio/domain/entities/audio_track.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../reader/data/reader_di.dart';
import '../../../translations/presentation/providers/translation_providers.dart';
import '../../data/listening_experience_di.dart';
import '../../domain/entities/listening_mode.dart';
import '../../domain/entities/listening_settings.dart';
import '../../domain/entities/reflection_duration.dart';
import 'listening_session_state.dart';
import 'listening_settings_providers.dart';

class ListeningSessionController extends Notifier<ListeningSessionState> {
  int _generation = 0;
  Completer<void>? _manualContinueCompleter;

  /// translationEdition -> globalAyahNumber -> translation text, fetched
  /// lazily so the session always speaks the translation the user picked in
  /// Listening Settings — not whatever edition happened to be baked into the
  /// queue when it was built from the Reader screen.
  final Map<String, Map<int, String>> _translationCache = {};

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
    await ref.read(translationPlaybackServiceProvider).stop();
    state = const ListeningSessionState();
  }

  void continueManually() {
    _manualContinueCompleter?.complete();
    _manualContinueCompleter = null;
  }

  /// Jumps to [index] in the current queue, killing whatever is currently
  /// playing first — unlike a settings change (which the generation check
  /// already handles at the next `await` boundary), a skip must interrupt
  /// audio that's mid-playback right now, not just stop scheduling more of
  /// it.
  Future<void> jumpTo(int index) async {
    if (!state.isActive || index < 0 || index >= state.queue.length) return;
    final queue = state.queue;
    _generation++;
    await ref.read(audioPlayerControllerProvider.notifier).stop();
    await ref.read(translationPlaybackServiceProvider).stop();
    await start(queue, startIndex: index);
  }

  Future<void> skipToNext() => jumpTo(state.currentIndex + 1);

  Future<void> skipToPrevious() => jumpTo(state.currentIndex - 1);

  bool _stale(int gen) => gen != _generation;

  /// Always the live value — never cache/thread this by value across an
  /// `await`, or a mode change made mid-playback (e.g. in Settings while a
  /// session is already running) would silently keep using the mode that
  /// was active when the session started.
  ListeningSettings get _settings => ref.read(listeningSettingsProvider);

  Future<void> _run(int gen) async {
    for (var i = state.currentIndex; i < state.queue.length; i++) {
      if (_stale(gen)) return;
      state = state.copyWith(currentIndex: i);
      unawaited(_trackPosition(state.queue[i]));
      await _playAyah(state.queue[i], gen);
      if (_stale(gen)) return;

      final settings = _settings;
      if (settings.mode != ListeningMode.reflection && settings.pauseBetweenAyahsSeconds > 0) {
        state = state.copyWith(phase: ListeningStepPhase.pausing);
        await Future.delayed(Duration(seconds: settings.pauseBetweenAyahsSeconds));
        if (_stale(gen)) return;
      }
    }
    if (!_stale(gen)) {
      // The last ayah's completion is deliberately not auto-paused by
      // AudioPlayerController while a session is driving playback (see
      // `_externallySequenced` there) — since nothing will call playQueue
      // again, this session has to settle the transport UI itself now.
      await ref.read(audioPlayerControllerProvider.notifier).stop();
      state = state.copyWith(isActive: false, phase: ListeningStepPhase.idle);
    }
  }

  /// Persists [track] as the resume point (see [LastReadNotifier]), which is
  /// what the Home "Continue Reading" card and the prayer home-screen widget
  /// read from. `AudioPlayerController` only does this for full-surah audio
  /// sessions (`playSurah`); a Listening Experience session drives its own
  /// per-ayah queue via `playSingleAndWaitCompletion` instead, so without
  /// this call the resume point would silently stop advancing the moment the
  /// user switches to Listening Mode, leaving Home/the widget stuck on
  /// wherever they last were in the Reader.
  Future<void> _trackPosition(AudioTrack track) async {
    final detail = await ref.read(getSurahDetailProvider).call(
          surahNumber: track.surahNumber,
          translationEdition: _settings.translationEdition,
        );
    final page = detail.fold(
      (_) => ref.read(lastReadNotifierProvider).valueOrNull?.page ?? 1,
      (detail) => detail.ayahs.firstWhere((a) => a.globalNumber == track.globalAyahNumber, orElse: () => detail.ayahs.first).page,
    );
    await ref.read(lastReadNotifierProvider.notifier).updatePosition(
          surahNumber: track.surahNumber,
          surahNameArabic: track.surahNameArabic,
          surahNameEnglish: track.surahNameEnglish,
          ayahNumber: track.ayahNumberInSurah,
          page: page,
        );
  }

  /// Plays a single ayah, re-checking [_settings] at every step boundary so a
  /// mode change made mid-ayah (e.g. switching Quran + Translation ->
  /// Translation Only right after the Arabic finishes) is honored at the
  /// next appropriate transition instead of only on the *next* ayah.
  Future<void> _playAyah(AudioTrack track, int gen) async {
    final initialMode = _settings.mode;

    if (initialMode == ListeningMode.translationToQuran) {
      await _playTranslation(track, _settings, gen);
      if (_stale(gen)) return;
      if (!_settings.mode.playsArabic) return;
      await _pauseBetweenSteps(_settings, gen);
      if (_stale(gen)) return;
      await _playArabic(track, gen);
      return;
    }

    if (_settings.mode.playsArabic) {
      await _playArabic(track, gen);
      if (_stale(gen)) return;

      if (initialMode == ListeningMode.repeatLearning && _settings.mode == ListeningMode.repeatLearning) {
        await _playArabic(track, gen);
        if (_stale(gen)) return;
      }

      if (!_settings.mode.playsTranslation) return;
      await _pauseBetweenSteps(_settings, gen);
      if (_stale(gen)) return;
    } else if (!_settings.mode.playsTranslation) {
      return;
    }

    await _playTranslation(track, _settings, gen);
    if (_stale(gen)) return;

    if (_settings.mode == ListeningMode.reflection) {
      await _reflect(_settings, gen);
    }
  }

  Future<void> _playArabic(AudioTrack track, int gen) async {
    state = state.copyWith(phase: ListeningStepPhase.playingArabic);
    try {
      await ref.read(audioPlayerControllerProvider.notifier).playSingleAndWaitCompletion(track);
    } catch (_) {
      // Recitation failed to load/play (e.g. network hiccup) — move on
      // rather than aborting the whole session.
    }
  }

  Future<void> _playTranslation(AudioTrack track, ListeningSettings settings, int gen) async {
    if (_stale(gen)) return;
    state = state.copyWith(phase: ListeningStepPhase.playingTranslation);
    final language = translationByIdentifier(settings.translationEdition).language;

    // Resolve the text up front (rather than only inside textProvider) so we
    // can also push it onto the queue below — otherwise the Now Playing UI
    // keeps showing whatever translation was baked into the queue when it
    // was built, even after the user switches languages mid-session.
    final resolvedText = await _translationTextFor(track, settings.translationEdition);
    if (_stale(gen)) return;
    if (resolvedText != track.translationText) {
      state = state.copyWith(
        queue: [
          for (final t in state.queue)
            t.globalAyahNumber == track.globalAyahNumber ? t.copyWith(translationText: resolvedText) : t,
        ],
      );
    }

    try {
      await ref.read(translationPlaybackServiceProvider).play(
            track: track,
            language: language,
            textProvider: () => Future.value(resolvedText),
          );
    } catch (_) {
      // Translation audio unavailable for this ayah (and TTS fallback also
      // failed) — skip it only, the session continues with the next
      // step/ayah.
    }
  }

  /// Resolves ayah translation text for [translationEdition], fetching and
  /// caching a whole surah at a time. The queue passed into [start] is built
  /// from the Reader screen and carries whatever translation edition the
  /// Reader/Settings screen last used, which is frequently a different
  /// edition than the one picked in Listening Settings — so `track
  /// .translationText` cannot be trusted here and must be re-resolved
  /// against the edition the user actually chose for listening.
  Future<String> _translationTextFor(AudioTrack track, String translationEdition) async {
    final cached = _translationCache[translationEdition]?[track.globalAyahNumber];
    if (cached != null) return cached;

    final result = await ref.read(getSurahDetailProvider).call(
          surahNumber: track.surahNumber,
          translationEdition: translationEdition,
        );
    return result.fold(
      (_) => track.translationText,
      (detail) {
        final bySurah = _translationCache.putIfAbsent(translationEdition, () => {});
        for (final ayah in detail.ayahs) {
          bySurah[ayah.globalNumber] = ayah.translationText;
        }
        return bySurah[track.globalAyahNumber] ?? track.translationText;
      },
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
