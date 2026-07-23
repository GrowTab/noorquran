import 'package:equatable/equatable.dart';

/// Snapshot of cross-feature stats needed to evaluate which achievements
/// are unlocked. Built in the presentation layer from Reading Progress,
/// Hifz, Bookmarks, Notes, and Collections state.
class AchievementContext extends Equatable {
  final int totalAyahsRead;
  final double completionPercentage;
  final int currentStreak;
  final int longestStreak;
  final int? lastCompletedJuz;
  final int bookmarkCount;
  final int noteCount;
  final int collectionAyahCount;
  final int memorizedAyahCount;
  final bool hasCompletedAMemorizationPlan;
  final bool hasSharedAVerse;

  const AchievementContext({
    this.totalAyahsRead = 0,
    this.completionPercentage = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastCompletedJuz,
    this.bookmarkCount = 0,
    this.noteCount = 0,
    this.collectionAyahCount = 0,
    this.memorizedAyahCount = 0,
    this.hasCompletedAMemorizationPlan = false,
    this.hasSharedAVerse = false,
  });

  @override
  List<Object?> get props => [
        totalAyahsRead,
        completionPercentage,
        currentStreak,
        longestStreak,
        lastCompletedJuz,
        bookmarkCount,
        noteCount,
        collectionAyahCount,
        memorizedAyahCount,
        hasCompletedAMemorizationPlan,
        hasSharedAVerse,
      ];
}
