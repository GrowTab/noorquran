import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/memorized_ayah.dart';
import '../repositories/hifz_repository.dart';

class MarkMemorized {
  final HifzRepository repository;

  const MarkMemorized(this.repository);

  Future<Either<Failure, Unit>> call(MemorizedAyah ayah) => repository.markMemorized(ayah);
}
