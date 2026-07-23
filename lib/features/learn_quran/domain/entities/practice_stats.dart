import 'package:equatable/equatable.dart';

/// Simple session-level aggregate for Module 9 (Practice Mode). No
/// automated pronunciation scoring exists — [lastSelfRatings] just tallies
/// how the learner self-rated ("Needs work" / "Good" / "Great") their most
/// recent session, by-ear only.
class PracticeStats extends Equatable {
  final int practiceSessionsCompleted;
  final int needsWorkCount;
  final int goodCount;
  final int greatCount;

  const PracticeStats({
    this.practiceSessionsCompleted = 0,
    this.needsWorkCount = 0,
    this.goodCount = 0,
    this.greatCount = 0,
  });

  PracticeStats copyWith({
    int? practiceSessionsCompleted,
    int? needsWorkCount,
    int? goodCount,
    int? greatCount,
  }) =>
      PracticeStats(
        practiceSessionsCompleted: practiceSessionsCompleted ?? this.practiceSessionsCompleted,
        needsWorkCount: needsWorkCount ?? this.needsWorkCount,
        goodCount: goodCount ?? this.goodCount,
        greatCount: greatCount ?? this.greatCount,
      );

  @override
  List<Object?> get props => [practiceSessionsCompleted, needsWorkCount, goodCount, greatCount];
}
