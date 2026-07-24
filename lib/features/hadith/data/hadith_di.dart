import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/hadith_repository.dart';
import '../domain/usecases/get_books.dart';
import '../domain/usecases/get_chapters.dart';
import '../domain/usecases/get_collections.dart';
import '../domain/usecases/get_hadith_by_id.dart';
import '../domain/usecases/get_hadiths.dart';
import '../domain/usecases/search_hadiths.dart';
import 'datasources/hadith_local_datasource.dart';
import 'datasources/hadith_remote_datasource.dart';
import 'repositories/hadith_repository_impl.dart';

final hadithRemoteDataSourceProvider = Provider<HadithRemoteDataSource>((ref) {
  return HadithRemoteDataSourceImpl(ref.watch(dioProvider));
});

final hadithLocalDataSourceProvider = Provider<HadithLocalDataSource>((ref) {
  return HadithLocalDataSource(
    cacheBox: ref.watch(hadithCacheBoxProvider),
    bookmarksBox: ref.watch(hadithBookmarksBoxProvider),
    favoritesBox: ref.watch(hadithFavoritesBoxProvider),
    notesBox: ref.watch(hadithNotesBoxProvider),
  );
});

final hadithRepositoryProvider = Provider<HadithRepository>((ref) {
  return HadithRepositoryImpl(
    remoteDataSource: ref.watch(hadithRemoteDataSourceProvider),
    localDataSource: ref.watch(hadithLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getCollectionsProvider = Provider((ref) => GetCollections(ref.watch(hadithRepositoryProvider)));
final getBooksProvider = Provider((ref) => GetBooks(ref.watch(hadithRepositoryProvider)));
final getChaptersProvider = Provider((ref) => GetChapters(ref.watch(hadithRepositoryProvider)));
final getHadithsProvider = Provider((ref) => GetHadiths(ref.watch(hadithRepositoryProvider)));
final searchHadithsProvider = Provider((ref) => SearchHadiths(ref.watch(hadithRepositoryProvider)));
final getHadithByIdProvider = Provider((ref) => GetHadithById(ref.watch(hadithRepositoryProvider)));
