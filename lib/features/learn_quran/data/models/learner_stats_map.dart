import '../../domain/entities/learner_stats.dart';

/// Untyped `Map<String, dynamic>` <-> [LearnerStats] conversion, matching the
/// rest of the app's convention of storing plain maps in Hive boxes without
/// TypeAdapter codegen.
extension LearnerStatsMap on LearnerStats {
  Map<String, dynamic> toMap() => {
        'totalXp': totalXp,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'lastActivityDate': lastActivityDate?.toIso8601String(),
        'completedLessonIds': completedLessonIds,
      };

  static LearnerStats fromMap(Map<dynamic, dynamic> map) => LearnerStats(
        totalXp: map['totalXp'] as int? ?? 0,
        currentStreak: map['currentStreak'] as int? ?? 0,
        longestStreak: map['longestStreak'] as int? ?? 0,
        lastActivityDate: map['lastActivityDate'] == null ? null : DateTime.parse(map['lastActivityDate'] as String),
        completedLessonIds: (map['completedLessonIds'] as List?)?.cast<String>() ?? const [],
      );
}
