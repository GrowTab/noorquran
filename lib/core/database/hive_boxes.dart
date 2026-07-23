/// Named Hive boxes used across features. Kept centralized so features
/// don't hardcode string literals and box registration stays discoverable.
class HiveBoxes {
  const HiveBoxes._();

  static const String httpCache = 'http_cache_box';
  static const String lastRead = 'last_read_box';
  static const String bookmarks = 'bookmarks_box';
  static const String settings = 'settings_box';
  static const String recentlyPlayed = 'recently_played_box';
  static const String downloadedSurahs = 'downloaded_surahs_box';
  static const String surahCache = 'surah_cache_box';
  static const String favoriteSurahs = 'favorite_surahs_box';
  static const String notes = 'notes_box';
  static const String collections = 'collections_box';
}
