import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/reading_progress.dart';

abstract class ReadingProgressRepository {
  ReadingProgress getProgress();

  Future<Either<Failure, Unit>> logAyahsRead(List<int> globalAyahNumbers);

  Future<Either<Failure, Unit>> setDailyGoal(int ayahsPerDay);
}
