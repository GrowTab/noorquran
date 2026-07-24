import 'entities/achievement.dart';
import 'entities/achievement_context.dart';

/// All achievements the app currently tracks. Each is a pure function of
/// [AchievementContext] so evaluation never needs a database round-trip.
final List<AchievementDefinition> kAchievementDefinitions = [
  AchievementDefinition(
    id: 'first_ayah',
    title: 'First Steps',
    description: 'Read your first Ayah.',
    isUnlocked: (c) => c.totalAyahsRead >= 1,
  ),
  AchievementDefinition(
    id: 'hundred_ayahs',
    title: '100 Ayahs',
    description: 'Read 100 distinct Ayahs.',
    isUnlocked: (c) => c.totalAyahsRead >= 100,
  ),
  AchievementDefinition(
    id: 'thousand_ayahs',
    title: '1000 Ayahs',
    description: 'Read 1,000 distinct Ayahs.',
    isUnlocked: (c) => c.totalAyahsRead >= 1000,
  ),
  AchievementDefinition(
    id: 'completed_quran',
    title: 'Khatm-ul-Quran',
    description: 'Completed the entire Quran.',
    isUnlocked: (c) => c.completionPercentage >= 1,
  ),
  AchievementDefinition(
    id: 'first_juz',
    title: 'First Juz',
    description: 'Completed your first Juz.',
    isUnlocked: (c) => c.lastCompletedJuz != null,
  ),
  AchievementDefinition(
    id: 'streak_7',
    title: '7-Day Streak',
    description: 'Read the Quran 7 days in a row.',
    isUnlocked: (c) => c.longestStreak >= 7,
  ),
  AchievementDefinition(
    id: 'streak_30',
    title: '30-Day Streak',
    description: 'Read the Quran 30 days in a row.',
    isUnlocked: (c) => c.longestStreak >= 30,
  ),
  AchievementDefinition(
    id: 'first_bookmark',
    title: 'Bookworm',
    description: 'Saved your first bookmark.',
    isUnlocked: (c) => c.bookmarkCount >= 1,
  ),
  AchievementDefinition(
    id: 'first_note',
    title: 'Reflections',
    description: 'Wrote your first note.',
    isUnlocked: (c) => c.noteCount >= 1,
  ),
  AchievementDefinition(
    id: 'first_collection_ayah',
    title: 'Curator',
    description: 'Added an Ayah to a collection.',
    isUnlocked: (c) => c.collectionAyahCount >= 1,
  ),
  AchievementDefinition(
    id: 'first_memorized',
    title: 'Hifz Journey',
    description: 'Marked your first Ayah as memorized.',
    isUnlocked: (c) => c.memorizedAyahCount >= 1,
  ),
  AchievementDefinition(
    id: 'plan_completed',
    title: 'Plan Complete',
    description: 'Finished a memorization plan.',
    isUnlocked: (c) => c.hasCompletedAMemorizationPlan,
  ),
  AchievementDefinition(
    id: 'first_share',
    title: 'Spread the Light',
    description: 'Shared a verse for the first time.',
    isUnlocked: (c) => c.hasSharedAVerse,
  ),
  AchievementDefinition(
    id: 'learn_first_lesson',
    title: 'First Lesson',
    description: 'Completed your first Learn Quran lesson.',
    isUnlocked: (c) => c.learnQuranLessonsCompleted >= 1,
  ),
  AchievementDefinition(
    id: 'learn_ten_lessons',
    title: 'Dedicated Learner',
    description: 'Completed 10 Learn Quran lessons.',
    isUnlocked: (c) => c.learnQuranLessonsCompleted >= 10,
  ),
  AchievementDefinition(
    id: 'learn_fifty_lessons',
    title: 'Quran Scholar in the Making',
    description: 'Completed 50 Learn Quran lessons.',
    isUnlocked: (c) => c.learnQuranLessonsCompleted >= 50,
  ),
  AchievementDefinition(
    id: 'learn_streak_7',
    title: 'Learning Streak',
    description: 'Kept a 7-day Learn Quran streak.',
    isUnlocked: (c) => c.learnQuranLongestStreak >= 7,
  ),
  AchievementDefinition(
    id: 'learn_xp_500',
    title: 'Rising Reciter',
    description: 'Earned 500 XP in Learn Quran.',
    isUnlocked: (c) => c.learnQuranXp >= 500,
  ),
  AchievementDefinition(
    id: 'learn_perfect_quiz',
    title: 'Perfect Score',
    description: 'Answered every question correctly in a Learn Quran quiz.',
    isUnlocked: (c) => c.perfectQuizCount >= 1,
  ),
];
