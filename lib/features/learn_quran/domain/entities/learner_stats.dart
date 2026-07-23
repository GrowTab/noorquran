import 'package:equatable/equatable.dart';

/// Cross-module gamification state backing the future Module 12 (Progress)
/// dashboard, but already surfaced on the Learn Quran home screen today.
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

  /// Simple level curve: every 100 XP is one level, starting at level 1.
  int get level => 1 + (totalXp ~/ 100);

  /// XP progress towards the next level, in the 0.0-1.0 range.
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
