import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/memorization_plan.dart';
import '../repositories/hifz_repository.dart';

class CreatePlan {
  final HifzRepository repository;

  const CreatePlan(this.repository);

  Future<Either<Failure, Unit>> call(MemorizationPlan plan) => repository.createPlan(plan);
}
