/// Base configuration for the AlQuran Cloud API.
/// Docs: https://alquran.cloud/api
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://api.alquran.cloud/v1';

  // Editions
  static const String quranUthmaniEdition = 'quran-uthmani';
  static const String defaultTranslationEditionEn = 'en.sahih';
  static const String defaultTranslationEditionUr = 'ur.jalandhry';
  static const String defaultTranslationEditionAr = 'ar.muyassar';
  static const String defaultAudioEdition = 'ar.alafasy';

  // Endpoints (relative to baseUrl)
  static String surahList() => '/surah';
  static String surahByNumber(int number, {String edition = quranUthmaniEdition}) =>
      '/surah/$number/$edition';
  static String ayahByNumber(int globalAyahNumber, {String edition = quranUthmaniEdition}) =>
      '/ayah/$globalAyahNumber/$edition';
  static String juzByNumber(int juzNumber, {String edition = quranUthmaniEdition}) =>
      '/juz/$juzNumber/$edition';
  static String editionsList() => '/edition';
  static String editionsByFormat(String format) => '/edition/format/$format';
  static String editionsByLanguage(String language) => '/edition/language/$language';
  static String search(String keyword, {String surah = 'all', String edition = 'en'}) =>
      '/search/$keyword/$surah/$edition';
  static String metadata() => '/meta';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
