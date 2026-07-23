import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/hifz_repository.dart';

class ToggleDifficult {
  final HifzRepository repository;

  const ToggleDifficult(this.repository);

  Future<Either<Failure, Unit>> call(int globalAyahNumber) => repository.toggleDifficult(globalAyahNumber);
}
