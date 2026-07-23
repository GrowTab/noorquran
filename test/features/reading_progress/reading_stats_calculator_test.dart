import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/core/constants/surah_meta.dart';
import 'package:noor_quran/features/reading_progress/domain/entities/reading_progress.dart';
import 'package:noor_quran/features/reading_progress/domain/reading_stats_calculator.dart';

void main() {
  test('kTotalQuranAyahs matches the sum of all Surah ayah counts', () {
    final sum = kSurahMetaTable.fold<int>(0, (acc, s) => acc + s.ayahCount);
    expect(sum, kTotalQuranAyahs);
  });

  test('globalAyahNumberOf computes sequential numbering across Surahs', () {
    expect(globalAyahNumberOf(1, 1), 1);
    expect(globalAyahNumberOf(1, 7), 7);
    expect(globalAyahNumberOf(2, 1), 8);
  });

  group('ReadingStatsCalculator.compute', () {
    test('empty progress yields zeroed stats', () {
      final stats = ReadingStatsCalculator.compute(const ReadingProgress());

      expect(stats.totalAyahsRead, 0);
      expect(stats.completionPercentage, 0);
      expect(stats.currentStreak, 0);
      expect(stats.longestStreak, 0);
      expect(stats.todayAyahsRead, 0);
      expect(stats.lastCompletedJuz, isNull);
    });

    test('counts distinct read Ayahs and computes completion percentage', () {
      final progress = ReadingProgress(readAyahNumbers: [1, 2, 3, 3], dailyLog: const {});
      final stats = ReadingStatsCalculator.compute(progress);

      expect(stats.totalAyahsRead, 3);
      expect(stats.completionPercentage, closeTo(3 / kTotalQuranAyahs, 1e-9));
    });

    test('current streak counts back-to-back active days ending today', () {
      final now = DateTime(2026, 1, 10);
      final progress = ReadingProgress(dailyLog: {
        '2026-01-08': [1],
        '2026-01-09': [2],
        '2026-01-10': [3],
      });

      final stats = ReadingStatsCalculator.compute(progress, now: now);

      expect(stats.currentStreak, 3);
      expect(stats.todayAyahsRead, 1);
    });

    test('current streak is 0 when the gap is more than a day old', () {
      final now = DateTime(2026, 1, 10);
      final progress = ReadingProgress(dailyLog: {'2026-01-05': [1]});

      final stats = ReadingStatsCalculator.compute(progress, now: now);

      expect(stats.currentStreak, 0);
    });

    test('longest streak finds the longest run even after it ended', () {
      final progress = ReadingProgress(dailyLog: {
        '2026-01-01': [1],
        '2026-01-02': [2],
        '2026-01-03': [3],
        '2026-01-10': [4],
      });

      final stats = ReadingStatsCalculator.compute(progress, now: DateTime(2026, 1, 20));

      expect(stats.longestStreak, 3);
    });

    test('lastCompletedJuz is 1 once every Ayah of Juz 1 is read', () {
      final juz1Ayahs = List.generate(148, (i) => i + 1);
      final progress = ReadingProgress(readAyahNumbers: juz1Ayahs);

      final stats = ReadingStatsCalculator.compute(progress);

      expect(stats.lastCompletedJuz, 1);
    });

    test('lastCompletedJuz is null when Juz 1 is only partially read', () {
      final progress = ReadingProgress(readAyahNumbers: List.generate(100, (i) => i + 1));

      final stats = ReadingStatsCalculator.compute(progress);

      expect(stats.lastCompletedJuz, isNull);
    });
  });
}
