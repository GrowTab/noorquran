import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/quran_com_api_constants.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../services/home_widget_service.dart';
import '../services/notification_service.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());

final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) => const HomeWidgetService());

final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return NetworkInfoImpl(ref.watch(connectivityProvider));
});

final httpCacheStoreProvider = Provider<CacheStore>((ref) {
  throw UnimplementedError('httpCacheStoreProvider must be overridden in main()');
});

final dioProvider = Provider<Dio>((ref) {
  return DioClient.create(ref.watch(httpCacheStoreProvider));
});

final quranComDioProvider = Provider<Dio>((ref) {
  return DioClient.create(ref.watch(httpCacheStoreProvider), baseUrl: QuranComApiConstants.baseUrl);
});

final settingsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('settingsBoxProvider must be overridden in main()');
});

final lastReadBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('lastReadBoxProvider must be overridden in main()');
});

final bookmarksBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('bookmarksBoxProvider must be overridden in main()');
});

final recentlyPlayedBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('recentlyPlayedBoxProvider must be overridden in main()');
});

final surahCacheBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('surahCacheBoxProvider must be overridden in main()');
});

final favoriteSurahsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('favoriteSurahsBoxProvider must be overridden in main()');
});

final notesBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('notesBoxProvider must be overridden in main()');
});

final collectionsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('collectionsBoxProvider must be overridden in main()');
});

final downloadsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('downloadsBoxProvider must be overridden in main()');
});

final readingProgressBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('readingProgressBoxProvider must be overridden in main()');
});

final hifzBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('hifzBoxProvider must be overridden in main()');
});

final islamicToolsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('islamicToolsBoxProvider must be overridden in main()');
});

final prayerTimesCacheBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('prayerTimesCacheBoxProvider must be overridden in main()');
});

final prayerMonthlyCacheBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('prayerMonthlyCacheBoxProvider must be overridden in main()');
});

final prayerSettingsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('prayerSettingsBoxProvider must be overridden in main()');
});

final prayerLocationBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('prayerLocationBoxProvider must be overridden in main()');
});

final achievementsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('achievementsBoxProvider must be overridden in main()');
});

final learnQuranBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('learnQuranBoxProvider must be overridden in main()');
});

final voiceCommandsBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('voiceCommandsBoxProvider must be overridden in main()');
});

final recentSearchesBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('recentSearchesBoxProvider must be overridden in main()');
});

final tafsirCacheBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('tafsirCacheBoxProvider must be overridden in main()');
});

final tafsirPreferencesBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('tafsirPreferencesBoxProvider must be overridden in main()');
});

final recommendedSetupBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('recommendedSetupBoxProvider must be overridden in main()');
});

final hadithCacheBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('hadithCacheBoxProvider must be overridden in main()');
});

final hadithBookmarksBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('hadithBookmarksBoxProvider must be overridden in main()');
});

final hadithFavoritesBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('hadithFavoritesBoxProvider must be overridden in main()');
});

final hadithNotesBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('hadithNotesBoxProvider must be overridden in main()');
});

final recentActivityBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('recentActivityBoxProvider must be overridden in main()');
});
