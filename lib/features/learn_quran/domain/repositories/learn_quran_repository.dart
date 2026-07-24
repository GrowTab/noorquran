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
