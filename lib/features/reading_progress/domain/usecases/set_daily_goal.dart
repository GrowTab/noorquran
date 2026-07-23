import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/reading_progress_repository.dart';

class SetDailyGoal {
  final ReadingProgressRepository repository;

  const SetDailyGoal(this.repository);

  Future<Either<Failure, Unit>> call(int ayahsPerDay) => repository.setDailyGoal(ayahsPerDay);
}
