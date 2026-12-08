import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_chrome_cast/cast_context.dart';
import 'package:flutter_chrome_cast/entities/discovery_criteria.dart';
import 'package:flutter_chrome_cast/models/android/android_cast_options.dart';
import 'package:flutter_chrome_cast/models/ios/ios_cast_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'core/database/hive_boxes.dart';
import 'core/di/core_providers.dart';
import 'core/localization/app_language.dart';
import 'core/localization/urdu_defaults.dart';
import 'core/router/app_router.dart';
import 'core/services/home_widget_deep_link_handler.dart';
import 'core/services/notification_service.dart';
import 'core/services/prayer_alarm_background.dart';
import 'core/theme/app_theme.dart';
import 'features/prayer_times/presentation/providers/prayer_alarm_providers.dart';
import 'features/reminders/presentation/providers/reminder_providers.dart';
import 'features/settings/domain/entities/app_theme_mode.dart';
import 'features/settings/presentation/providers/settings_providers.dart';

/// Unique id for the daily background reschedule alarm registered with
/// android_alarm_manager_plus. Kept stable across app versions so
/// re-registering it (e.g. every app start) replaces rather than duplicates.
const int _dailyPrayerAlarmId = 990001;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught async error: $error\n$stack');
    return true;
  };

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.noorquran.audio',
    androidNotificationChannelName: 'Noor Al-Quran Playback',
    androidNotificationOngoing: true,
  );

  const castAppId = GoogleCastDiscoveryCriteria.kDefaultApplicationId;
  GoogleCastContext.instance.setSharedInstanceWithOptions(
    Platform.isIOS
        ? IOSGoogleCastOptions(
            GoogleCastDiscoveryCriteriaInitialize.initWithApplicationID(castAppId),
          )
        : GoogleCastOptionsAndroid(appId: castAppId),
  );

  tz.initializeTimeZones();

  final notificationService = NotificationService();
  try {
    await notificationService.init();
  } catch (e, st) {
    // Notifications are optional; never block app launch on them.
    debugPrint('NotificationService.init failed: $e\n$st');
  }

  if (Platform.isAndroid) {
    try {
    await AndroidAlarmManager.initialize();
    // Re-registering this periodic alarm on every app start is idempotent
    // (same id replaces the previous registration) and is what makes the
    // daily reschedule survive a device reboot: android_alarm_manager_plus
    // installs its own boot receiver that re-arms all registered alarms.
    await AndroidAlarmManager.periodic(
      const Duration(hours: 24),
      _dailyPrayerAlarmId,
      prayerAlarmDailyCallback,
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );
    } catch (e, st) {
      debugPrint('Prayer alarm registration failed: $e\n$st');
    }
  }

  await Hive.initFlutter();
  final settingsBox = await Hive.openBox(HiveBoxes.settings);
  try {
    await applyFirstRunUrduDefaults(settingsBox);
  } catch (e) {
    debugPrint('Urdu defaults skipped: $e');
  }
  final lastReadBox = await Hive.openBox(HiveBoxes.lastRead);
  final recentlyPlayedBox = await Hive.openBox(HiveBoxes.recentlyPlayed);
  final surahCacheBox = await Hive.openBox(HiveBoxes.surahCache);
  final favoriteSurahsBox = await Hive.openBox(HiveBoxes.favoriteSurahs);
  final bookmarksBox = await Hive.openBox(HiveBoxes.bookmarks);
  final notesBox = await Hive.openBox(HiveBoxes.notes);
  final collectionsBox = await Hive.openBox(HiveBoxes.collections);
  final downloadsBox = await Hive.openBox(HiveBoxes.downloadedSurahs);
  final readingProgressBox = await Hive.openBox(HiveBoxes.readingProgress);
  final hifzBox = await Hive.openBox(HiveBoxes.hifz);
  final islamicToolsBox = await Hive.openBox(HiveBoxes.islamicTools);
  final achievementsBox = await Hive.openBox(HiveBoxes.achievements);
  final learnQuranBox = await Hive.openBox(HiveBoxes.learnQuran);
  final prayerTimesCacheBox = await Hive.openBox(HiveBoxes.prayerTimesCache);
  final prayerMonthlyCacheBox = await Hive.openBox(HiveBoxes.prayerMonthlyCache);
  final prayerSettingsBox = await Hive.openBox(HiveBoxes.prayerSettings);
  final prayerLocationBox = await Hive.openBox(HiveBoxes.prayerLocation);
  final voiceCommandsBox = await Hive.openBox(HiveBoxes.voiceCommands);
  final recentSearchesBox = await Hive.openBox(HiveBoxes.recentSearches);
  final tafsirCacheBox = await Hive.openBox(HiveBoxes.tafsirCache);
  final tafsirPreferencesBox = await Hive.openBox(HiveBoxes.tafsirPreferences);
  final recommendedSetupBox = await Hive.openBox(HiveBoxes.recommendedSetup);
  final hadithCacheBox = await Hive.openBox(HiveBoxes.hadithCache);
  final hadithBookmarksBox = await Hive.openBox(HiveBoxes.hadithBookmarks);
  final hadithFavoritesBox = await Hive.openBox(HiveBoxes.hadithFavorites);
  final hadithNotesBox = await Hive.openBox(HiveBoxes.hadithNotes);
  final recentActivityBox = await Hive.openBox(HiveBoxes.recentActivity);
  final httpCacheStore = HiveCacheStore(null, hiveBoxName: HiveBoxes.httpCache);

  runApp(
    ProviderScope(
      overrides: [
        notificationServiceProvider.overrideWithValue(notificationService),
        settingsBoxProvider.overrideWithValue(settingsBox),
        lastReadBoxProvider.overrideWithValue(lastReadBox),
        recentlyPlayedBoxProvider.overrideWithValue(recentlyPlayedBox),
        surahCacheBoxProvider.overrideWithValue(surahCacheBox),
        favoriteSurahsBoxProvider.overrideWithValue(favoriteSurahsBox),
        bookmarksBoxProvider.overrideWithValue(bookmarksBox),
        notesBoxProvider.overrideWithValue(notesBox),
        collectionsBoxProvider.overrideWithValue(collectionsBox),
        downloadsBoxProvider.overrideWithValue(downloadsBox),
        readingProgressBoxProvider.overrideWithValue(readingProgressBox),
        hifzBoxProvider.overrideWithValue(hifzBox),
        islamicToolsBoxProvider.overrideWithValue(islamicToolsBox),
        achievementsBoxProvider.overrideWithValue(achievementsBox),
        learnQuranBoxProvider.overrideWithValue(learnQuranBox),
        prayerTimesCacheBoxProvider.overrideWithValue(prayerTimesCacheBox),
        prayerMonthlyCacheBoxProvider.overrideWithValue(prayerMonthlyCacheBox),
        prayerSettingsBoxProvider.overrideWithValue(prayerSettingsBox),
        prayerLocationBoxProvider.overrideWithValue(prayerLocationBox),
        voiceCommandsBoxProvider.overrideWithValue(voiceCommandsBox),
        recentSearchesBoxProvider.overrideWithValue(recentSearchesBox),
        tafsirCacheBoxProvider.overrideWithValue(tafsirCacheBox),
        tafsirPreferencesBoxProvider.overrideWithValue(tafsirPreferencesBox),
        recommendedSetupBoxProvider.overrideWithValue(recommendedSetupBox),
        hadithCacheBoxProvider.overrideWithValue(hadithCacheBox),
        hadithBookmarksBoxProvider.overrideWithValue(hadithBookmarksBox),
        hadithFavoritesBoxProvider.overrideWithValue(hadithFavoritesBox),
        hadithNotesBoxProvider.overrideWithValue(hadithNotesBox),
        recentActivityBoxProvider.overrideWithValue(recentActivityBox),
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

    // Keeps scheduled prayer alarms in sync for the lifetime of the app;
    // see prayerAlarmSyncProvider for what triggers a reschedule.
    ref.watch(prayerAlarmSyncProvider);
    // Pushes today's prayer timings to the home-screen widget; without this
    // being watched, HomeWidgetService.updateWidgetData is never called.
    ref.watch(prayerHomeWidgetSyncProvider);
    // Keeps the verse of the day and Islamic event reminders scheduled.
    ref.watch(reminderSyncProvider);
    final appLanguage = ref.watch(appLanguageProvider);

    return MaterialApp.router(
      title: 'Noor Al-Quran',
      debugShowCheckedModeBanner: false,
      locale: appLanguage.locale,
      supportedLocales: const [Locale('en'), Locale('ur')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (appThemeMode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      },
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        final withBackground = Theme.of(context).brightness == Brightness.dark
            ? child
            : Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(child: Image.asset('assets/images/background.png', fit: BoxFit.cover)),
                  child,
                ],
              );
        return HomeWidgetDeepLinkHandler(child: withBackground);
      },
      routerConfig: router,
    );
  }
}
