import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/collection.dart';

abstract class CollectionRepository {
  List<Collection> getCollections();

  Future<Either<Failure, Unit>> createCollection(String name);

  Future<Either<Failure, Unit>> deleteCollection(String id);

  Future<Either<Failure, Unit>> addAyahToCollection(String collectionId, CollectionAyah ayah);

  Future<Either<Failure, Unit>> removeAyahFromCollection(String collectionId, int globalAyahNumber);
}
