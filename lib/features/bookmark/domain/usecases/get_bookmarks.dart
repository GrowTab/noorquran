import '../entities/bookmarked_ayah.dart';
import '../repositories/bookmark_repository.dart';

class GetBookmarks {
  final BookmarkRepository repository;

  const GetBookmarks(this.repository);

  List<BookmarkedAyah> call() => repository.getBookmarks();
}
