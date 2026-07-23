import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'core/database/hive_boxes.dart';
import 'core/di/core_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/domain/entities/app_theme_mode.dart';
import 'features/settings/presentation/providers/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.noorquran.audio',
    androidNotificationChannelName: 'Noor Quran Playback',
    androidNotificationOngoing: true,
  );

  await Hive.initFlutter();
  final settingsBox = await Hive.openBox(HiveBoxes.settings);
  final lastReadBox = await Hive.openBox(HiveBoxes.lastRead);
  final recentlyPlayedBox = await Hive.openBox(HiveBoxes.recentlyPlayed);
  final surahCacheBox = await Hive.openBox(HiveBoxes.surahCache);
  final favoriteSurahsBox = await Hive.openBox(HiveBoxes.favoriteSurahs);
  final bookmarksBox = await Hive.openBox(HiveBoxes.bookmarks);
  final notesBox = await Hive.openBox(HiveBoxes.notes);
  final collectionsBox = await Hive.openBox(HiveBoxes.collections);
  final downloadsBox = await Hive.openBox(HiveBoxes.downloadedSurahs);
  final httpCacheStore = HiveCacheStore(null, hiveBoxName: HiveBoxes.httpCache);

  runApp(
    ProviderScope(
      overrides: [
        settingsBoxProvider.overrideWithValue(settingsBox),
        lastReadBoxProvider.overrideWithValue(lastReadBox),
        recentlyPlayedBoxProvider.overrideWithValue(recentlyPlayedBox),
        surahCacheBoxProvider.overrideWithValue(surahCacheBox),
        favoriteSurahsBoxProvider.overrideWithValue(favoriteSurahsBox),
        bookmarksBoxProvider.overrideWithValue(bookmarksBox),
        notesBoxProvider.overrideWithValue(notesBox),
        collectionsBoxProvider.overrideWithValue(collectionsBox),
        downloadsBoxProvider.overrideWithValue(downloadsBox),
        httpCacheStoreProvider.overrideWithValue(httpCacheStore),
      ],
      child: const NoorQuranApp(),
    ),
  );
}

class NoorQuranApp extends ConsumerWidget {
  const NoorQuranApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final appThemeMode = ref.watch(settingsNotifierProvider).themeMode;

    return MaterialApp.router(
      title: 'Noor Quran',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (appThemeMode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      },
      routerConfig: router,
    );
  }
}
