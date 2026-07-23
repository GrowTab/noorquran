import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/collection_di.dart';
import '../../domain/entities/collection.dart';

/// Holds the full collection list in memory so every screen reacts
/// instantly to create/delete/add/remove without re-reading Hive on every
/// build.
class CollectionsNotifier extends Notifier<List<Collection>> {
  @override
  List<Collection> build() => ref.watch(getCollectionsProvider).call();

  Future<void> create(String name) async {
    final result = await ref.read(createCollectionProvider).call(name);
    result.fold((_) {}, (_) => _refresh());
  }

  Future<void> delete(String id) async {
    final result = await ref.read(deleteCollectionProvider).call(id);
    result.fold((_) {}, (_) => _refresh());
  }

  Future<void> addAyah(String collectionId, CollectionAyah ayah) async {
    final result = await ref.read(addAyahToCollectionProvider).call(collectionId, ayah);
    result.fold((_) {}, (_) => _refresh());
  }

  Future<void> removeAyah(String collectionId, int globalAyahNumber) async {
    final result = await ref.read(removeAyahFromCollectionProvider).call(collectionId, globalAyahNumber);
    result.fold((_) {}, (_) => _refresh());
  }

  void _refresh() => state = ref.read(getCollectionsProvider).call();
}

final collectionsNotifierProvider = NotifierProvider<CollectionsNotifier, List<Collection>>(CollectionsNotifier.new);

final collectionByIdProvider = Provider.family<Collection?, String>((ref, id) {
  final collections = ref.watch(collectionsNotifierProvider);
  for (final c in collections) {
    if (c.id == id) return c;
  }
  return null;
});
