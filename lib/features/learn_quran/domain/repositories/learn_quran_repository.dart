import '../entities/arabic_letter.dart';
import '../entities/learner_stats.dart';
import '../entities/lesson_progress.dart';

/// Contract for the Learn Quran feature. Letters are static seed data (no
/// network); progress and stats are persisted locally. Every future
/// submodule (Harakat, Tajweed, Quiz, ...) reuses [getLessonProgress] /
/// [saveLessonProgress] / [recordLessonCompletion] keyed by its own
/// [LearnQuranModuleType] — no new repository methods should be needed for
/// them.
abstract class LearnQuranRepository {
  List<ArabicLetter> getAllLetters();
  ArabicLetter? getLetterById(String id);

  List<LessonProgress> getLessonProgress(LearnQuranModuleType moduleType);
  Future<void> saveLessonProgress(LessonProgress progress);

  LearnerStats getLearnerStats();
  Future<void> updateLearnerStats(LearnerStats stats);

  /// Marks [lessonId] (in [moduleType]) as completed, awarding [xpEarned]
  /// XP, and updates both [LessonProgress] and [LearnerStats] — including
  /// streak logic — in one call:
  /// - if [LearnerStats.lastActivityDate] was yesterday: streak +1
  /// - if the gap is more than one day: streak resets to 1
  /// - if already recorded today: streak is left unchanged (no-op on streak)
  Future<void> recordLessonCompletion(
    String lessonId,
    LearnQuranModuleType moduleType, {
    int xpEarned = 0,
  });
}
