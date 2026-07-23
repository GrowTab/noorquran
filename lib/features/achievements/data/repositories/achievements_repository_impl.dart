import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/achievements_repository.dart';
import '../datasources/achievements_local_datasource.dart';

class AchievementsRepositoryImpl implements AchievementsRepository {
  final AchievementsLocalDataSource localDataSource;

  const AchievementsRepositoryImpl(this.localDataSource);

  @override
  Map<String, DateTime> getUnlockedAt() => localDataSource.getUnlockedAt();

  @override
  Future<Either<Failure, Unit>> recordUnlock(String achievementId, DateTime unlockedAt) async {
    try {
      final current = localDataSource.getUnlockedAt();
      if (current.containsKey(achievementId)) return const Right(unit);
      await localDataSource.saveUnlockedAt({...current, achievementId: unlockedAt});
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to record the achievement.'));
    }
  }

  @override
  bool getHasSharedVerse() => localDataSource.getHasSharedVerse();

  @override
  Future<Either<Failure, Unit>> markVerseShared() async {
    try {
      await localDataSource.setHasSharedVerse();
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to record the share.'));
    }
  }
}
