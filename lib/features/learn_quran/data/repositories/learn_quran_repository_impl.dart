import 'package:hive/hive.dart';

import '../../domain/entities/arabic_letter.dart';
import '../../domain/entities/learner_stats.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/repositories/learn_quran_repository.dart';
import '../datasources/arabic_letters_local_datasource.dart';
import '../models/learner_stats_map.dart';
import '../models/lesson_progress_map.dart';

class LearnQuranRepositoryImpl implements LearnQuranRepository {
  static const String _lessonProgressKey = 'lesson_progress';
  static const String _learnerStatsKey = 'learner_stats';

  final ArabicLettersLocalDataSource lettersDataSource;
  final Box learnQuranBox;

  const LearnQuranRepositoryImpl(this.lettersDataSource, this.learnQuranBox);

  @override
  List<ArabicLetter> getAllLetters() => lettersDataSource.getAllLetters();

  @override
  ArabicLetter? getLetterById(String id) {
    for (final letter in lettersDataSource.getAllLetters()) {
      if (letter.id == id) return letter;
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
}
