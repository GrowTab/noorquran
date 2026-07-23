import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/reading_progress_repository.dart';

class LogAyahsRead {
  final ReadingProgressRepository repository;

  const LogAyahsRead(this.repository);

  Future<Either<Failure, Unit>> call(List<int> globalAyahNumbers) => repository.logAyahsRead(globalAyahNumbers);
}
