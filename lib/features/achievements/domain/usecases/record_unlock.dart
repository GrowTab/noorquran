import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/achievements_repository.dart';

class RecordUnlock {
  final AchievementsRepository repository;

  const RecordUnlock(this.repository);

  Future<Either<Failure, Unit>> call(String achievementId, DateTime unlockedAt) =>
      repository.recordUnlock(achievementId, unlockedAt);
}
