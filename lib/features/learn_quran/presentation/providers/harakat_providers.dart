import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/harakat_mark.dart';
import '../../domain/entities/lesson_progress.dart';

final allHarakatProvider = Provider<List<HarakatMark>>((ref) => ref.watch(learnQuranRepositoryProvider).getAllHarakat());

final harakatProgressProvider = Provider<Map<String, LessonProgress>>((ref) {
  final progress = ref.watch(learnQuranRepositoryProvider).getLessonProgress(LearnQuranModuleType.harakat);
  return {for (final p in progress) p.lessonId: p};
});

const int kHarakatLessonXp = 10;

String harakatLessonId(String harakatId) => 'harakat_$harakatId';
