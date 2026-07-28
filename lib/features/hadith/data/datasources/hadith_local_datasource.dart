import 'package:hive/hive.dart';

import '../models/hadith_model.dart';

class HadithLocalDataSource {
  final Box cacheBox;
  final Box bookmarksBox;
  final Box favoritesBox;
  final Box notesBox;

  const HadithLocalDataSource({
    required this.cacheBox,
    required this.bookmarksBox,
    required this.favoritesBox,
    required this.notesBox,
  });

  String _hadithsKey(String collectionId) => 'hadiths_$collectionId';
  static const String _downloadedKey = 'downloaded_collections';
  static const String _lastOpenedKey = 'last_opened_collection';
  String _entryId(String collectionId, int hadithNumber) => '${collectionId}_$hadithNumber';

  Map<String, dynamic>? getLastOpenedCollection() {
    final raw = cacheBox.get(_lastOpenedKey) as Map<dynamic, dynamic>?;
    return raw == null ? null : Map<String, dynamic>.from(raw);
  }

  Future<void> setLastOpenedCollection(String collectionId) => cacheBox.put(_lastOpenedKey, {
        'collectionId': collectionId,
        'openedAt': DateTime.now().toIso8601String(),
      });

  List<HadithModel>? getCachedHadiths(String collectionId) {
    final raw = cacheBox.get(_hadithsKey(collectionId)) as List<dynamic>?;
    if (raw == null) return null;
    return raw.map((e) => HadithModel.fromCacheJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> cacheHadiths(String collectionId, List<HadithModel> hadiths) =>
      cacheBox.put(_hadithsKey(collectionId), hadiths.map((h) => h.toCacheJson()).toList());

  List<String> getDownloadedCollectionIds() =>
      (cacheBox.get(_downloadedKey) as List<dynamic>?)?.cast<String>() ?? const [];

  bool isCollectionDownloaded(String collectionId) => getDownloadedCollectionIds().contains(collectionId);

  Future<void> markDownloaded(String collectionId) async {
    final ids = {...getDownloadedCollectionIds(), collectionId}.toList();
    await cacheBox.put(_downloadedKey, ids);
  }

  Future<void> removeDownload(String collectionId) async {
    final ids = getDownloadedCollectionIds().where((id) => id != collectionId).toList();
    await cacheBox.put(_downloadedKey, ids);
    await cacheBox.delete(_hadithsKey(collectionId));
  }

  bool isBookmarked(String collectionId, int hadithNumber) =>
      bookmarksBox.containsKey(_entryId(collectionId, hadithNumber));

  Future<void> toggleBookmark(String collectionId, int hadithNumber) async {
    final id = _entryId(collectionId, hadithNumber);
    if (bookmarksBox.containsKey(id)) {
      await bookmarksBox.delete(id);
    } else {
      await bookmarksBox.put(id, {
        'collectionId': collectionId,
        'hadithNumber': hadithNumber,
        'savedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  List<Map<String, dynamic>> getBookmarks() =>
      bookmarksBox.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();

  bool isFavorite(String collectionId, int hadithNumber) =>
      favoritesBox.containsKey(_entryId(collectionId, hadithNumber));

  Future<void> toggleFavorite(String collectionId, int hadithNumber) async {
    final id = _entryId(collectionId, hadithNumber);
    if (favoritesBox.containsKey(id)) {
      await favoritesBox.delete(id);
    } else {
      await favoritesBox.put(id, {
        'collectionId': collectionId,
        'hadithNumber': hadithNumber,
        'savedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  List<Map<String, dynamic>> getFavorites() =>
      favoritesBox.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();

  String? getNote(String collectionId, int hadithNumber) =>
      notesBox.get(_entryId(collectionId, hadithNumber)) as String?;

  /// All saved hadith notes, for surfacing them in Library/Home — unlike
  /// [getNote] this has to reverse-parse the `collectionId_hadithNumber`
  /// key, splitting on the *last* underscore since a collection id can
  /// itself contain one (e.g. "sahih_bukhari").
  List<Map<String, dynamic>> getAllNotes() {
    final result = <Map<String, dynamic>>[];
    for (final key in notesBox.keys) {
      if (key is! String) continue;
      final separator = key.lastIndexOf('_');
      if (separator == -1) continue;
      final hadithNumber = int.tryParse(key.substring(separator + 1));
      final note = notesBox.get(key) as String?;
      if (hadithNumber == null || note == null || note.isEmpty) continue;
      result.add({
        'collectionId': key.substring(0, separator),
        'hadithNumber': hadithNumber,
        'note': note,
      });
    }
    return result;
  }

  Future<void> setNote(String collectionId, int hadithNumber, String note) async {
    final id = _entryId(collectionId, hadithNumber);
    if (note.trim().isEmpty) {
      await notesBox.delete(id);
    } else {
      await notesBox.put(id, note);
    }
  }
}
