import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/last_read.dart';
import '../repositories/home_repository.dart';

/// Persists the user's current reading position, called by the Reader
/// feature whenever the visible Ayah changes.
class SaveLastRead {
  final HomeRepository repository;

  const SaveLastRead(this.repository);

  Future<Either<Failure, Unit>> call(LastRead lastRead) => repository.saveLastRead(lastRead);
}
