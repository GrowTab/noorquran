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
  static String reader(int surahNumber, {int? ayahNumber}) =>
      ayahNumber == null ? '/reader/$surahNumber' : '/reader/$surahNumber?ayah=$ayahNumber';

  static const String juzList = '/juz';
  static const String juzReaderPattern = '/juz-reader/:juzNumber';
  static String juzReader(int juzNumber) => '/juz-reader/$juzNumber';

  static const String notes = '/notes';
  static const String collections = '/collections';
  static const String collectionDetailPattern = '/collections/:collectionId';
  static String collectionDetail(String collectionId) => '/collections/$collectionId';

  static const String downloads = '/downloads';
  static const String readingProgress = '/reading-progress';

  static const String hifz = '/hifz';
  static const String hifzPlanPattern = '/hifz/:planId';
  static String hifzPlan(String planId) => '/hifz/$planId';

  static const String islamicTools = '/islamic-tools';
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
}

extension AppRoutesNavigation on BuildContext {
  /// Switches to the Home tab.
  void goHome() => GoRouter.of(this).go(AppRoutes.home);

  /// Switches to the Quran (Surah list) tab.
  void goQuran() => GoRouter.of(this).go(AppRoutes.quran);

  /// Switches to the Search tab.
  void goSearch() => GoRouter.of(this).go(AppRoutes.search);

  /// Switches to the Bookmarks tab.
  void goBookmarksTab() => GoRouter.of(this).go(AppRoutes.bookmarks);

  /// Switches to the Settings tab.
  void goSettingsTab() => GoRouter.of(this).go(AppRoutes.settings);

  /// Opens the Reader screen for the given Surah number (1-114), optionally
  /// scrolling straight to a saved Ayah (e.g. resuming from "Continue
  /// Reading" or a voice command like "Open Surah Yasin Ayah 5").
  void pushSurah(int surahNumber, {int? ayahNumber}) =>
      GoRouter.of(this).push(AppRoutes.reader(surahNumber, ayahNumber: ayahNumber));

  /// Replaces the current Reader screen with the given Surah number, so
  /// advancing to the next Surah after finishing one doesn't pile up on the
  /// back stack.
  void replaceSurah(int surahNumber) => GoRouter.of(this).pushReplacement(AppRoutes.reader(surahNumber));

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

  /// Opens the Reading Progress dashboard.
  void pushReadingProgress() => GoRouter.of(this).push(AppRoutes.readingProgress);

  /// Opens the Hifz (memorization) dashboard.
  void pushHifz() => GoRouter.of(this).push(AppRoutes.hifz);

  /// Opens recall practice for a single Memorization Plan.
  void pushHifzPlan(String planId) => GoRouter.of(this).push(AppRoutes.hifzPlan(planId));

  /// Opens the Islamic Tools hub.
  void pushIslamicTools() => GoRouter.of(this).push(AppRoutes.islamicTools);

  /// Opens the 99 Names of Allah screen.
  void pushDivineNames() => GoRouter.of(this).push(AppRoutes.divineNames);

  /// Opens the Tasbih Counter screen.
  void pushTasbih() => GoRouter.of(this).push(AppRoutes.tasbih);

  /// Opens an Azkar list ("morning", "evening", or "dailyDua").
  void pushAzkar(String category) => GoRouter.of(this).push(AppRoutes.azkar(category));

  /// Opens the Achievements screen.
  void pushAchievements() => GoRouter.of(this).push(AppRoutes.achievements);

  /// Opens the Topic Explorer.
  void pushTopics() => GoRouter.of(this).push(AppRoutes.topics);

  /// Opens a single Topic's detail screen.
  void pushTopic(String topicId) => GoRouter.of(this).push(AppRoutes.topicDetail(topicId));

  /// Opens the Prayer Times screen.
  void pushPrayerTimes() => GoRouter.of(this).push(AppRoutes.prayerTimes);

  /// Opens Prayer Times settings (calculation method, madhab, notifications).
  void pushPrayerSettings() => GoRouter.of(this).push(AppRoutes.prayerSettings);

  /// Opens the monthly prayer calendar (with PDF export/share).
  void pushPrayerCalendar() => GoRouter.of(this).push(AppRoutes.prayerCalendar);

  /// Opens the manual location picker for Prayer Times.
  void pushPrayerLocation() => GoRouter.of(this).push(AppRoutes.prayerLocation);

  /// Opens the Qibla compass screen.
  void pushQibla() => GoRouter.of(this).push(AppRoutes.qibla);

  /// Opens the Quran Index category hub.
  void pushQuranIndex() => GoRouter.of(this).push(AppRoutes.quranIndex);

  /// Opens one Quran Index category (e.g. "prophets", "places").
  void pushQuranIndexCategory(String category) => GoRouter.of(this).push(AppRoutes.quranIndexCategory(category));

  /// Opens the Root Word Explorer.
  void pushRootWords() => GoRouter.of(this).push(AppRoutes.rootWords);

  /// Opens a single root word's detail screen.
  void pushRootWord(String rootId) => GoRouter.of(this).push(AppRoutes.rootWordDetail(rootId));

  /// Opens the Learn Quran dashboard.
  void pushLearnQuranHome() => GoRouter.of(this).push(AppRoutes.learnQuranHome);

  /// Opens the Arabic Alphabet letter grid.
  void pushLearnQuranAlphabet() => GoRouter.of(this).push(AppRoutes.learnQuranAlphabet);

  /// Opens a single letter's Alphabet lesson.
  void pushLearnQuranAlphabetLesson(String letterId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranAlphabetLesson(letterId));

    /// Opens the positional letter-shapes lesson.
    void pushLearnQuranLetterShapes() => GoRouter.of(this).push(AppRoutes.learnQuranLetterShapes);

    /// Opens the Harakat lesson grid.
    void pushLearnQuranHarakat() => GoRouter.of(this).push(AppRoutes.learnQuranHarakat);

    /// Opens a single Harakat lesson.
    void pushLearnQuranHarakatLesson(String harakatId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranHarakatLesson(harakatId));

    /// Opens the joining-letters lesson.
    void pushLearnQuranJoiningLetters() => GoRouter.of(this).push(AppRoutes.learnQuranJoiningLetters);

    /// Opens the Tajweed rule list.
    void pushLearnQuranTajweed() => GoRouter.of(this).push(AppRoutes.learnQuranTajweed);

    /// Opens a single Tajweed rule.
    void pushLearnQuranTajweedDetail(String ruleId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranTajweedDetail(ruleId));

    /// Opens pronunciation practice.
    void pushLearnQuranPronunciation() => GoRouter.of(this).push(AppRoutes.learnQuranPronunciation);

    /// Opens the Interactive Reading passage list.
    void pushLearnQuranReading() => GoRouter.of(this).push(AppRoutes.learnQuranReading);

    /// Opens a single reading passage.
    void pushLearnQuranReadingDetail(String passageId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranReadingDetail(passageId));

    /// Opens the Short Surahs list.
    void pushLearnQuranSurahs() => GoRouter.of(this).push(AppRoutes.learnQuranSurahs);

    /// Opens a single short Surah's line-by-line lessons.
    void pushLearnQuranSurahDetail(String surahId) =>
      GoRouter.of(this).push(AppRoutes.learnQuranSurahDetail(surahId));

    /// Opens free Practice Mode.
    void pushLearnQuranPractice() => GoRouter.of(this).push(AppRoutes.learnQuranPractice);

    /// Opens today's Daily Lesson pick.
    void pushLearnQuranDailyLessons() => GoRouter.of(this).push(AppRoutes.learnQuranDailyLessons);

    /// Opens the Quiz hub.
    void pushLearnQuranQuiz() => GoRouter.of(this).push(AppRoutes.learnQuranQuiz);

    /// Opens a Quiz session for the given quiz type.
    void pushLearnQuranQuizSession(QuizType quizType) =>
      GoRouter.of(this).push(AppRoutes.learnQuranQuizSession(quizType.name));

  /// Opens the Tafsir screen for a single Ayah.
  void pushTafsir(int surahNumber, int ayahNumber) =>
      GoRouter.of(this).push(AppRoutes.tafsir(surahNumber, ayahNumber));

  /// Replaces the current Tafsir screen with an adjacent Ayah (prev/next
  /// navigation), so browsing verse-by-verse doesn't pile up on the back stack.
  void pushReplacementTafsir(int surahNumber, int ayahNumber) =>
      GoRouter.of(this).pushReplacement(AppRoutes.tafsir(surahNumber, ayahNumber));

  /// Opens a Surah's full introduction/background screen.
  void pushSurahIntroduction(int surahNumber) =>
      GoRouter.of(this).push(AppRoutes.surahIntroduction(surahNumber));

  /// Opens the Premium Listening Experience settings (listening mode,
  /// translation language, pauses, reflection duration).
  void pushListeningExperienceSettings() => GoRouter.of(this).push(AppRoutes.listeningExperienceSettings);
}
