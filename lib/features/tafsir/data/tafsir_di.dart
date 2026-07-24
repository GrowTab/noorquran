import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/tafsir_repository.dart';
import '../domain/usecases/get_available_tafsir_sources.dart';
import '../domain/usecases/get_surah_introduction.dart';
import '../domain/usecases/get_tafsir.dart';
import '../domain/usecases/get_word_by_word.dart';
import '../domain/usecases/set_preferred_tafsir_source.dart';
import 'datasources/tafsir_local_datasource.dart';
import 'datasources/tafsir_remote_datasource.dart';
import 'repositories/tafsir_repository_impl.dart';

final tafsirRemoteDataSourceProvider = Provider<TafsirRemoteDataSource>((ref) {
  return TafsirRemoteDataSourceImpl(ref.watch(quranComDioProvider));
});

final tafsirLocalDataSourceProvider = Provider<TafsirLocalDataSource>((ref) {
  return TafsirLocalDataSource(
    preferencesBox: ref.watch(tafsirPreferencesBoxProvider),
    cacheBox: ref.watch(tafsirCacheBoxProvider),
  );
});

final tafsirRepositoryProvider = Provider<TafsirRepository>((ref) {
  return TafsirRepositoryImpl(
    remoteDataSource: ref.watch(tafsirRemoteDataSourceProvider),
    localDataSource: ref.watch(tafsirLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getAvailableTafsirSourcesProvider =
    Provider((ref) => GetAvailableTafsirSources(ref.watch(tafsirRepositoryProvider)));
final getTafsirProvider = Provider((ref) => GetTafsir(ref.watch(tafsirRepositoryProvider)));
final getSurahIntroductionProvider = Provider((ref) => GetSurahIntroduction(ref.watch(tafsirRepositoryProvider)));
final getWordByWordProvider = Provider((ref) => GetWordByWord(ref.watch(tafsirRepositoryProvider)));
final setPreferredTafsirSourceProvider =
    Provider((ref) => SetPreferredTafsirSource(ref.watch(tafsirRepositoryProvider)));
