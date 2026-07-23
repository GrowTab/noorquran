import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';

/// Persists only the first-unlocked timestamp per achievement id — whether
/// an achievement *is* unlocked is always recomputed live from other
/// features' state via [AchievementContext].
abstract class AchievementsRepository {
  Map<String, DateTime> getUnlockedAt();

  Future<Either<Failure, Unit>> recordUnlock(String achievementId, DateTime unlockedAt);

  bool getHasSharedVerse();

  Future<Either<Failure, Unit>> markVerseShared();
}
