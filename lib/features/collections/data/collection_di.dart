import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/collection_repository.dart';
import '../domain/usecases/add_ayah_to_collection.dart';
import '../domain/usecases/create_collection.dart';
import '../domain/usecases/delete_collection.dart';
import '../domain/usecases/get_collections.dart';
import '../domain/usecases/remove_ayah_from_collection.dart';
import 'datasources/collection_local_datasource.dart';
import 'repositories/collection_repository_impl.dart';

final collectionLocalDataSourceProvider = Provider<CollectionLocalDataSource>((ref) {
  return CollectionLocalDataSourceImpl(ref.watch(collectionsBoxProvider));
});

final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepositoryImpl(ref.watch(collectionLocalDataSourceProvider));
});

final getCollectionsProvider = Provider((ref) => GetCollections(ref.watch(collectionRepositoryProvider)));
final createCollectionProvider = Provider((ref) => CreateCollection(ref.watch(collectionRepositoryProvider)));
final deleteCollectionProvider = Provider((ref) => DeleteCollection(ref.watch(collectionRepositoryProvider)));
final addAyahToCollectionProvider = Provider((ref) => AddAyahToCollection(ref.watch(collectionRepositoryProvider)));
final removeAyahFromCollectionProvider =
    Provider((ref) => RemoveAyahFromCollection(ref.watch(collectionRepositoryProvider)));
