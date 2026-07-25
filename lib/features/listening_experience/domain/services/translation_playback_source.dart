import '../../../audio/domain/entities/audio_track.dart';

/// A source capable of playing a verse's translation audio. Multiple
/// sources can be tried in priority order (e.g. human-recorded audio first,
/// TTS as a fallback), so adding a new provider is a matter of implementing
/// this interface and inserting it into the priority list — no changes to
/// the session/orchestration code.
abstract class TranslationPlaybackSource {
  bool supports(String language);

  /// [textProvider] is only invoked by sources that need spoken text (e.g.
  /// TTS); sources that play pre-recorded audio never call it.
  Future<void> play({
    required AudioTrack track,
    required String language,
    required Future<String> Function() textProvider,
  });

  Future<void> stop();
}
