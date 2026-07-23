import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/bookmarked_ayah.dart';
import '../../domain/repositories/bookmark_repository.dart';
import '../datasources/bookmark_local_datasource.dart';
import '../models/bookmarked_ayah_model.dart';

class BookmarkRepositoryImpl implements BookmarkRepository {
  final BookmarkLocalDataSource localDataSource;

  const BookmarkRepositoryImpl(this.localDataSource);

  @override
  List<BookmarkedAyah> getBookmarks() => localDataSource.getBookmarks();

  @override
  bool isBookmarked(int globalAyahNumber) => localDataSource.isBookmarked(globalAyahNumber);

  @override
  Future<Either<Failure, Unit>> addBookmark(BookmarkedAyah ayah) async {
    try {
      await localDataSource.addBookmark(BookmarkedAyahModel.fromEntity(ayah));
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to save the bookmark.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeBookmark(int globalAyahNumber) async {
    try {
      await localDataSource.removeBookmark(globalAyahNumber);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to remove the bookmark.'));
    }
  }
}
