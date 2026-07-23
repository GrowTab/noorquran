import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/home_repository.dart';
import '../domain/usecases/get_daily_verse.dart';
import '../domain/usecases/get_last_read.dart';
import '../domain/usecases/get_recently_played.dart';
import '../domain/usecases/get_surah_list.dart';
import '../domain/usecases/save_last_read.dart';
import 'datasources/home_local_datasource.dart';
import 'datasources/home_remote_datasource.dart';
import 'repositories/home_repository_impl.dart';

/// Wires the Home feature's data sources, repository, and use cases through
/// Riverpod. Presentation-layer providers depend only on the use case
/// providers below, never on the datasources directly.

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>((ref) {
  return HomeRemoteDataSourceImpl(ref.watch(dioProvider));
});

final homeLocalDataSourceProvider = Provider<HomeLocalDataSource>((ref) {
  return HomeLocalDataSourceImpl(
    lastReadBox: ref.watch(lastReadBoxProvider),
    recentlyPlayedBox: ref.watch(recentlyPlayedBoxProvider),
    settingsBox: ref.watch(settingsBoxProvider),
  );
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(
    remoteDataSource: ref.watch(homeRemoteDataSourceProvider),
    localDataSource: ref.watch(homeLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getSurahListProvider = Provider((ref) => GetSurahList(ref.watch(homeRepositoryProvider)));
final getDailyVerseProvider = Provider((ref) => GetDailyVerse(ref.watch(homeRepositoryProvider)));
final getLastReadProvider = Provider((ref) => GetLastRead(ref.watch(homeRepositoryProvider)));
final saveLastReadProvider = Provider((ref) => SaveLastRead(ref.watch(homeRepositoryProvider)));
final getRecentlyPlayedProvider = Provider((ref) => GetRecentlyPlayed(ref.watch(homeRepositoryProvider)));
