import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/core/constants/juz_boundaries.dart';

void main() {
  test('computes exactly 30 Juz boundaries', () {
    expect(computeJuzBoundaries().length, 30);
  });

  test('Juz 1 starts at Surah 1 Ayah 1 and ends right before Juz 2 starts', () {
    final boundaries = computeJuzBoundaries();
    final juz1 = boundaries.first;

    expect(juz1.juzNumber, 1);
    expect(juz1.startSurahNumber, 1);
    expect(juz1.startAyahNumber, 1);
    // Juz 2 starts at Surah 2 Ayah 142, so Juz 1 ends at Surah 2 Ayah 141.
    expect(juz1.endSurahNumber, 2);
    expect(juz1.endAyahNumber, 141);
  });

  test('Juz 30 ends at the final Ayah of Surah 114 (An-Naas)', () {
    final juz30 = computeJuzBoundaries().last;

    expect(juz30.juzNumber, 30);
    expect(juz30.startSurahNumber, 78);
    expect(juz30.startAyahNumber, 1);
    expect(juz30.endSurahNumber, 114);
    expect(juz30.endAyahNumber, 6);
  });

  test('boundaries are contiguous: each Juz starts right after the previous ends', () {
    final boundaries = computeJuzBoundaries();
    for (var i = 1; i < boundaries.length; i++) {
      final prev = boundaries[i - 1];
      final curr = boundaries[i];

      if (prev.endSurahNumber == curr.startSurahNumber) {
        expect(curr.startAyahNumber, prev.endAyahNumber + 1);
      } else {
        expect(curr.startSurahNumber, prev.endSurahNumber + 1);
        expect(curr.startAyahNumber, 1);
      }
    }
  });
}
