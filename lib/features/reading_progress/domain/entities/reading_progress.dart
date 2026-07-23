import 'package:equatable/equatable.dart';

/// Total Ayahs in the Quran (6236), used to compute completion percentage.
/// Verified against the sum of [kSurahMetaTable] ayah counts in tests.
const int kTotalQuranAyahs = 6236;

/// Persisted reading-progress state: every distinct Ayah ever marked read,
/// a per-day log (for streaks and the daily goal), and the user's daily
/// Ayah goal.
class ReadingProgress extends Equatable {
  final List<int> readAyahNumbers;
  final Map<String, List<int>> dailyLog;
  final int dailyGoal;

  const ReadingProgress({
    this.readAyahNumbers = const [],
    this.dailyLog = const {},
    this.dailyGoal = 10,
  });

  ReadingProgress copyWith({
    List<int>? readAyahNumbers,
    Map<String, List<int>>? dailyLog,
    int? dailyGoal,
  }) =>
      ReadingProgress(
        readAyahNumbers: readAyahNumbers ?? this.readAyahNumbers,
        dailyLog: dailyLog ?? this.dailyLog,
        dailyGoal: dailyGoal ?? this.dailyGoal,
      );

  @override
  List<Object?> get props => [readAyahNumbers, dailyLog, dailyGoal];
}

/// Derived statistics computed from a [ReadingProgress] snapshot — never
/// persisted directly, always recomputed from the raw log.
class ReadingStats extends Equatable {
  final int totalAyahsRead;
  final double completionPercentage;
  final int currentStreak;
  final int longestStreak;
  final int todayAyahsRead;
  final int dailyGoal;
  final int? lastCompletedJuz;

  const ReadingStats({
    required this.totalAyahsRead,
    required this.completionPercentage,
    required this.currentStreak,
    required this.longestStreak,
    required this.todayAyahsRead,
    required this.dailyGoal,
    required this.lastCompletedJuz,
  });

  bool get metTodayGoal => todayAyahsRead >= dailyGoal;

  @override
  List<Object?> get props =>
      [totalAyahsRead, completionPercentage, currentStreak, longestStreak, todayAyahsRead, dailyGoal, lastCompletedJuz];
}
