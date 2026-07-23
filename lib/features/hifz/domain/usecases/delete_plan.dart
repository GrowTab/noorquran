import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/hifz_repository.dart';

class DeletePlan {
  final HifzRepository repository;

  const DeletePlan(this.repository);

  Future<Either<Failure, Unit>> call(String id) => repository.deletePlan(id);
}
