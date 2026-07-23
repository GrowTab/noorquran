import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/tajweed_rule.dart';

final allTajweedRulesProvider =
    Provider<List<TajweedRule>>((ref) => ref.watch(learnQuranRepositoryProvider).getAllTajweedRules());

final tajweedProgressProvider = Provider<Map<String, LessonProgress>>((ref) {
  final progress = ref.watch(learnQuranRepositoryProvider).getLessonProgress(LearnQuranModuleType.tajweed);
  return {for (final p in progress) p.lessonId: p};
});

const int kTajweedLessonXp = 15;

String tajweedLessonId(String ruleId) => 'tajweed_$ruleId';
