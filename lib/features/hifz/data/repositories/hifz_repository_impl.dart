import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/memorization_plan.dart';
import '../../domain/entities/memorized_ayah.dart';
import '../../domain/repositories/hifz_repository.dart';
import '../datasources/hifz_local_datasource.dart';
import '../models/memorization_plan_model.dart';
import '../models/memorized_ayah_model.dart';

class HifzRepositoryImpl implements HifzRepository {
  final HifzLocalDataSource localDataSource;

  const HifzRepositoryImpl(this.localDataSource);

  @override
  List<MemorizationPlan> getPlans() => localDataSource.getPlans();

  @override
  Future<Either<Failure, Unit>> createPlan(MemorizationPlan plan) async {
    try {
      final current = localDataSource.getPlans();
      await localDataSource.savePlans([...current, MemorizationPlanModel.fromEntity(plan)]);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to create the memorization plan.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deletePlan(String id) async {
    try {
      final current = localDataSource.getPlans()..removeWhere((p) => p.id == id);
      await localDataSource.savePlans(current);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to delete the memorization plan.'));
    }
  }

  @override
  List<MemorizedAyah> getMemorizedAyahs() => localDataSource.getMemorizedAyahs();

  @override
  Future<Either<Failure, Unit>> markMemorized(MemorizedAyah ayah) async {
    try {
      final current = localDataSource.getMemorizedAyahs()
        ..removeWhere((a) => a.globalAyahNumber == ayah.globalAyahNumber);
      current.add(MemorizedAyahModel.fromEntity(ayah));
      await localDataSource.saveMemorizedAyahs(current);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to mark the Ayah as memorized.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> unmarkMemorized(int globalAyahNumber) async {
    try {
      final current = localDataSource.getMemorizedAyahs()
        ..removeWhere((a) => a.globalAyahNumber == globalAyahNumber);
      await localDataSource.saveMemorizedAyahs(current);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to unmark the Ayah.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> toggleDifficult(int globalAyahNumber) async {
    try {
      final current = localDataSource.getMemorizedAyahs();
      final updated = [
        for (final a in current)
          if (a.globalAyahNumber == globalAyahNumber)
            MemorizedAyahModel.fromEntity(a.copyWith(isDifficult: !a.isDifficult))
          else
            a,
      ];
      await localDataSource.saveMemorizedAyahs(updated);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to update the Ayah.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> recordReview(int globalAyahNumber, {required bool remembered}) async {
    try {
      final current = localDataSource.getMemorizedAyahs();
      final updated = [
        for (final a in current)
          if (a.globalAyahNumber == globalAyahNumber)
            MemorizedAyahModel.fromEntity(_advance(a, remembered: remembered))
          else
            a,
      ];
      await localDataSource.saveMemorizedAyahs(updated);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to record the review.'));
    }
  }

  /// On a successful review, moves to the next spaced-repetition interval;
  /// on a failed one, resets to the first interval so it comes up again soon.
  MemorizedAyah _advance(MemorizedAyah ayah, {required bool remembered}) {
    final nextStage = remembered ? (ayah.reviewStage + 1).clamp(0, kReviewIntervalsDays.length - 1) : 0;
    final intervalDays = kReviewIntervalsDays[nextStage];
    return ayah.copyWith(
      reviewStage: nextStage,
      nextReviewAt: DateTime.now().add(Duration(days: intervalDays)),
    );
  }
}
