import '../../domain/entities/lesson_progress.dart';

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
