import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/bookmarked_ayah.dart';
import '../repositories/bookmark_repository.dart';

/// Adds the Ayah if it isn't already bookmarked, otherwise removes it.
class ToggleBookmark {
  final BookmarkRepository repository;

  const ToggleBookmark(this.repository);

  Future<Either<Failure, Unit>> call(BookmarkedAyah ayah) {
    if (repository.isBookmarked(ayah.globalAyahNumber)) {
      return repository.removeBookmark(ayah.globalAyahNumber);
    }
    return repository.addBookmark(ayah);
  }
}
