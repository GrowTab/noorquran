import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/collection_repository.dart';

class DeleteCollection {
  final CollectionRepository repository;

  const DeleteCollection(this.repository);

  Future<Either<Failure, Unit>> call(String id) => repository.deleteCollection(id);
}
