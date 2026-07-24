import 'package:equatable/equatable.dart';

const int kTotalQuranAyahs = 6236;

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
