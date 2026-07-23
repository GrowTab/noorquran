import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/surah_repository.dart';
import '../domain/usecases/get_all_surahs.dart';
import '../domain/usecases/toggle_favorite_surah.dart';
import 'datasources/surah_local_datasource.dart';
import 'datasources/surah_remote_datasource.dart';
import 'repositories/surah_repository_impl.dart';

final surahRemoteDataSourceProvider = Provider<SurahRemoteDataSource>((ref) {
  return SurahRemoteDataSourceImpl(ref.watch(dioProvider));
});

final surahLocalDataSourceProvider = Provider<SurahLocalDataSource>((ref) {
  return SurahLocalDataSourceImpl(
    surahCacheBox: ref.watch(surahCacheBoxProvider),
    favoritesBox: ref.watch(favoriteSurahsBoxProvider),
  );
});

final surahRepositoryProvider = Provider<SurahRepository>((ref) {
  return SurahRepositoryImpl(
    remoteDataSource: ref.watch(surahRemoteDataSourceProvider),
    localDataSource: ref.watch(surahLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getAllSurahsProvider = Provider((ref) => GetAllSurahs(ref.watch(surahRepositoryProvider)));
final toggleFavoriteSurahProvider = Provider((ref) => ToggleFavoriteSurah(ref.watch(surahRepositoryProvider)));
