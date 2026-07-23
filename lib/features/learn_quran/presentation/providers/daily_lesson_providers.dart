import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/daily_lesson_plan.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/repositories/learn_quran_repository.dart';
import '../screens/pronunciation_practice_screen.dart' show pronunciationLessonId;
import 'alphabet_providers.dart' show alphabetLessonId;
import 'harakat_providers.dart' show harakatLessonId;
import 'reading_providers.dart' show readingLessonId;
import 'tajweed_providers.dart' show tajweedLessonId;

/// Fixed rotation over the modules that have a working screen today. Picked
/// deterministically from the day of year so every learner gets the same
/// "lesson of the day" on a given date, and it stays stable across app
/// restarts within the same day.
const List<LearnQuranModuleType> _kDailyRotation = [
  LearnQuranModuleType.alphabet,
  LearnQuranModuleType.letterShapes,
  LearnQuranModuleType.harakat,
  LearnQuranModuleType.joiningLetters,
  LearnQuranModuleType.tajweed,
  LearnQuranModuleType.pronunciation,
  LearnQuranModuleType.interactiveReading,
  LearnQuranModuleType.surahs,
];

const int kDailyLessonXp = 15;

bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String dailyLessonId(DateTime date) =>
    'daily_${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class DailyLessonPlanNotifier extends Notifier<DailyLessonPlan> {
  @override
  DailyLessonPlan build() {
    final repository = ref.watch(learnQuranRepositoryProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final existing = repository.getTodaysLessonPlan();
    if (existing != null && _isSameDay(existing.date, today)) {
      return existing;
    }

    final plan = _generatePlan(repository, today);
    // Fire-and-forget: persisting today's freshly-picked plan so a restart
    // later today returns the same plan instead of re-rolling it.
    repository.saveTodaysLessonPlan(plan);
    return plan;
  }

  DailyLessonPlan _generatePlan(LearnQuranRepository repository, DateTime today) {
    final dayOfYear = today.difference(DateTime(today.year, 1, 1)).inDays;
    final moduleType = _kDailyRotation[dayOfYear % _kDailyRotation.length];
    return DailyLessonPlan(
      date: today,
      moduleType: moduleType,
      lessonRefId: _pickLessonRefId(repository, moduleType),
    );
  }

  String _pickLessonRefId(LearnQuranRepository repository, LearnQuranModuleType moduleType) {
    switch (moduleType) {
      case LearnQuranModuleType.alphabet:
        return _firstIncomplete(repository, LearnQuranModuleType.alphabet,
            repository.getAllLetters().map((l) => l.id).toList(), alphabetLessonId);
      case LearnQuranModuleType.harakat:
        return _firstIncomplete(repository, LearnQuranModuleType.harakat,
            repository.getAllHarakat().map((h) => h.id).toList(), harakatLessonId);
      case LearnQuranModuleType.tajweed:
        return _firstIncomplete(repository, LearnQuranModuleType.tajweed,
            repository.getAllTajweedRules().map((r) => r.id).toList(), tajweedLessonId);
      case LearnQuranModuleType.pronunciation:
        return _firstIncomplete(repository, LearnQuranModuleType.pronunciation,
            repository.getAllLetters().map((l) => l.id).toList(), pronunciationLessonId);
      case LearnQuranModuleType.interactiveReading:
        return _firstIncomplete(repository, LearnQuranModuleType.interactiveReading,
            repository.getAllReadingPassages().map((p) => p.id).toList(), readingLessonId);
      case LearnQuranModuleType.surahs:
        final surahs = repository.getAllSurahLessons();
        return surahs.isEmpty ? '' : surahs.first.id;
      case LearnQuranModuleType.letterShapes:
      case LearnQuranModuleType.joiningLetters:
      case LearnQuranModuleType.practice:
      case LearnQuranModuleType.dailyLessons:
      case LearnQuranModuleType.quiz:
        return moduleType.name;
    }
  }

  String _firstIncomplete(
    LearnQuranRepository repository,
    LearnQuranModuleType moduleType,
    List<String> ids,
    String Function(String) lessonIdOf,
  ) {
    if (ids.isEmpty) return '';
    final progress = {for (final p in repository.getLessonProgress(moduleType)) p.lessonId: p};
    for (final id in ids) {
      if (progress[lessonIdOf(id)]?.status != LessonStatus.completed) return id;
    }
    return ids.first;
  }

  Future<void> markCompleted() async {
    if (state.completed) return;
    final repository = ref.read(learnQuranRepositoryProvider);
    final updated = state.copyWith(completed: true);
    await repository.saveTodaysLessonPlan(updated);
    state = updated;
  }
}

final todaysLessonPlanProvider =
    NotifierProvider<DailyLessonPlanNotifier, DailyLessonPlan>(DailyLessonPlanNotifier.new);
