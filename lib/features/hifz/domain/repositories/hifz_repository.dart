import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/memorization_plan.dart';
import '../entities/memorized_ayah.dart';

/// Hifz (memorization) data is purely local (Hive) — offline-first by
/// construction.
abstract class HifzRepository {
  List<MemorizationPlan> getPlans();

  Future<Either<Failure, Unit>> createPlan(MemorizationPlan plan);

  Future<Either<Failure, Unit>> deletePlan(String id);

  List<MemorizedAyah> getMemorizedAyahs();

  Future<Either<Failure, Unit>> markMemorized(MemorizedAyah ayah);

  Future<Either<Failure, Unit>> unmarkMemorized(int globalAyahNumber);

  Future<Either<Failure, Unit>> toggleDifficult(int globalAyahNumber);

  Future<Either<Failure, Unit>> recordReview(int globalAyahNumber, {required bool remembered});
}
