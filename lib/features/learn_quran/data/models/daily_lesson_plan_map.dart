import '../../domain/entities/daily_lesson_plan.dart';
import '../../domain/entities/lesson_progress.dart';

/// Untyped `Map<String, dynamic>` <-> [DailyLessonPlan] conversion, matching
/// the rest of the app's convention of storing plain maps in Hive boxes
/// without TypeAdapter codegen.
extension DailyLessonPlanMap on DailyLessonPlan {
  Map<String, dynamic> toMap() => {
        'date': date.toIso8601String(),
        'moduleType': moduleType.name,
        'lessonRefId': lessonRefId,
        'estimatedMinutes': estimatedMinutes,
        'completed': completed,
      };

  static DailyLessonPlan fromMap(Map<dynamic, dynamic> map) => DailyLessonPlan(
        date: DateTime.parse(map['date'] as String),
        moduleType: LearnQuranModuleType.values.byName(map['moduleType'] as String),
        lessonRefId: map['lessonRefId'] as String,
        estimatedMinutes: map['estimatedMinutes'] as int? ?? 5,
        completed: map['completed'] as bool? ?? false,
      );
}
