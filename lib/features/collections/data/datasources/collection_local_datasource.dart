import 'package:hive/hive.dart';

import '../models/collection_model.dart';

/// Preset collection names seeded the first time the Collections box is
/// read, per the spec's default categories. Users may still delete or add
/// to any of these — they are not special-cased beyond the initial seed.
const List<String> kPresetCollectionNames = [
  'Favorites',
  'Ramadan',
  'Duas',
  'Hope',
  'Patience',
  'Family',
  'Marriage',
  'Children',
  'Business',
  'Knowledge',
  'Charity',
];

abstract class CollectionLocalDataSource {
  List<CollectionModel> getCollections();
  Future<void> saveCollections(List<CollectionModel> collections);
}

class CollectionLocalDataSourceImpl implements CollectionLocalDataSource {
  static const String _key = 'collections';

  final Box collectionsBox;

  const CollectionLocalDataSourceImpl(this.collectionsBox);

  @override
  List<CollectionModel> getCollections() {
    final raw = collectionsBox.get(_key) as List<dynamic>?;
    if (raw == null) {
      final seeded = _seedPresets();
      collectionsBox.put(_key, seeded.map((c) => c.toJson()).toList());
      return seeded;
    }
    return raw.map((e) => CollectionModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  List<CollectionModel> _seedPresets() {
    final now = DateTime.now();
    return [
      for (var i = 0; i < kPresetCollectionNames.length; i++)
        CollectionModel(
          id: 'preset_${kPresetCollectionNames[i].toLowerCase()}',
          name: kPresetCollectionNames[i],
          isPreset: true,
          createdAt: now,
          ayahs: const [],
        ),
    ];
  }

  @override
  Future<void> saveCollections(List<CollectionModel> collections) =>
      collectionsBox.put(_key, collections.map((c) => c.toJson()).toList());
}
