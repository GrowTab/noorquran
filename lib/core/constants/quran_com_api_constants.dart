
class QuranComApiConstants {
  const QuranComApiConstants._();

  static const String baseUrl = 'https://api.quran.com/api/v4';

  static String tafsirResourcesByLanguage(String language) => '/resources/tafsirs?language=$language';

  static String tafsirByResource(int resourceId, String verseKey) =>
      '/tafsirs/$resourceId/by_ayah/$verseKey';

  static String chapter(int surahNumber, {String language = 'en'}) =>
      '/chapters/$surahNumber?language=$language';

  static String chapterInfo(int surahNumber, {String language = 'en'}) =>
      '/chapters/$surahNumber/info?language=$language';

  static String verseByKey(String verseKey) =>
      '/verses/by_key/$verseKey?words=true&word_fields=text_uthmani,transliteration&fields=text_uthmani';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
