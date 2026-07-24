import 'package:equatable/equatable.dart';

import 'lesson_progress.dart';

class DailyLessonPlan extends Equatable {
  final DateTime date;
  final LearnQuranModuleType moduleType;
  final String lessonRefId;
  final int estimatedMinutes;
  final bool completed;

  const DailyLessonPlan({
    required this.date,
    required this.moduleType,
    required this.lessonRefId,
    this.estimatedMinutes = 5,
    this.completed = false,
  });

  DailyLessonPlan copyWith({bool? completed}) => DailyLessonPlan(
        date: date,
        moduleType: moduleType,
        lessonRefId: lessonRefId,
        estimatedMinutes: estimatedMinutes,
        completed: completed ?? this.completed,
      );

  @override
  List<Object?> get props => [date, moduleType, lessonRefId, estimatedMinutes, completed];
}
