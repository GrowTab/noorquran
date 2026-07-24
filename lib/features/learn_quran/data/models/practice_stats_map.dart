import '../../domain/entities/practice_stats.dart';

extension PracticeStatsMap on PracticeStats {
  Map<String, dynamic> toMap() => {
        'practiceSessionsCompleted': practiceSessionsCompleted,
        'needsWorkCount': needsWorkCount,
        'goodCount': goodCount,
        'greatCount': greatCount,
      };

  static PracticeStats fromMap(Map<dynamic, dynamic> map) => PracticeStats(
        practiceSessionsCompleted: map['practiceSessionsCompleted'] as int? ?? 0,
        needsWorkCount: map['needsWorkCount'] as int? ?? 0,
        goodCount: map['goodCount'] as int? ?? 0,
        greatCount: map['greatCount'] as int? ?? 0,
      );
}
