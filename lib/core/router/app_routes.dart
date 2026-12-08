part of 'app_router.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String quran = '/quran';
  static const String search = '/search';
  static const String bookmarks = '/bookmarks';
  static const String settings = '/settings';

  static const String readerPattern = '/reader/:surahNumber';
  static String reader(int surahNumber, {int? ayahNumber}) =>
      ayahNumber == null ? '/reader/$surahNumber' : '/reader/$surahNumber?ayah=$ayahNumber';

  static const String juzList = '/juz';
  static const String juzReaderPattern = '/juz-reader/:juzNumber';
  static String juzReader(int juzNumber) => '/juz-reader/$juzNumber';

  static const String notes = '/notes';
  static const String allFavorites = '/favorites';
  static const String collections = '/collections';
  static const String collectionDetailPattern = '/collections/:collectionId';
  static String collectionDetail(String collectionId) => '/collections/$collectionId';

  static const String downloads = '/downloads';
  static const String readingProgress = '/reading-progress';

  static const String hifz = '/hifz';
  static const String hifzPlanPattern = '/hifz/:planId';
  static String hifzPlan(String planId) => '/hifz/$planId';

  static const String islamicTools = '/islamic-tools';
  static const String islamicCalendar = '/islamic-tools/calendar';
  static const String jumuah = '/islamic-tools/jumuah';
  static const String zakat = '/islamic-tools/zakat';
  static const String duaMoments = '/islamic-tools/dua-moments';
  static const String recitationChecker = '/islamic-tools/recitation-checker';
  static const String arQibla = '/qibla/ar';
  static const String nearbyMosques = '/qibla/mosques';
  static const String divineNames = '/islamic-tools/names';
  static const String tasbih = '/islamic-tools/tasbih';
  static const String azkarPattern = '/islamic-tools/azkar/:category';
  static String azkar(String category) => '/islamic-tools/azkar/$category';

  static const String achievements = '/achievements';

  static const String topics = '/topics';
  static const String topicDetailPattern = '/topics/:topicId';
  static String topicDetail(String topicId) => '/topics/$topicId';

  static const String prayerTimes = '/prayer-times';
  static const String prayerSettings = '/prayer-times/settings';
  static const String prayerCalendar = '/prayer-times/calendar';
  static const String prayerLocation = '/prayer-times/location';
  static const String qibla = '/qibla';

  static const String quranIndex = '/quran-index';
  static const String quranIndexCategoryPattern = '/quran-index/:category';
  static String quranIndexCategory(String category) => '/quran-index/$category';

  static const String rootWords = '/root-words';
  static const String rootWordDetailPattern = '/root-words/:rootId';
  static String rootWordDetail(String rootId) => '/root-words/$rootId';

  static const String learnQuranHome = '/learn-quran';
  static const String learnQuranAlphabet = '/learn-quran/alphabet';
  static const String learnQuranAlphabetLessonPattern = '/learn-quran/alphabet/:letterId';
  static String learnQuranAlphabetLesson(String letterId) => '/learn-quran/alphabet/$letterId';
  static const String learnQuranLetterShapes = '/learn-quran/letter-shapes';
  static const String learnQuranHarakat = '/learn-quran/harakat';
  static const String learnQuranHarakatLessonPattern = '/learn-quran/harakat/:harakatId';
  static String learnQuranHarakatLesson(String harakatId) => '/learn-quran/harakat/$harakatId';
  static const String learnQuranJoiningLetters = '/learn-quran/joining-letters';
  static const String learnQuranTajweed = '/learn-quran/tajweed';
  static const String learnQuranTajweedDetailPattern = '/learn-quran/tajweed/:ruleId';
  static String learnQuranTajweedDetail(String ruleId) => '/learn-quran/tajweed/$ruleId';
  static const String learnQuranPronunciation = '/learn-quran/pronunciation';
  static const String learnQuranReading = '/learn-quran/reading';
  static const String learnQuranReadingDetailPattern = '/learn-quran/reading/:passageId';
  static String learnQuranReadingDetail(String passageId) => '/learn-quran/reading/$passageId';
  static const String learnQuranSurahs = '/learn-quran/surahs';
  static const String learnQuranSurahDetailPattern = '/learn-quran/surahs/:surahId';
  static String learnQuranSurahDetail(String surahId) => '/learn-quran/surahs/$surahId';
  static const String learnQuranPractice = '/learn-quran/practice';
  static const String learnQuranDailyLessons = '/learn-quran/daily-lessons';
  static const String learnQuranQuiz = '/learn-quran/quiz';
  static const String learnQuranQuizSessionPattern = '/learn-quran/quiz/:quizType';
  static String learnQuranQuizSession(String quizType) => '/learn-quran/quiz/$quizType';

  static const String tafsirPattern = '/tafsir/:surahNumber/:ayahNumber';
  static String tafsir(int surahNumber, int ayahNumber) => '/tafsir/$surahNumber/$ayahNumber';

  static const String surahIntroductionPattern = '/surah-introduction/:surahNumber';
  static String surahIntroduction(int surahNumber) => '/surah-introduction/$surahNumber';

  static const String listeningExperienceSettings = '/settings/listening-experience';

  static const String library = '/library';

  static const String hadithCollections = '/hadith';
  static const String hadithBooksPattern = '/hadith/:collectionId';
  static String hadithBooks(String collectionId) => '/hadith/$collectionId';
  static const String hadithChaptersPattern = '/hadith/:collectionId/:bookNumber';
  static String hadithChapters(String collectionId, int bookNumber) => '/hadith/$collectionId/$bookNumber';
  static const String hadithListPattern = '/hadith/:collectionId/:bookNumber/hadiths';
  static String hadithList(String collectionId, int bookNumber) => '/hadith/$collectionId/$bookNumber/hadiths';
  static const String hadithDetailPattern = '/hadith/:collectionId/hadith/:hadithNumber';
  static String hadithDetail(String collectionId, int hadithNumber) => '/hadith/$collectionId/hadith/$hadithNumber';
  static const String hadithSearch = '/hadith-search';

  static const String libraryComingSoonPattern = '/library/coming-soon/:section';
  static String libraryComingSoon(String section) => '/library/coming-soon/$section';
}

extension AppRoutesNavigation on BuildContext {
  void goHome() => GoRouter.of(this).go(AppRoutes.home);

  void goQuran() => GoRouter.of(this).go(AppRoutes.quran);

  void goSearch() => GoRouter.of(this).go(AppRoutes.search);

  void goBookmarksTab() => GoRouter.of(this).go(AppRoutes.bookmarks);

  void pushBookmarks() => GoRouter.of(this).push(AppRoutes.bookmarks);

  void goSettingsTab() => GoRouter.of(this).go(AppRoutes.settings);

  void pushSurah(int surahNumber, {int? ayahNumber}) =>
      GoRouter.of(this).push(AppRoutes.reader(surahNumber, ayahNumber: ayahNumber));

  void replaceSurah(int surahNumber) => GoRouter.of(this).pushReplacement(AppRoutes.reader(surahNumber));

  void pushJuzList() => GoRouter.of(this).push(AppRoutes.juzList);

  void pushJuz(int juzNumber) => GoRouter.of(this).push(AppRoutes.juzReader(juzNumber));

  void pushNotes() => GoRouter.of(this).push(AppRoutes.notes);

  void pushAllFavorites() => GoRouter.of(this).push(AppRoutes.allFavorites);

  void pushCollections() => GoRouter.of(this).push(AppRoutes.collections);

  void pushCollection(String collectionId) => GoRouter.of(this).push(AppRoutes.collectionDetail(collectionId));

  void pushDownloads() => GoRouter.of(this).push(AppRoutes.downloads);

  void pushReadingProgress() => GoRouter.of(this).push(AppRoutes.readingProgress);

  void pushHifz() => GoRouter.of(this).push(AppRoutes.hifz);

  void pushHifzPlan(String planId) => GoRouter.of(this).push(AppRoutes.hifzPlan(planId));

  void pushIslamicTools() => GoRouter.of(this).push(AppRoutes.islamicTools);

  void pushIslamicCalendar() => GoRouter.of(this).push(AppRoutes.islamicCalendar);

  void pushJumuah() => GoRouter.of(this).push(AppRoutes.jumuah);

  void pushZakat() => GoRouter.of(this).push(AppRoutes.zakat);

  void pushDuaMoments() => GoRouter.of(this).push(AppRoutes.duaMoments);

  void pushRecitationChecker() => GoRouter.of(this).push(AppRoutes.recitationChecker);

  void pushArQibla() => GoRouter.of(this).push(AppRoutes.arQibla);

  void pushNearbyMosques() => GoRouter.of(this).push(AppRoutes.nearbyMosques);

  void pushDivineNames() => GoRouter.of(this).push(AppRoutes.divineNames);

  void pushTasbih() => GoRouter.of(this).push(AppRoutes.tasbih);

  void pushAzkar(String category) => GoRouter.of(this).push(AppRoutes.azkar(category));

  void pushAchievements() => GoRouter.of(this).push(AppRoutes.achievements);

  void pushTopics() => GoRouter.of(this).push(AppRoutes.topics);

  void pushTopic(String topicId) => GoRouter.of(this).push(AppRoutes.topicDetail(topicId));

  void pushPrayerTimes() => GoRouter.of(this).push(AppRoutes.prayerTimes);

  void pushPrayerSettings() => GoRouter.of(this).push(AppRoutes.prayerSettings);

  void pushPrayerCalendar() => GoRouter.of(this).push(AppRoutes.prayerCalendar);

  void pushPrayerLocation() => GoRouter.of(this).push(AppRoutes.prayerLocation);

  void pushQibla() => GoRouter.of(this).push(AppRoutes.qibla);

  void pushQuranIndex() => GoRouter.of(this).push(AppRoutes.quranIndex);

  void pushQuranIndexCategory(String category) => GoRouter.of(this).push(AppRoutes.quranIndexCategory(category));

  void pushRootWords() => GoRouter.of(this).push(AppRoutes.rootWords);

  void pushRootWord(String rootId) => GoRouter.of(this).push(AppRoutes.rootWordDetail(rootId));

  void pushLearnQuranHome() => GoRouter.of(this).push(AppRoutes.learnQuranHome);

  void pushLearnQuranAlphabet() => GoRouter.of(this).push(AppRoutes.learnQuranAlphabet);

  void pushLearnQuranAlphabetLesson(String letterId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranAlphabetLesson(letterId));

    void pushLearnQuranLetterShapes() => GoRouter.of(this).push(AppRoutes.learnQuranLetterShapes);

    void pushLearnQuranHarakat() => GoRouter.of(this).push(AppRoutes.learnQuranHarakat);

    void pushLearnQuranHarakatLesson(String harakatId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranHarakatLesson(harakatId));

    void pushLearnQuranJoiningLetters() => GoRouter.of(this).push(AppRoutes.learnQuranJoiningLetters);

    void pushLearnQuranTajweed() => GoRouter.of(this).push(AppRoutes.learnQuranTajweed);

    void pushLearnQuranTajweedDetail(String ruleId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranTajweedDetail(ruleId));

    void pushLearnQuranPronunciation() => GoRouter.of(this).push(AppRoutes.learnQuranPronunciation);

    void pushLearnQuranReading() => GoRouter.of(this).push(AppRoutes.learnQuranReading);

    void pushLearnQuranReadingDetail(String passageId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranReadingDetail(passageId));

    void pushLearnQuranSurahs() => GoRouter.of(this).push(AppRoutes.learnQuranSurahs);

    void pushLearnQuranSurahDetail(String surahId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranSurahDetail(surahId));

    void pushLearnQuranPractice() => GoRouter.of(this).push(AppRoutes.learnQuranPractice);

    void pushLearnQuranDailyLessons() => GoRouter.of(this).push(AppRoutes.learnQuranDailyLessons);

    void pushLearnQuranQuiz() => GoRouter.of(this).push(AppRoutes.learnQuranQuiz);

    void pushLearnQuranQuizSession(QuizType quizType) =>
      GoRouter.of(this).push(AppRoutes.learnQuranQuizSession(quizType.name));

  void pushTafsir(int surahNumber, int ayahNumber) =>
      GoRouter.of(this).push(AppRoutes.tafsir(surahNumber, ayahNumber));

  void pushReplacementTafsir(int surahNumber, int ayahNumber) =>
      GoRouter.of(this).pushReplacement(AppRoutes.tafsir(surahNumber, ayahNumber));

  void pushSurahIntroduction(int surahNumber) =>
      GoRouter.of(this).push(AppRoutes.surahIntroduction(surahNumber));

  void pushListeningExperienceSettings() => GoRouter.of(this).push(AppRoutes.listeningExperienceSettings);

  void goLibrary() => GoRouter.of(this).go(AppRoutes.library);

  void pushHadithCollections() => GoRouter.of(this).push(AppRoutes.hadithCollections);

  void pushHadithBooks(String collectionId) => GoRouter.of(this).push(AppRoutes.hadithBooks(collectionId));

  void pushHadithChapters(String collectionId, int bookNumber) =>
      GoRouter.of(this).push(AppRoutes.hadithChapters(collectionId, bookNumber));

  void pushHadithList(String collectionId, int bookNumber) =>
      GoRouter.of(this).push(AppRoutes.hadithList(collectionId, bookNumber));

  void pushHadithDetail(String collectionId, int hadithNumber) =>
      GoRouter.of(this).push(AppRoutes.hadithDetail(collectionId, hadithNumber));

  void pushHadithSearch(String initialCollectionId) =>
      GoRouter.of(this).push('${AppRoutes.hadithSearch}?collection=$initialCollectionId');

  void pushLibraryComingSoon(String section) => GoRouter.of(this).push(AppRoutes.libraryComingSoon(section));
}
