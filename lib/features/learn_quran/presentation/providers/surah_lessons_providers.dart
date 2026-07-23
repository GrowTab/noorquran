import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/surah_lesson.dart';

final allSurahLessonsProvider =
    Provider<List<SurahLesson>>((ref) => ref.watch(learnQuranRepositoryProvider).getAllSurahLessons());

final surahLessonsProgressProvider = Provider<Map<String, LessonProgress>>((ref) {
  final progress = ref.watch(learnQuranRepositoryProvider).getLessonProgress(LearnQuranModuleType.surahs);
  return {for (final p in progress) p.lessonId: p};
});

const int kSurahLineLessonXp = 10;

String surahLineLessonId(String surahId, String lineId) => 'surah_${surahId}_$lineId';
