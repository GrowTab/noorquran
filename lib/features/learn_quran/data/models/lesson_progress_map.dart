import '../../domain/entities/lesson_progress.dart';

/// Untyped `Map<String, dynamic>` <-> [LessonProgress] conversion, matching
/// the rest of the app's convention of storing plain maps in Hive boxes
/// without TypeAdapter codegen.
extension LessonProgressMap on LessonProgress {
  Map<String, dynamic> toMap() => {
        'lessonId': lessonId,
        'moduleType': moduleType.name,
        'status': status.name,
        'score': score,
        'lastAttemptedAt': lastAttemptedAt?.toIso8601String(),
        'timesCompleted': timesCompleted,
      };

  static LessonProgress fromMap(Map<dynamic, dynamic> map) => LessonProgress(
        lessonId: map['lessonId'] as String,
        moduleType: LearnQuranModuleType.values.byName(map['moduleType'] as String),
        status: LessonStatus.values.byName(map['status'] as String),
        score: map['score'] as int? ?? 0,
        lastAttemptedAt: map['lastAttemptedAt'] == null ? null : DateTime.parse(map['lastAttemptedAt'] as String),
        timesCompleted: map['timesCompleted'] as int? ?? 0,
      );
}
