import '../../../audio/domain/entities/audio_track.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../domain/entities/translation_audio_narrator.dart';
import '../../domain/services/translation_playback_source.dart';
import '../datasources/translation_audio_cache_datasource.dart';

/// Plays professionally recorded, verse-by-verse translation audio via the
/// same [AudioPlayerController] used for Arabic recitation — reusing
/// `playSingleAndWaitCompletion` means no second player instance, no audio
/// focus contention, and gapless playback identical to the Arabic path.
class HumanTranslationAudioSource implements TranslationPlaybackSource {
  final TranslationAudioCacheDataSource _cache;
  final AudioPlayerController _player;

  HumanTranslationAudioSource(this._cache, this._player);

  @override
  bool supports(String language) => narratorForLanguage(language) != null;

  @override
  Future<void> play({
    required AudioTrack track,
    required String language,
    required Future<String> Function() textProvider,
  }) async {
    final narrator = narratorForLanguage(language);
    if (narrator == null) throw StateError('No human audio narrator for $language');

    final uri = await _cache.resolvePlayableUri(narrator.edition, track.globalAyahNumber, narrator.bitrate);
    final translationTrack = AudioTrack(
      globalAyahNumber: track.globalAyahNumber,
      surahNumber: track.surahNumber,
      surahNameEnglish: track.surahNameEnglish,
      surahNameArabic: track.surahNameArabic,
      ayahNumberInSurah: track.ayahNumberInSurah,
      audioUrl: uri,
    );
    await _player.playSingleAndWaitCompletion(translationTrack);
  }

  @override
  Future<void> stop() => _player.stop();
}
