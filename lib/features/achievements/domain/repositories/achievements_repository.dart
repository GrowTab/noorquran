import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';

abstract class AchievementsRepository {
  Map<String, DateTime> getUnlockedAt();

  Future<Either<Failure, Unit>> recordUnlock(String achievementId, DateTime unlockedAt);

  bool getHasSharedVerse();

  Future<Either<Failure, Unit>> markVerseShared();
}
