import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/recent_activity_entry.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../data/collection_di.dart';
import '../../domain/entities/collection.dart';

class CollectionsNotifier extends Notifier<List<Collection>> {
  @override
  List<Collection> build() => ref.watch(getCollectionsProvider).call();

  Future<void> create(String name) async {
    final result = await ref.read(createCollectionProvider).call(name);
    await result.fold((_) async {}, (_) async {
      _refresh();
      await ref.read(recentActivityProvider.notifier).log(RecentActivityEntry(
            type: RecentActivityType.collectionCreated,
            title: "Created '$name' Collection",
            subtitle: 'New collection',
            timestamp: DateTime.now(),
          ));
    });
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
