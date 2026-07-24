import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/learner_stats.dart';
import '../../domain/entities/lesson_progress.dart';

final learnerStatsProvider = Provider<LearnerStats>((ref) => ref.watch(getLearnerStatsProvider).call());

final moduleProgressProvider =
    Provider.family<List<LessonProgress>, LearnQuranModuleType>((ref, moduleType) {
  return ref.watch(learnQuranRepositoryProvider).getLessonProgress(moduleType);
});
