import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/bookmarked_ayah.dart';

/// Bookmarks are purely local (Hive) — there is nothing to sync, so every
/// method here is offline-safe by construction.
abstract class BookmarkRepository {
  List<BookmarkedAyah> getBookmarks();

  bool isBookmarked(int globalAyahNumber);

  Future<Either<Failure, Unit>> addBookmark(BookmarkedAyah ayah);

  Future<Either<Failure, Unit>> removeBookmark(int globalAyahNumber);
}
