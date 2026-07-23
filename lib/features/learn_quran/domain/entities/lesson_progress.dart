import 'package:equatable/equatable.dart';

/// Every planned "Learn Quran" submodule, in product order. Only [alphabet]
/// has a working screen today — the rest are placeholders so progress
/// tracking, routing, and the dashboard can be built out module-by-module
/// without reshaping this enum later.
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

/// The generic unit of progress every module (Alphabet today, Harakat/
/// Tajweed/Quiz/etc. later) records one of per lesson. Kept module-agnostic
/// on purpose — [lessonId] is just a string key namespaced per module (e.g.
/// `alphabet_<letterId>`) so no schema change is needed as new modules land.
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
