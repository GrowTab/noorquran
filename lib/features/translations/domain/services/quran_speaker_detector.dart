import '../entities/quran_speaker.dart';
import '../entities/quran_speaker_map.dart';

/// Resolves which [QuranSpeaker] is attributed to a given ayah.
///
/// This intentionally does not do any keyword/text matching against the
/// translation string — dialogue attribution is a property of the verse
/// itself (fixed by its surah/ayah position), not of the translated
/// wording, so matching against [kQuranSpeakerRanges] is both more robust
/// and language-independent. Unmatched ayahs (plain narration, verses
/// attributed to Allah (SWT), or anything not yet catalogued) fall back to
/// the neutral narrator voice.
class QuranSpeakerDetector {
  const QuranSpeakerDetector();

  QuranSpeaker detect({required int surahNumber, required int ayahNumberInSurah}) {
    for (final range in kQuranSpeakerRanges) {
      if (range.contains(surahNumber, ayahNumberInSurah)) return range.speaker;
    }
    return kNarratorSpeaker;
  }
}
