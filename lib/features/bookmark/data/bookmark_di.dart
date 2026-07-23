import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/bookmark_repository.dart';
import '../domain/usecases/get_bookmarks.dart';
import '../domain/usecases/toggle_bookmark.dart';
import 'datasources/bookmark_local_datasource.dart';
import 'repositories/bookmark_repository_impl.dart';

final bookmarkLocalDataSourceProvider = Provider<BookmarkLocalDataSource>((ref) {
  return BookmarkLocalDataSourceImpl(ref.watch(bookmarksBoxProvider));
});

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  return BookmarkRepositoryImpl(ref.watch(bookmarkLocalDataSourceProvider));
});

final getBookmarksProvider = Provider((ref) => GetBookmarks(ref.watch(bookmarkRepositoryProvider)));
final toggleBookmarkProvider = Provider((ref) => ToggleBookmark(ref.watch(bookmarkRepositoryProvider)));
