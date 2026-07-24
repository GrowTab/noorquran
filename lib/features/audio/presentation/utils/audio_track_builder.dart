import '../../../../core/constants/audio_constants.dart';
import '../../../juz/domain/entities/juz_detail.dart';
import '../../../reader/domain/entities/surah_detail.dart';
import '../../domain/entities/audio_track.dart';

/// Builds an Audio player queue from an already-fetched [SurahDetail] or
/// [JuzDetail] (both loaded once for text display; audio just points at the
/// same Ayahs' per-Ayah CDN files, so no extra fetch is needed).
class AudioTrackBuilder {
  const AudioTrackBuilder._();

  static List<AudioTrack> fromSurahDetail(SurahDetail detail, String reciterEdition) => [
        for (final ayah in detail.ayahs)
          AudioTrack(
            globalAyahNumber: ayah.globalNumber,
            surahNumber: detail.number,
            surahNameEnglish: detail.nameEnglish,
            surahNameArabic: detail.nameArabic,
            ayahNumberInSurah: ayah.numberInSurah,
            audioUrl: AudioConstants.ayahAudioUrl(ayah.globalNumber, reciterEdition),
            translationText: ayah.translationText,
          ),
      ];

  static List<AudioTrack> fromJuzDetail(JuzDetail detail, String reciterEdition) => [
        for (final juzAyah in detail.ayahs)
          AudioTrack(
            globalAyahNumber: juzAyah.ayah.globalNumber,
            surahNumber: juzAyah.surahNumber,
            surahNameEnglish: juzAyah.surahNameEnglish,
            surahNameArabic: juzAyah.surahNameEnglish,
            ayahNumberInSurah: juzAyah.ayah.numberInSurah,
            audioUrl: AudioConstants.ayahAudioUrl(juzAyah.ayah.globalNumber, reciterEdition),
            translationText: juzAyah.ayah.translationText,
          ),
      ];
}
