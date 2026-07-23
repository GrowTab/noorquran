import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/achievements_repository.dart';

class MarkVerseShared {
  final AchievementsRepository repository;

  const MarkVerseShared(this.repository);

  Future<Either<Failure, Unit>> call() => repository.markVerseShared();
}
