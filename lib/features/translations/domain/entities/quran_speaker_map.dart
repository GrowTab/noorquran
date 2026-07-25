import 'quran_speaker.dart';
import 'speaker_gender.dart';

/// A contiguous run of ayahs (within a single surah) attributed to one
/// speaker. Ranges are inclusive on both ends and expressed using the
/// 1-based ayah-within-surah numbering that [AudioTrack.ayahNumberInSurah]
/// already uses, so no extra per-verse metadata needs to be added upstream.
class SpeakerVerseRange {
  final int surah;
  final int fromAyah;
  final int toAyah;
  final QuranSpeaker speaker;

  const SpeakerVerseRange({
    required this.surah,
    required this.fromAyah,
    required this.toAyah,
    required this.speaker,
  });

  bool contains(int surahNumber, int ayahNumber) =>
      surah == surahNumber && ayahNumber >= fromAyah && ayahNumber <= toAyah;
}

const QuranSpeaker kMusa = QuranSpeaker(name: 'Musa (AS)', gender: SpeakerGender.male);
const QuranSpeaker kIbrahim = QuranSpeaker(name: 'Ibrahim (AS)', gender: SpeakerGender.male);
const QuranSpeaker kNuh = QuranSpeaker(name: 'Nuh (AS)', gender: SpeakerGender.male);
const QuranSpeaker kYusuf = QuranSpeaker(name: 'Yusuf (AS)', gender: SpeakerGender.male);
const QuranSpeaker kZakariya = QuranSpeaker(name: 'Zakariya (AS)', gender: SpeakerGender.male);
const QuranSpeaker kYunus = QuranSpeaker(name: 'Yunus (AS)', gender: SpeakerGender.male);
const QuranSpeaker kSulaiman = QuranSpeaker(name: 'Sulaiman (AS)', gender: SpeakerGender.male);
const QuranSpeaker kAdam = QuranSpeaker(name: 'Adam (AS)', gender: SpeakerGender.male);
const QuranSpeaker kIsa = QuranSpeaker(name: 'Isa (AS)', gender: SpeakerGender.male);
const QuranSpeaker kPharaoh = QuranSpeaker(name: 'Pharaoh', gender: SpeakerGender.male);
const QuranSpeaker kQarun = QuranSpeaker(name: 'Qarun', gender: SpeakerGender.male);

const QuranSpeaker kMaryam = QuranSpeaker(name: 'Maryam (AS)', gender: SpeakerGender.female);
const QuranSpeaker kWifeOfFirawn = QuranSpeaker(name: 'Wife of Firawn', gender: SpeakerGender.female);
const QuranSpeaker kBilqis = QuranSpeaker(name: 'Queen of Sheba (Bilqis)', gender: SpeakerGender.female);

/// Centralized, extendable map of Quranic dialogue attribution.
///
/// IMPORTANT: this is a starting seed list, not a scholarly-verified
/// exhaustive dataset. Ayah ranges below cover well-known dialogues (verses
/// commonly quoted as the direct speech of these figures) but MUST be
/// reviewed against a trusted tafsir/mushaf source before being treated as
/// authoritative — please have someone cross-check the ranges against a
/// reliable Quranic reference prior to shipping. New entries can be added
/// here freely; nothing else in the app needs to change to support them.
const List<SpeakerVerseRange> kQuranSpeakerRanges = [
  // Adam (AS) & his wife — "Our Lord, we have wronged ourselves..."
  SpeakerVerseRange(surah: 7, fromAyah: 23, toAyah: 23, speaker: kAdam),

  // Nuh (AS) pleading with his people / supplicating.
  SpeakerVerseRange(surah: 71, fromAyah: 5, toAyah: 28, speaker: kNuh),
  SpeakerVerseRange(surah: 11, fromAyah: 45, toAyah: 47, speaker: kNuh),

  // Ibrahim (AS) — dua at the Ka'bah, debate with his father/people.
  SpeakerVerseRange(surah: 2, fromAyah: 127, toAyah: 129, speaker: kIbrahim),
  SpeakerVerseRange(surah: 14, fromAyah: 35, toAyah: 41, speaker: kIbrahim),
  SpeakerVerseRange(surah: 21, fromAyah: 52, toAyah: 67, speaker: kIbrahim),
  SpeakerVerseRange(surah: 26, fromAyah: 75, toAyah: 89, speaker: kIbrahim),
  SpeakerVerseRange(surah: 37, fromAyah: 100, toAyah: 100, speaker: kIbrahim),

  // Musa (AS) — burning bush dialogue, dua "Rabbi shrah li sadri", debate with Pharaoh.
  SpeakerVerseRange(surah: 20, fromAyah: 25, toAyah: 35, speaker: kMusa),
  SpeakerVerseRange(surah: 26, fromAyah: 16, toAyah: 33, speaker: kMusa),
  SpeakerVerseRange(surah: 28, fromAyah: 24, toAyah: 24, speaker: kMusa),

  // Wife of Firawn — pleading to keep infant Musa; her dua in Surah At-Tahrim.
  SpeakerVerseRange(surah: 28, fromAyah: 9, toAyah: 9, speaker: kWifeOfFirawn),
  SpeakerVerseRange(surah: 66, fromAyah: 11, toAyah: 11, speaker: kWifeOfFirawn),

  // Pharaoh addressing his court.
  SpeakerVerseRange(surah: 26, fromAyah: 23, toAyah: 29, speaker: kPharaoh),
  SpeakerVerseRange(surah: 79, fromAyah: 24, toAyah: 24, speaker: kPharaoh),

  // Qarun boasting about his wealth.
  SpeakerVerseRange(surah: 28, fromAyah: 78, toAyah: 78, speaker: kQarun),

  // Yunus (AS) crying out from within the whale.
  SpeakerVerseRange(surah: 21, fromAyah: 87, toAyah: 87, speaker: kYunus),

  // Yusuf (AS) — dua and closing reflection.
  SpeakerVerseRange(surah: 12, fromAyah: 33, toAyah: 33, speaker: kYusuf),
  SpeakerVerseRange(surah: 12, fromAyah: 101, toAyah: 101, speaker: kYusuf),

  // Zakariya (AS) supplicating for a child.
  SpeakerVerseRange(surah: 19, fromAyah: 2, toAyah: 11, speaker: kZakariya),
  SpeakerVerseRange(surah: 3, fromAyah: 38, toAyah: 41, speaker: kZakariya),

  // Maryam (AS) — seeking refuge, astonishment at the announcement, distress in labor.
  SpeakerVerseRange(surah: 19, fromAyah: 18, toAyah: 18, speaker: kMaryam),
  SpeakerVerseRange(surah: 19, fromAyah: 20, toAyah: 20, speaker: kMaryam),
  SpeakerVerseRange(surah: 19, fromAyah: 23, toAyah: 23, speaker: kMaryam),
  SpeakerVerseRange(surah: 3, fromAyah: 47, toAyah: 47, speaker: kMaryam),

  // Isa (AS) speaking as an infant, and before Allah on the Day of Judgment.
  SpeakerVerseRange(surah: 19, fromAyah: 30, toAyah: 33, speaker: kIsa),
  SpeakerVerseRange(surah: 5, fromAyah: 116, toAyah: 118, speaker: kIsa),

  // Sulaiman (AS) and Bilqis — the letter, the throne, her counsel to her chiefs.
  SpeakerVerseRange(surah: 27, fromAyah: 29, toAyah: 35, speaker: kBilqis),
  SpeakerVerseRange(surah: 27, fromAyah: 44, toAyah: 44, speaker: kBilqis),
  SpeakerVerseRange(surah: 27, fromAyah: 36, toAyah: 37, speaker: kSulaiman),
];
