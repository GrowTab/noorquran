import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/reading_passage.dart';

final allReadingPassagesProvider =
    Provider<List<ReadingPassage>>((ref) => ref.watch(learnQuranRepositoryProvider).getAllReadingPassages());

final readingProgressProvider = Provider<Map<String, LessonProgress>>((ref) {
  final progress = ref.watch(learnQuranRepositoryProvider).getLessonProgress(LearnQuranModuleType.interactiveReading);
  return {for (final p in progress) p.lessonId: p};
});

const int kReadingLessonXp = 10;

String readingLessonId(String passageId) => 'reading_$passageId';
