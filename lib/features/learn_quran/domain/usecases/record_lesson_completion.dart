import '../entities/lesson_progress.dart';
import '../repositories/learn_quran_repository.dart';

class RecordLessonCompletion {
  final LearnQuranRepository repository;

  const RecordLessonCompletion(this.repository);

  Future<void> call(String lessonId, LearnQuranModuleType moduleType, {int xpEarned = 0}) =>
      repository.recordLessonCompletion(lessonId, moduleType, xpEarned: xpEarned);
}
