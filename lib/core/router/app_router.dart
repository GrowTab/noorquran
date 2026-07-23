import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/app_shell.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/surah/presentation/screens/surah_list_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/bookmark/presentation/screens/bookmarks_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/reader/presentation/screens/reader_screen.dart';
import '../../features/juz/presentation/screens/juz_list_screen.dart';
import '../../features/juz/presentation/screens/juz_reader_screen.dart';
import '../../features/notes/presentation/screens/notes_screen.dart';
import '../../features/collections/presentation/screens/collections_screen.dart';
import '../../features/collections/presentation/screens/collection_detail_screen.dart';
import '../../features/downloads/presentation/screens/downloads_screen.dart';

part 'app_routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Route provider so navigation can eventually depend on auth/onboarding
/// state. For now it exposes a static [GoRouter] using a [StatefulShellRoute]
/// to host the five bottom-navigation tabs required by the spec.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.readerPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => ReaderScreen(
          surahNumber: int.parse(state.pathParameters['surahNumber']!),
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
