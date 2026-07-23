import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/collection_repository.dart';

class RemoveAyahFromCollection {
  final CollectionRepository repository;

  const RemoveAyahFromCollection(this.repository);

  Future<Either<Failure, Unit>> call(String collectionId, int globalAyahNumber) =>
      repository.removeAyahFromCollection(collectionId, globalAyahNumber);
}
