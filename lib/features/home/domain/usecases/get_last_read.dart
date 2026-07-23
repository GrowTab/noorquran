import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/last_read.dart';
import '../repositories/home_repository.dart';

/// Retrieves the user's saved reading position for the "Continue Reading"
/// card. Returns `null` (wrapped in [Right]) when the user has no history.
class GetLastRead {
  final HomeRepository repository;

  const GetLastRead(this.repository);

  Future<Either<Failure, LastRead?>> call() => repository.getLastRead();
}
