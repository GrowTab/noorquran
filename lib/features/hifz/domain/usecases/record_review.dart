import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/hifz_repository.dart';

class RecordReview {
  final HifzRepository repository;

  const RecordReview(this.repository);

  Future<Either<Failure, Unit>> call(int globalAyahNumber, {required bool remembered}) =>
      repository.recordReview(globalAyahNumber, remembered: remembered);
}
