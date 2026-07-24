import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../collections/presentation/providers/collection_providers.dart';
import '../../../hifz/presentation/providers/hifz_providers.dart';
import '../../../learn_quran/data/learn_quran_di.dart';
import '../../../notes/presentation/providers/note_providers.dart';
import '../../../reading_progress/presentation/providers/reading_progress_providers.dart';
import '../../data/achievements_di.dart';
import '../../domain/achievement_definitions.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/entities/achievement_context.dart';

/// Combines Reading Progress, Hifz, Bookmarks, Notes, and Collections state
/// into the flat snapshot achievement rules are evaluated against.
final achievementContextProvider = Provider<AchievementContext>((ref) {
  final readingStats = ref.watch(readingStatsProvider);
  final bookmarks = ref.watch(bookmarksNotifierProvider);
  final notes = ref.watch(notesNotifierProvider);
  final collections = ref.watch(collectionsNotifierProvider);
  final memorized = ref.watch(memorizedAyahsProvider);
  final plans = ref.watch(memorizationPlansProvider);
  final hasSharedVerse = ref.watch(hasSharedVerseProvider);
  final learnQuranStats = ref.watch(learnQuranRepositoryProvider).getLearnerStats();
  final learnQuranQuizResults = ref.watch(learnQuranRepositoryProvider).getQuizResults();

  final collectionAyahCount = collections.fold<int>(0, (sum, c) => sum + c.ayahs.length);
  final hasCompletedPlan = plans.any((plan) => ref.watch(planProgressProvider(plan)) >= 1);
  final perfectQuizCount =
      learnQuranQuizResults.where((r) => r.totalQuestions > 0 && r.score == r.totalQuestions).length;

  return AchievementContext(
    totalAyahsRead: readingStats.totalAyahsRead,
    completionPercentage: readingStats.completionPercentage,
    currentStreak: readingStats.currentStreak,
    longestStreak: readingStats.longestStreak,
    lastCompletedJuz: readingStats.lastCompletedJuz,
    bookmarkCount: bookmarks.length,
    noteCount: notes.length,
    collectionAyahCount: collectionAyahCount,
    memorizedAyahCount: memorized.length,
    hasCompletedAMemorizationPlan: hasCompletedPlan,
    hasSharedAVerse: hasSharedVerse,
    learnQuranLessonsCompleted: learnQuranStats.completedLessonIds.length,
    learnQuranXp: learnQuranStats.totalXp,
    learnQuranLongestStreak: learnQuranStats.longestStreak,
    perfectQuizCount: perfectQuizCount,
  );
});

final hasSharedVerseProvider = Provider<bool>((ref) {
  return ref.watch(achievementsRepositoryProvider).getHasSharedVerse();
});

/// Every achievement, evaluated live against [achievementContextProvider]
/// and enriched with the persisted first-unlocked timestamp (if recorded).
class AchievementsNotifier extends Notifier<List<Achievement>> {
  @override
  List<Achievement> build() {
    final context = ref.watch(achievementContextProvider);
    final unlockedAt = ref.watch(getUnlockedAtProvider).call();

    return [
      for (final definition in kAchievementDefinitions)
        Achievement(
          definition: definition,
          unlocked: definition.isUnlocked(context),
          unlockedAt: unlockedAt[definition.id],
        ),
    ];
  }

  /// Persists the unlock timestamp for any achievement that is newly met
  /// but not yet recorded. Call this from the UI (not during build) —
  /// e.g. once when the Achievements screen opens.
  Future<void> syncUnlocks() async {
    final now = DateTime.now();
    final unlockedAt = ref.read(getUnlockedAtProvider).call();
    for (final achievement in state) {
      if (achievement.unlocked && !unlockedAt.containsKey(achievement.definition.id)) {
        await ref.read(recordUnlockProvider).call(achievement.definition.id, now);
      }
    }
    ref.invalidateSelf();
  }
}

final achievementsProvider = NotifierProvider<AchievementsNotifier, List<Achievement>>(AchievementsNotifier.new);

/// Call after a verse is successfully shared, so the "Spread the Light"
/// achievement can unlock.
final markVerseSharedActionProvider = Provider((ref) => () => ref.read(markVerseSharedProvider).call());
