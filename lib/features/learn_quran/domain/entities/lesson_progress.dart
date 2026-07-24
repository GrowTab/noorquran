import 'package:equatable/equatable.dart';

enum LearnQuranModuleType {
  alphabet,
  letterShapes,
  harakat,
  joiningLetters,
  tajweed,
  pronunciation,
  interactiveReading,
  surahs,
  practice,
  dailyLessons,
  quiz,
}

enum LessonStatus { notStarted, inProgress, completed }

class LessonProgress extends Equatable {
  final String lessonId;
  final LearnQuranModuleType moduleType;
  final LessonStatus status;
  final int score;
  final DateTime? lastAttemptedAt;
  final int timesCompleted;

  const LessonProgress({
    required this.lessonId,
    required this.moduleType,
    this.status = LessonStatus.notStarted,
    this.score = 0,
    this.lastAttemptedAt,
    this.timesCompleted = 0,
  });

  LessonProgress copyWith({
    LessonStatus? status,
    int? score,
    DateTime? lastAttemptedAt,
    int? timesCompleted,
  }) =>
      LessonProgress(
        lessonId: lessonId,
        moduleType: moduleType,
        status: status ?? this.status,
        score: score ?? this.score,
        lastAttemptedAt: lastAttemptedAt ?? this.lastAttemptedAt,
        timesCompleted: timesCompleted ?? this.timesCompleted,
      );

  @override
  List<Object?> get props => [lessonId, moduleType, status, score, lastAttemptedAt, timesCompleted];
}
