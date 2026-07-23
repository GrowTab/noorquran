import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/collection.dart';
import '../../domain/repositories/collection_repository.dart';
import '../datasources/collection_local_datasource.dart';
import '../models/collection_model.dart';

class CollectionRepositoryImpl implements CollectionRepository {
  final CollectionLocalDataSource localDataSource;

  const CollectionRepositoryImpl(this.localDataSource);

  @override
  List<Collection> getCollections() => localDataSource.getCollections();

  @override
  Future<Either<Failure, Unit>> createCollection(String name) async {
    try {
      final current = localDataSource.getCollections();
      final collection = CollectionModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        isPreset: false,
        createdAt: DateTime.now(),
        ayahs: const [],
      );
      await localDataSource.saveCollections([...current, collection]);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to create the collection.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCollection(String id) async {
    try {
      final current = localDataSource.getCollections()..removeWhere((c) => c.id == id);
      await localDataSource.saveCollections(current);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to delete the collection.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addAyahToCollection(String collectionId, CollectionAyah ayah) async {
    try {
      final current = localDataSource.getCollections();
      final updated = [
        for (final c in current)
          if (c.id == collectionId && !c.ayahs.any((a) => a.globalAyahNumber == ayah.globalAyahNumber))
            CollectionModel.fromEntity(c.copyWith(ayahs: [...c.ayahs, ayah]))
          else
            CollectionModel.fromEntity(c),
      ];
      await localDataSource.saveCollections(updated);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to add the Ayah to the collection.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeAyahFromCollection(String collectionId, int globalAyahNumber) async {
    try {
      final current = localDataSource.getCollections();
      final updated = [
        for (final c in current)
          if (c.id == collectionId)
            CollectionModel.fromEntity(
              c.copyWith(ayahs: c.ayahs.where((a) => a.globalAyahNumber != globalAyahNumber).toList()),
            )
          else
            CollectionModel.fromEntity(c),
      ];
      await localDataSource.saveCollections(updated);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to remove the Ayah from the collection.'));
    }
  }
}
