import '../entities/arabic_letter.dart';
import '../entities/daily_lesson_plan.dart';
import '../entities/harakat_mark.dart';
import '../entities/learner_stats.dart';
import '../entities/lesson_progress.dart';
import '../entities/letter_joining_example.dart';
import '../entities/practice_stats.dart';
import '../entities/quiz_result.dart';
import '../entities/reading_passage.dart';
import '../entities/surah_lesson.dart';
import '../entities/tajweed_rule.dart';

/// Contract for the Learn Quran feature. Static seed data (letters,
/// harakat, tajweed rules, reading passages, surah lessons, joining
/// examples) is never persisted — only progress/stats/quiz-results/practice-
/// stats live in Hive. Every module reuses [getLessonProgress] /
/// [saveLessonProgress] / [recordLessonCompletion] keyed by its own
/// [LearnQuranModuleType] — no new repository methods should be needed for
/// that shared XP/streak system.
abstract class LearnQuranRepository {
  List<ArabicLetter> getAllLetters();
  ArabicLetter? getLetterById(String id);

  List<HarakatMark> getAllHarakat();
  HarakatMark? getHarakatById(String id);

  List<LetterJoiningExample> getAllJoiningExamples();

  List<TajweedRule> getAllTajweedRules();
  TajweedRule? getTajweedRuleById(String id);

  List<ReadingPassage> getAllReadingPassages();

  List<SurahLesson> getAllSurahLessons();
  SurahLesson? getSurahLessonById(String id);

  List<LessonProgress> getLessonProgress(LearnQuranModuleType moduleType);
  List<LessonProgress> getAllLessonProgress();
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

  PracticeStats getPracticeStats();
  Future<void> updatePracticeStats(PracticeStats stats);

  List<QuizResult> getQuizResults();
  Future<void> saveQuizResult(QuizResult result);

  DailyLessonPlan? getTodaysLessonPlan();
  Future<void> saveTodaysLessonPlan(DailyLessonPlan plan);
}
