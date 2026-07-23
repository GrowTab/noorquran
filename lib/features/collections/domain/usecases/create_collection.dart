import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/collection_repository.dart';

class CreateCollection {
  final CollectionRepository repository;

  const CreateCollection(this.repository);

  Future<Either<Failure, Unit>> call(String name) => repository.createCollection(name);
}
