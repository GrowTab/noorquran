import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';

/// Progress for every Letter Shapes lesson attempted so far, keyed by
/// letter id.
final letterShapesProgressProvider = Provider<Map<String, LessonProgress>>((ref) {
  final repository = ref.watch(learnQuranRepositoryProvider);
  final progress = repository.getLessonProgress(LearnQuranModuleType.letterShapes);
  return {for (final p in progress) p.lessonId: p};
});

const int kLetterShapesLessonXp = 10;

String letterShapesLessonId(String letterId) => 'letterShapes_$letterId';
