import '../../../core/constants/juz_boundaries.dart';
import '../../../core/constants/surah_meta.dart';
import 'entities/reading_progress.dart';

/// Converts a (Surah, Ayah-in-Surah) pair to the Quran-wide sequential Ayah
/// number (1-6236), matching the numbering used by `Ayah.globalNumber`.
int globalAyahNumberOf(int surahNumber, int ayahNumberInSurah) {
  var offset = 0;
  for (final surah in kSurahMetaTable) {
    if (surah.number == surahNumber) break;
    offset += surah.ayahCount;
  }
  return offset + ayahNumberInSurah;
}

/// Pure computation of [ReadingStats] from a raw [ReadingProgress] log.
/// Kept outside the repository so it's trivially unit-testable without a
/// Hive box.
class ReadingStatsCalculator {
  const ReadingStatsCalculator._();

  static ReadingStats compute(ReadingProgress progress, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final readSet = progress.readAyahNumbers.toSet();

    final totalAyahsRead = readSet.length;
    final completionPercentage = (totalAyahsRead / kTotalQuranAyahs).clamp(0.0, 1.0);

    final activeDays = progress.dailyLog.entries.where((e) => e.value.isNotEmpty).map((e) => e.key).toSet();
    final currentStreak = _currentStreak(activeDays, today);
    final longestStreak = _longestStreak(activeDays);

    final todayKey = _dateKey(today);
    final todayAyahsRead = progress.dailyLog[todayKey]?.toSet().length ?? 0;

    return ReadingStats(
      totalAyahsRead: totalAyahsRead,
      completionPercentage: completionPercentage,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      todayAyahsRead: todayAyahsRead,
      dailyGoal: progress.dailyGoal,
      lastCompletedJuz: _lastCompletedJuz(readSet),
    );
  }

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static int _currentStreak(Set<String> activeDays, DateTime today) {
    var streak = 0;
    var cursor = today;
    if (!activeDays.contains(_dateKey(today))) {
      cursor = today.subtract(const Duration(days: 1));
      if (!activeDays.contains(_dateKey(cursor))) return 0;
    }
    while (activeDays.contains(_dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int _longestStreak(Set<String> activeDays) {
    if (activeDays.isEmpty) return 0;
    final dates = activeDays.map((key) {
      final parts = key.split('-').map(int.parse).toList();
      return DateTime(parts[0], parts[1], parts[2]);
    }).toList()
      ..sort();

    var longest = 1;
    var current = 1;
    for (var i = 1; i < dates.length; i++) {
      if (dates[i].difference(dates[i - 1]).inDays == 1) {
        current++;
      } else {
        current = 1;
      }
      if (current > longest) longest = current;
    }
    return longest;
  }

  static int? _lastCompletedJuz(Set<int> readAyahNumbers) {
    final boundaries = computeJuzBoundaries();
    int? lastCompleted;
    for (final boundary in boundaries) {
      final startGlobal = globalAyahNumberOf(boundary.startSurahNumber, boundary.startAyahNumber);
      final endGlobal = globalAyahNumberOf(boundary.endSurahNumber, boundary.endAyahNumber);
      var complete = true;
      for (var n = startGlobal; n <= endGlobal; n++) {
        if (!readAyahNumbers.contains(n)) {
          complete = false;
          break;
        }
      }
      if (complete) {
        lastCompleted = boundary.juzNumber;
      } else {
        break;
      }
    }
    return lastCompleted;
  }
}
