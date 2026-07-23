import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/hifz_repository.dart';

class UnmarkMemorized {
  final HifzRepository repository;

  const UnmarkMemorized(this.repository);

  Future<Either<Failure, Unit>> call(int globalAyahNumber) => repository.unmarkMemorized(globalAyahNumber);
}
