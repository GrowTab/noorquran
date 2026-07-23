import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/reader_repository.dart';
import '../domain/usecases/get_surah_detail.dart';
import 'datasources/reader_remote_datasource.dart';
import 'repositories/reader_repository_impl.dart';

final readerRemoteDataSourceProvider = Provider<ReaderRemoteDataSource>((ref) {
  return ReaderRemoteDataSourceImpl(ref.watch(dioProvider));
});

final readerRepositoryProvider = Provider<ReaderRepository>((ref) {
  return ReaderRepositoryImpl(
    remoteDataSource: ref.watch(readerRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getSurahDetailProvider = Provider((ref) => GetSurahDetail(ref.watch(readerRepositoryProvider)));
