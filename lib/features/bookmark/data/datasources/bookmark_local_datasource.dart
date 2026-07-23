import 'package:hive/hive.dart';

import '../models/bookmarked_ayah_model.dart';

abstract class BookmarkLocalDataSource {
  List<BookmarkedAyahModel> getBookmarks();
  bool isBookmarked(int globalAyahNumber);
  Future<void> addBookmark(BookmarkedAyahModel ayah);
  Future<void> removeBookmark(int globalAyahNumber);
}

class BookmarkLocalDataSourceImpl implements BookmarkLocalDataSource {
  static const String _key = 'bookmarked_ayahs';

  final Box bookmarksBox;

  const BookmarkLocalDataSourceImpl(this.bookmarksBox);

  @override
  List<BookmarkedAyahModel> getBookmarks() {
    final raw = bookmarksBox.get(_key) as List<dynamic>?;
    if (raw == null) return [];
    final list = raw.map((e) => BookmarkedAyahModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  bool isBookmarked(int globalAyahNumber) => getBookmarks().any((b) => b.globalAyahNumber == globalAyahNumber);

  @override
  Future<void> addBookmark(BookmarkedAyahModel ayah) async {
    final current = getBookmarks()..removeWhere((b) => b.globalAyahNumber == ayah.globalAyahNumber);
    current.add(ayah);
    await bookmarksBox.put(_key, current.map((b) => b.toJson()).toList());
  }

  @override
  Future<void> removeBookmark(int globalAyahNumber) async {
    final current = getBookmarks()..removeWhere((b) => b.globalAyahNumber == globalAyahNumber);
    await bookmarksBox.put(_key, current.map((b) => b.toJson()).toList());
  }
}
