import 'package:hive/hive.dart';

import '../../domain/entities/arabic_letter.dart';
import '../../domain/entities/daily_lesson_plan.dart';
import '../../domain/entities/harakat_mark.dart';
import '../../domain/entities/learner_stats.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/letter_joining_example.dart';
import '../../domain/entities/practice_stats.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/reading_passage.dart';
import '../../domain/entities/surah_lesson.dart';
import '../../domain/entities/tajweed_rule.dart';
import '../../domain/repositories/learn_quran_repository.dart';
import '../datasources/arabic_letters_local_datasource.dart';
import '../datasources/harakat_local_datasource.dart';
import '../datasources/letter_joining_local_datasource.dart';
import '../datasources/reading_passages_local_datasource.dart';
import '../datasources/surah_lessons_local_datasource.dart';
import '../datasources/tajweed_local_datasource.dart';
import '../models/daily_lesson_plan_map.dart';
import '../models/learner_stats_map.dart';
import '../models/lesson_progress_map.dart';
import '../models/practice_stats_map.dart';
import '../models/quiz_result_map.dart';

class LearnQuranRepositoryImpl implements LearnQuranRepository {
  static const String _lessonProgressKey = 'lesson_progress';
  static const String _learnerStatsKey = 'learner_stats';
  static const String _practiceStatsKey = 'practice_stats';
  static const String _quizResultsKey = 'quiz_results';
  static const String _dailyLessonPlanKey = 'daily_lesson_plan';

  final ArabicLettersLocalDataSource lettersDataSource;
  final HarakatLocalDataSource harakatDataSource;
  final LetterJoiningLocalDataSource joiningDataSource;
  final TajweedLocalDataSource tajweedDataSource;
  final ReadingPassagesLocalDataSource readingPassagesDataSource;
  final SurahLessonsLocalDataSource surahLessonsDataSource;
  final Box learnQuranBox;

  const LearnQuranRepositoryImpl(
    this.lettersDataSource,
    this.harakatDataSource,
    this.joiningDataSource,
    this.tajweedDataSource,
    this.readingPassagesDataSource,
    this.surahLessonsDataSource,
    this.learnQuranBox,
  );

  @override
  List<ArabicLetter> getAllLetters() => lettersDataSource.getAllLetters();

  @override
  ArabicLetter? getLetterById(String id) {
    for (final letter in lettersDataSource.getAllLetters()) {
      if (letter.id == id) return letter;
    }
    return null;
  }

  @override
  List<HarakatMark> getAllHarakat() => harakatDataSource.getAllHarakat();

  @override
  HarakatMark? getHarakatById(String id) {
    for (final mark in harakatDataSource.getAllHarakat()) {
      if (mark.id == id) return mark;
    }
    return null;
  }

  @override
  List<LetterJoiningExample> getAllJoiningExamples() => joiningDataSource.getAllExamples();

  @override
  List<TajweedRule> getAllTajweedRules() => tajweedDataSource.getAllRules();

  @override
  TajweedRule? getTajweedRuleById(String id) {
    for (final rule in tajweedDataSource.getAllRules()) {
      if (rule.id == id) return rule;
    }
    return null;
  }

  @override
  List<ReadingPassage> getAllReadingPassages() => readingPassagesDataSource.getAllPassages();

  @override
  List<SurahLesson> getAllSurahLessons() => surahLessonsDataSource.getAllSurahs();

  @override
  SurahLesson? getSurahLessonById(String id) {
    for (final surah in surahLessonsDataSource.getAllSurahs()) {
      if (surah.id == id) return surah;
    }
    return null;
  }

  Map<String, LessonProgress> _readAllProgress() {
    final raw = learnQuranBox.get(_lessonProgressKey) as Map<dynamic, dynamic>?;
    if (raw == null) return {};
    return raw.map(
      (key, value) => MapEntry(key as String, LessonProgressMap.fromMap(value as Map<dynamic, dynamic>)),
    );
  }

  Future<void> _writeAllProgress(Map<String, LessonProgress> progress) => learnQuranBox.put(
        _lessonProgressKey,
        progress.map((key, value) => MapEntry(key, value.toMap())),
      );

  @override
  List<LessonProgress> getLessonProgress(LearnQuranModuleType moduleType) {
    return _readAllProgress().values.where((p) => p.moduleType == moduleType).toList();
  }

  @override
  List<LessonProgress> getAllLessonProgress() => _readAllProgress().values.toList();

  @override
  Future<void> saveLessonProgress(LessonProgress progress) async {
    final all = _readAllProgress();
    all[progress.lessonId] = progress;
    await _writeAllProgress(all);
  }

  @override
  LearnerStats getLearnerStats() {
    final raw = learnQuranBox.get(_learnerStatsKey) as Map<dynamic, dynamic>?;
    if (raw == null) return const LearnerStats();
    return LearnerStatsMap.fromMap(raw);
  }

  @override
  Future<void> updateLearnerStats(LearnerStats stats) => learnQuranBox.put(_learnerStatsKey, stats.toMap());

  @override
  Future<void> recordLessonCompletion(
    String lessonId,
    LearnQuranModuleType moduleType, {
    int xpEarned = 0,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // --- Lesson progress ---
    final allProgress = _readAllProgress();
    final existing = allProgress[lessonId];
    final updated = (existing ?? LessonProgress(lessonId: lessonId, moduleType: moduleType)).copyWith(
      status: LessonStatus.completed,
      lastAttemptedAt: now,
      timesCompleted: (existing?.timesCompleted ?? 0) + 1,
    );
    allProgress[lessonId] = updated;
    await _writeAllProgress(allProgress);

    // --- Learner stats + streak logic ---
    final stats = getLearnerStats();
    final lastActivity = stats.lastActivityDate;
    final lastActivityDay = lastActivity == null ? null : DateTime(lastActivity.year, lastActivity.month, lastActivity.day);
    final dayGap = lastActivityDay == null ? null : today.difference(lastActivityDay).inDays;

    int newStreak;
    if (dayGap == null) {
      newStreak = 1;
    } else if (dayGap == 0) {
      newStreak = stats.currentStreak == 0 ? 1 : stats.currentStreak;
    } else if (dayGap == 1) {
      newStreak = stats.currentStreak + 1;
    } else {
      newStreak = 1;
    }

    final completedIds = {...stats.completedLessonIds, lessonId}.toList();

    final newStats = stats.copyWith(
      totalXp: stats.totalXp + xpEarned,
      currentStreak: newStreak,
      longestStreak: newStreak > stats.longestStreak ? newStreak : stats.longestStreak,
      lastActivityDate: now,
      completedLessonIds: completedIds,
    );
    await updateLearnerStats(newStats);
  }

  @override
  PracticeStats getPracticeStats() {
    final raw = learnQuranBox.get(_practiceStatsKey) as Map<dynamic, dynamic>?;
    if (raw == null) return const PracticeStats();
    return PracticeStatsMap.fromMap(raw);
  }

  @override
  Future<void> updatePracticeStats(PracticeStats stats) => learnQuranBox.put(_practiceStatsKey, stats.toMap());

  @override
  List<QuizResult> getQuizResults() {
    final raw = learnQuranBox.get(_quizResultsKey) as List<dynamic>?;
    if (raw == null) return [];
    return raw.map((e) => QuizResultMap.fromMap(e as Map<dynamic, dynamic>)).toList();
  }

  @override
  Future<void> saveQuizResult(QuizResult result) async {
    final all = getQuizResults()..add(result);
    await learnQuranBox.put(_quizResultsKey, all.map((r) => r.toMap()).toList());
  }

  @override
  DailyLessonPlan? getTodaysLessonPlan() {
    final raw = learnQuranBox.get(_dailyLessonPlanKey) as Map<dynamic, dynamic>?;
    if (raw == null) return null;
    return DailyLessonPlanMap.fromMap(raw);
  }

  @override
  Future<void> saveTodaysLessonPlan(DailyLessonPlan plan) =>
      learnQuranBox.put(_dailyLessonPlanKey, plan.toMap());
}
