import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/learner_stats.dart';
import '../../domain/entities/lesson_progress.dart';

/// XP/streak/level snapshot for the Learn Quran dashboard header.
final learnerStatsProvider = Provider<LearnerStats>((ref) => ref.watch(getLearnerStatsProvider).call());

/// Per-module progress list, used to render each module card's completion
/// state on the dashboard. Any module without a working screen yet simply
/// returns an empty list (no progress has ever been recorded for it).
final moduleProgressProvider =
    Provider.family<List<LessonProgress>, LearnQuranModuleType>((ref, moduleType) {
  return ref.watch(learnQuranRepositoryProvider).getLessonProgress(moduleType);
});
