import '../../../audio/domain/entities/audio_track.dart';
import '../../domain/services/translation_playback_source.dart';

/// Tries each source in priority order, falling through on failure —
/// e.g. human-recorded audio first, on-device TTS as a last resort. This
/// is the "skip only this translation" error handling generalized: a
/// single ayah's audio failing to load falls back to TTS instead of just
/// being skipped, and only if every source fails does the ayah's
/// translation get silently skipped so the surah keeps playing.
class TranslationPlaybackService {
  final List<TranslationPlaybackSource> _sources;

  TranslationPlaybackService(this._sources);

  Future<void> play({
    required AudioTrack track,
    required String language,
    required Future<String> Function() textProvider,
  }) async {
    for (final source in _sources) {
      if (!source.supports(language)) continue;
      try {
        await source.play(track: track, language: language, textProvider: textProvider);
        return;
      } catch (_) {
        continue;
      }
    }
  }

  Future<void> stop() async {
    for (final source in _sources) {
      await source.stop();
    }
  }
}
