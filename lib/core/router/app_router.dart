import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/app_shell.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/surah/presentation/screens/surah_list_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/bookmark/presentation/screens/bookmarks_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/listening_experience/presentation/screens/listening_experience_settings_screen.dart';
import '../../features/reader/presentation/screens/reader_screen.dart';
import '../../features/juz/presentation/screens/juz_list_screen.dart';
import '../../features/juz/presentation/screens/juz_reader_screen.dart';
import '../../features/notes/presentation/screens/notes_screen.dart';
import '../../features/collections/presentation/screens/collections_screen.dart';
import '../../features/library/presentation/screens/all_favorites_screen.dart';
import '../../features/collections/presentation/screens/collection_detail_screen.dart';
import '../../features/downloads/presentation/screens/downloads_screen.dart';
import '../../features/reading_progress/presentation/screens/reading_progress_screen.dart';
import '../../features/hifz/presentation/screens/hifz_dashboard_screen.dart';
import '../../features/hifz/presentation/screens/hifz_plan_route.dart';
import '../../features/dua_moments/presentation/screens/dua_moments_screen.dart';
import '../../features/islamic_calendar/presentation/screens/islamic_calendar_screen.dart';
import '../../features/jumuah/presentation/screens/jumuah_screen.dart';
import '../../features/qibla/presentation/screens/ar_qibla_screen.dart';
import '../../features/qibla/presentation/screens/nearby_mosques_screen.dart';
import '../../features/recitation_checker/presentation/screens/recitation_checker_screen.dart';
import '../../features/zakat/presentation/screens/zakat_screen.dart';
import '../../features/islamic_tools/domain/entities/azkar_item.dart';
import '../../features/islamic_tools/presentation/screens/azkar_list_screen.dart';
import '../../features/islamic_tools/presentation/screens/divine_names_screen.dart';
import '../../features/islamic_tools/presentation/screens/islamic_tools_hub_screen.dart';
import '../../features/islamic_tools/presentation/screens/tasbih_counter_screen.dart';
import '../../features/achievements/presentation/screens/achievements_screen.dart';
import '../../features/topics/presentation/screens/topic_detail_screen.dart';
import '../../features/topics/presentation/screens/topics_list_screen.dart';
import '../../features/prayer_times/presentation/screens/prayer_times_screen.dart';
import '../../features/prayer_times/presentation/screens/prayer_settings_screen.dart';
import '../../features/prayer_times/presentation/screens/monthly_calendar_screen.dart';
import '../../features/prayer_times/presentation/screens/location_picker_screen.dart';
import '../../features/qibla/presentation/screens/qibla_screen.dart';
import '../../features/quran_index/domain/entities/index_entry.dart';
import '../../features/quran_index/presentation/screens/quran_index_categories_screen.dart';
import '../../features/quran_index/presentation/screens/quran_index_entries_screen.dart';
import '../../features/root_words/presentation/screens/root_word_detail_screen.dart';
import '../../features/root_words/presentation/screens/root_words_list_screen.dart';
import '../../features/learn_quran/presentation/screens/learn_quran_home_screen.dart';
import '../../features/learn_quran/presentation/screens/alphabet_list_screen.dart';
import '../../features/learn_quran/presentation/screens/alphabet_lesson_screen.dart';
import '../../features/learn_quran/presentation/screens/letter_shapes_screen.dart';
import '../../features/learn_quran/presentation/screens/harakat_list_screen.dart';
import '../../features/learn_quran/presentation/screens/harakat_lesson_screen.dart';
import '../../features/learn_quran/presentation/screens/joining_letters_screen.dart';
import '../../features/learn_quran/presentation/screens/tajweed_list_screen.dart';
import '../../features/learn_quran/presentation/screens/tajweed_rule_detail_screen.dart';
import '../../features/learn_quran/presentation/screens/pronunciation_practice_screen.dart';
import '../../features/learn_quran/presentation/screens/reading_passage_list_screen.dart';
import '../../features/learn_quran/presentation/screens/reading_passage_screen.dart';
import '../../features/learn_quran/presentation/screens/surah_lessons_list_screen.dart';
import '../../features/learn_quran/presentation/screens/surah_lesson_detail_screen.dart';
import '../../features/learn_quran/presentation/screens/practice_mode_screen.dart';
import '../../features/learn_quran/presentation/screens/daily_lessons_screen.dart';
import '../../features/learn_quran/presentation/screens/quiz_home_screen.dart';
import '../../features/learn_quran/presentation/screens/quiz_session_screen.dart';
import '../../features/learn_quran/domain/entities/quiz_result.dart';
import '../../features/tafsir/presentation/screens/surah_introduction_screen.dart';
import '../../features/tafsir/presentation/screens/tafsir_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/hadith/presentation/screens/hadith_collections_screen.dart';
import '../../features/hadith/presentation/screens/hadith_books_screen.dart';
import '../../features/hadith/presentation/screens/hadith_chapters_screen.dart';
import '../../features/hadith/presentation/screens/hadith_list_screen.dart';
import '../../features/hadith/presentation/screens/hadith_detail_screen.dart';
import '../../features/hadith/presentation/screens/hadith_search_screen.dart';
import '../../features/hadith/domain/entities/hadith_collection.dart';
import '../../features/library/presentation/screens/library_screen.dart';
import '../../features/library/presentation/screens/library_coming_soon_screen.dart';

part 'app_routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.readerPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => ReaderScreen(
          surahNumber: int.parse(state.pathParameters['surahNumber']!),
          initialAyahNumber: int.tryParse(state.uri.queryParameters['ayah'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.juzList,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const JuzListScreen(),
      ),
      GoRoute(
        path: AppRoutes.juzReaderPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => JuzReaderScreen(
          juzNumber: int.parse(state.pathParameters['juzNumber']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.notes,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NotesScreen(),
      ),
      GoRoute(
        path: AppRoutes.allFavorites,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AllFavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.collections,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const CollectionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.collectionDetailPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => CollectionDetailScreen(
          collectionId: state.pathParameters['collectionId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.downloads,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DownloadsScreen(),
      ),
      GoRoute(
        path: AppRoutes.readingProgress,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ReadingProgressScreen(),
      ),
      GoRoute(
        path: AppRoutes.hifz,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const HifzDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.hifzPlanPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => HifzPlanRoute(planId: state.pathParameters['planId']!),
      ),
      GoRoute(
        path: AppRoutes.listeningExperienceSettings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ListeningExperienceSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.islamicTools,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const IslamicToolsHubScreen(),
      ),
      GoRoute(
        path: AppRoutes.jumuah,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const JumuahScreen(),
      ),
      GoRoute(
        path: AppRoutes.zakat,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ZakatScreen(),
      ),
      GoRoute(
        path: AppRoutes.duaMoments,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DuaMomentsScreen(),
      ),
      GoRoute(
        path: AppRoutes.recitationChecker,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const RecitationCheckerScreen(),
      ),
      GoRoute(
        path: AppRoutes.arQibla,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ArQiblaScreen(),
      ),
      GoRoute(
        path: AppRoutes.nearbyMosques,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NearbyMosquesScreen(),
      ),
      GoRoute(
        path: AppRoutes.islamicCalendar,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const IslamicCalendarScreen(),
      ),
      GoRoute(
        path: AppRoutes.divineNames,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DivineNamesScreen(),
      ),
      GoRoute(
        path: AppRoutes.tasbih,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const TasbihCounterScreen(),
      ),
      GoRoute(
        path: AppRoutes.azkarPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AzkarListScreen(
          category: AzkarCategory.values.byName(state.pathParameters['category']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.achievements,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: AppRoutes.topics,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const TopicsListScreen(),
      ),
      GoRoute(
        path: AppRoutes.topicDetailPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => TopicDetailScreen(topicId: state.pathParameters['topicId']!),
      ),
      GoRoute(
        path: AppRoutes.prayerTimes,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PrayerTimesScreen(),
      ),
      GoRoute(
        path: AppRoutes.prayerSettings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PrayerSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.prayerCalendar,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const MonthlyCalendarScreen(),
      ),
      GoRoute(
        path: AppRoutes.prayerLocation,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LocationPickerScreen(),
      ),
      GoRoute(
        path: AppRoutes.qibla,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const QiblaScreen(),
      ),
      GoRoute(
        path: AppRoutes.quranIndex,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const QuranIndexCategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.quranIndexCategoryPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => QuranIndexEntriesScreen(
          category: QuranIndexCategory.values.byName(state.pathParameters['category']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.rootWords,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const RootWordsListScreen(),
      ),
      GoRoute(
        path: AppRoutes.rootWordDetailPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => RootWordDetailScreen(rootId: state.pathParameters['rootId']!),
      ),
      GoRoute(
        path: AppRoutes.learnQuranHome,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LearnQuranHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranAlphabet,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AlphabetListScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranAlphabetLessonPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AlphabetLessonScreen(letterId: state.pathParameters['letterId']!),
      ),
      GoRoute(
        path: AppRoutes.learnQuranLetterShapes,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LetterShapesScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranHarakat,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const HarakatListScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranHarakatLessonPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => HarakatLessonScreen(harakatId: state.pathParameters['harakatId']!),
      ),
      GoRoute(
        path: AppRoutes.learnQuranJoiningLetters,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const JoiningLettersScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranTajweed,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const TajweedListScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranTajweedDetailPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => TajweedRuleDetailScreen(ruleId: state.pathParameters['ruleId']!),
      ),
      GoRoute(
        path: AppRoutes.learnQuranPronunciation,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PronunciationPracticeScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranReading,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ReadingPassageListScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranReadingDetailPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => ReadingPassageScreen(passageId: state.pathParameters['passageId']!),
      ),
      GoRoute(
        path: AppRoutes.learnQuranSurahs,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SurahLessonsListScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranSurahDetailPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => SurahLessonDetailScreen(surahId: state.pathParameters['surahId']!),
      ),
      GoRoute(
        path: AppRoutes.learnQuranPractice,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PracticeModeScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranDailyLessons,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DailyLessonsScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranQuiz,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const QuizHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.learnQuranQuizSessionPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            QuizSessionScreen(quizType: QuizType.values.byName(state.pathParameters['quizType']!)),
      ),
      GoRoute(
        path: AppRoutes.tafsirPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => TafsirScreen(
          surahNumber: int.parse(state.pathParameters['surahNumber']!),
          ayahNumberInSurah: int.parse(state.pathParameters['ayahNumber']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.surahIntroductionPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => SurahIntroductionScreen(
          surahNumber: int.parse(state.pathParameters['surahNumber']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.hadithCollections,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const HadithCollectionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.hadithSearch,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => HadithSearchScreen(
          initialCollectionId: state.uri.queryParameters['collection'] ?? kAvailableHadithCollections.first.id,
        ),
      ),
      GoRoute(
        path: AppRoutes.hadithDetailPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => HadithDetailScreen(
          collectionId: state.pathParameters['collectionId']!,
          hadithNumber: int.parse(state.pathParameters['hadithNumber']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.hadithListPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => HadithListScreen(
          collectionId: state.pathParameters['collectionId']!,
          bookNumber: int.parse(state.pathParameters['bookNumber']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.hadithChaptersPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => HadithChaptersScreen(
          collectionId: state.pathParameters['collectionId']!,
          bookNumber: int.parse(state.pathParameters['bookNumber']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.hadithBooksPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => HadithBooksScreen(
          collectionId: state.pathParameters['collectionId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.libraryComingSoonPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => LibraryComingSoonScreen(
          title: _libraryComingSoonTitle(state.pathParameters['section']!),
          icon: _libraryComingSoonIcon(state.pathParameters['section']!),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: GlobalKey<NavigatorState>(),
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (context, state) => const NoTransitionPage(child: HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quran,
                pageBuilder: (context, state) => const NoTransitionPage(child: SurahListScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                pageBuilder: (context, state) => const NoTransitionPage(child: SearchScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bookmarks,
                pageBuilder: (context, state) => const NoTransitionPage(child: BookmarksScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                pageBuilder: (context, state) => const NoTransitionPage(child: LibraryScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                pageBuilder: (context, state) => const NoTransitionPage(child: SettingsScreen()),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

String _libraryComingSoonTitle(String section) {
  switch (section) {
    case 'duas':
      return 'Duas';
    case 'adhkar':
      return 'Adhkar';
    case 'islamic-books':
      return 'Islamic Books';
    case 'seerah':
      return 'Prophets & Seerah';
    default:
      return 'Coming Soon';
  }
}

IconData _libraryComingSoonIcon(String section) {
  switch (section) {
    case 'duas':
      return Icons.favorite_border_rounded;
    case 'adhkar':
      return Icons.self_improvement_rounded;
    case 'islamic-books':
      return Icons.library_books_rounded;
    case 'seerah':
      return Icons.groups_rounded;
    default:
      return Icons.hourglass_empty_rounded;
  }
}
