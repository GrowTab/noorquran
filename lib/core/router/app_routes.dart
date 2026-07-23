part of 'app_router.dart';

/// Centralized path constants. Feature screens outside the bottom-nav shell
/// (Surah reader, Now Playing, Downloads, etc.) will be added here as full
/// paths (e.g. `/surah/:number`) once those features are built.
class AppRoutes {
  const AppRoutes._();

  static const String home = '/home';
  static const String quran = '/quran';
  static const String search = '/search';
  static const String bookmarks = '/bookmarks';
  static const String settings = '/settings';

  static const String readerPattern = '/reader/:surahNumber';
  static String reader(int surahNumber) => '/reader/$surahNumber';

  static const String juzList = '/juz';
  static const String juzReaderPattern = '/juz-reader/:juzNumber';
  static String juzReader(int juzNumber) => '/juz-reader/$juzNumber';

  static const String notes = '/notes';
  static const String collections = '/collections';
  static const String collectionDetailPattern = '/collections/:collectionId';
  static String collectionDetail(String collectionId) => '/collections/$collectionId';

  static const String downloads = '/downloads';
}

extension AppRoutesNavigation on BuildContext {
  /// Opens the Reader screen for the given Surah number (1-114).
  void pushSurah(int surahNumber) => GoRouter.of(this).push(AppRoutes.reader(surahNumber));

  /// Opens the Juz list screen.
  void pushJuzList() => GoRouter.of(this).push(AppRoutes.juzList);

  /// Opens the Juz reader for the given Juz number (1-30).
  void pushJuz(int juzNumber) => GoRouter.of(this).push(AppRoutes.juzReader(juzNumber));

  /// Opens the Notes list.
  void pushNotes() => GoRouter.of(this).push(AppRoutes.notes);

  /// Opens the Collections grid.
  void pushCollections() => GoRouter.of(this).push(AppRoutes.collections);

  /// Opens a single Collection's detail screen.
  void pushCollection(String collectionId) => GoRouter.of(this).push(AppRoutes.collectionDetail(collectionId));

  /// Opens the Downloads screen.
  void pushDownloads() => GoRouter.of(this).push(AppRoutes.downloads);
}
