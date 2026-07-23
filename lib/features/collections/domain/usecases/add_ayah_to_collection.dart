import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/collection.dart';
import '../repositories/collection_repository.dart';

class AddAyahToCollection {
  final CollectionRepository repository;

  const AddAyahToCollection(this.repository);

  Future<Either<Failure, Unit>> call(String collectionId, CollectionAyah ayah) =>
      repository.addAyahToCollection(collectionId, ayah);
}
