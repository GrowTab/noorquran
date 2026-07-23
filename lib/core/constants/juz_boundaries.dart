import 'surah_meta.dart';

/// Where a Juz begins in the Mushaf, as (surahNumber, ayahNumberInSurah).
/// Standard published Juz boundaries — independent of any API, since
/// AlQuran Cloud has no dedicated "Juz metadata" endpoint.
class JuzStart {
  final int surahNumber;
  final int ayahNumber;

  const JuzStart(this.surahNumber, this.ayahNumber);
}

const List<JuzStart> kJuzStarts = [
  JuzStart(1, 1),
  JuzStart(2, 142),
  JuzStart(2, 253),
  JuzStart(3, 93),
  JuzStart(4, 24),
  JuzStart(4, 148),
  JuzStart(5, 82),
  JuzStart(6, 111),
  JuzStart(7, 88),
  JuzStart(8, 41),
  JuzStart(9, 93),
  JuzStart(11, 6),
  JuzStart(12, 53),
  JuzStart(15, 1),
  JuzStart(17, 1),
  JuzStart(18, 75),
  JuzStart(21, 1),
  JuzStart(23, 1),
  JuzStart(25, 21),
  JuzStart(27, 56),
  JuzStart(29, 46),
  JuzStart(33, 31),
  JuzStart(36, 28),
  JuzStart(39, 32),
  JuzStart(41, 47),
  JuzStart(46, 1),
  JuzStart(51, 31),
  JuzStart(58, 1),
  JuzStart(67, 1),
  JuzStart(78, 1),
];

/// A Juz's full boundary: where it starts and ends, in (surah, ayah) terms.
class JuzBoundary {
  final int juzNumber;
  final int startSurahNumber;
  final int startAyahNumber;
  final int endSurahNumber;
  final int endAyahNumber;

  const JuzBoundary({
    required this.juzNumber,
    required this.startSurahNumber,
    required this.startAyahNumber,
    required this.endSurahNumber,
    required this.endAyahNumber,
  });
}

/// Computes all 30 Juz boundaries from [kJuzStarts] and [kSurahMetaTable].
/// A Juz ends one Ayah before the next Juz begins (or at the very last Ayah
/// of the Quran for Juz 30).
List<JuzBoundary> computeJuzBoundaries() {
  final ayahCountBySurah = {for (final s in kSurahMetaTable) s.number: s.ayahCount};

  return List.generate(30, (i) {
    final start = kJuzStarts[i];
    final int endSurah;
    final int endAyah;

    if (i == 29) {
      endSurah = 114;
      endAyah = ayahCountBySurah[114]!;
    } else {
      final next = kJuzStarts[i + 1];
      if (next.ayahNumber > 1) {
        endSurah = next.surahNumber;
        endAyah = next.ayahNumber - 1;
      } else {
        endSurah = next.surahNumber - 1;
        endAyah = ayahCountBySurah[endSurah]!;
      }
    }

    return JuzBoundary(
      juzNumber: i + 1,
      startSurahNumber: start.surahNumber,
      startAyahNumber: start.ayahNumber,
      endSurahNumber: endSurah,
      endAyahNumber: endAyah,
    );
  });
}
