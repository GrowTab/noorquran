import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/search_repository.dart';
import '../domain/usecases/get_surah_quick_matches.dart';
import '../domain/usecases/search_quran.dart';
import 'datasources/recent_searches_local_datasource.dart';
import 'datasources/search_remote_datasource.dart';
import 'repositories/search_repository_impl.dart';

final searchRemoteDataSourceProvider = Provider<SearchRemoteDataSource>((ref) {
  return SearchRemoteDataSourceImpl(ref.watch(dioProvider));
});

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepositoryImpl(
    remoteDataSource: ref.watch(searchRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final searchQuranProvider = Provider((ref) => SearchQuran(ref.watch(searchRepositoryProvider)));
final getSurahQuickMatchesProvider = Provider((ref) => GetSurahQuickMatches(ref.watch(searchRepositoryProvider)));

final recentSearchesLocalDataSourceProvider = Provider<RecentSearchesLocalDataSource>((ref) {
  return RecentSearchesLocalDataSourceImpl(ref.watch(recentSearchesBoxProvider));
});
