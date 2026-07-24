import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/last_read.dart';
import '../repositories/home_repository.dart';

class GetLastRead {
  final HomeRepository repository;

  const GetLastRead(this.repository);

  Future<Either<Failure, LastRead?>> call() => repository.getLastRead();
}
