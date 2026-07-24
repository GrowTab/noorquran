import 'package:equatable/equatable.dart';

class LearnerStats extends Equatable {
  final int totalXp;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActivityDate;
  final List<String> completedLessonIds;

  const LearnerStats({
    this.totalXp = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActivityDate,
    this.completedLessonIds = const [],
  });

  int get level => 1 + (totalXp ~/ 100);

  double get levelProgress => (totalXp % 100) / 100;

  LearnerStats copyWith({
    int? totalXp,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastActivityDate,
    List<String>? completedLessonIds,
  }) =>
      LearnerStats(
        totalXp: totalXp ?? this.totalXp,
        currentStreak: currentStreak ?? this.currentStreak,
        longestStreak: longestStreak ?? this.longestStreak,
        lastActivityDate: lastActivityDate ?? this.lastActivityDate,
        completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      );

  @override
  List<Object?> get props => [totalXp, currentStreak, longestStreak, lastActivityDate, completedLessonIds];
}
