/// Base configuration for the Quran.com Content API (api.quran.com/api/v4).
/// Docs: https://api-docs.quran.com/docs/quran.com_versioned/v4
///
/// Used exclusively for authentic, human-authored Tafsir texts, chapter
/// (Surah) background information, and word-by-word data. This module never
/// generates Islamic explanations — every response is displayed verbatim
/// with its source attribution.
class QuranComApiConstants {
  const QuranComApiConstants._();

  static const String baseUrl = 'https://api.quran.com/api/v4';

  /// All Tafsir resources available in English.
  static String tafsirResourcesByLanguage(String language) => '/resources/tafsirs?language=$language';

  /// Tafsir text for a single Ayah from a specific Tafsir resource.
  /// [verseKey] is `surah:ayah`, e.g. `2:255`.
  static String tafsirByResource(int resourceId, String verseKey) =>
      '/tafsirs/$resourceId/by_ayah/$verseKey';

  /// Chapter (Surah) metadata: revelation place/order, verse count, names.
  static String chapter(int surahNumber, {String language = 'en'}) =>
      '/chapters/$surahNumber?language=$language';

  /// Chapter (Surah) introduction text authored by quran.com editors.
  static String chapterInfo(int surahNumber, {String language = 'en'}) =>
      '/chapters/$surahNumber/info?language=$language';

  /// Single verse with word-by-word segmentation.
  static String verseByKey(String verseKey) =>
      '/verses/by_key/$verseKey?words=true&word_fields=text_uthmani,transliteration&fields=text_uthmani';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
