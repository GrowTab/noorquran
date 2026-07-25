import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/downloads_repository.dart';
import '../domain/usecases/clear_downloads.dart';
import '../domain/usecases/download_entire_quran.dart';
import 'datasources/downloads_local_datasource.dart';
import 'datasources/downloads_remote_datasource.dart';
import 'repositories/downloads_repository_impl.dart';

final downloadsLocalDataSourceProvider = Provider<DownloadsLocalDataSource>((ref) {
  return DownloadsLocalDataSourceImpl(ref.watch(downloadsBoxProvider));
});

final downloadsRemoteDataSourceProvider = Provider<DownloadsRemoteDataSource>((ref) {
  return DownloadsRemoteDataSourceImpl(ref.watch(dioProvider));
});

final downloadsRepositoryProvider = Provider<DownloadsRepository>((ref) {
  return DownloadsRepositoryImpl(
    remoteDataSource: ref.watch(downloadsRemoteDataSourceProvider),
    localDataSource: ref.watch(downloadsLocalDataSourceProvider),
    cacheStore: ref.watch(httpCacheStoreProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final downloadEntireQuranProvider = Provider((ref) => DownloadEntireQuran(ref.watch(downloadsRepositoryProvider)));
final clearDownloadsProvider = Provider((ref) => ClearDownloads(ref.watch(downloadsRepositoryProvider)));
