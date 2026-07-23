import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/juz_repository.dart';
import '../domain/usecases/get_all_juz.dart';
import '../domain/usecases/get_juz_detail.dart';
import 'datasources/juz_local_datasource.dart';
import 'datasources/juz_remote_datasource.dart';
import 'repositories/juz_repository_impl.dart';

final juzLocalDataSourceProvider = Provider<JuzLocalDataSource>((ref) => const JuzLocalDataSourceImpl());

final juzRemoteDataSourceProvider = Provider<JuzRemoteDataSource>((ref) {
  return JuzRemoteDataSourceImpl(ref.watch(dioProvider));
});

final juzRepositoryProvider = Provider<JuzRepository>((ref) {
  return JuzRepositoryImpl(
    localDataSource: ref.watch(juzLocalDataSourceProvider),
    remoteDataSource: ref.watch(juzRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getAllJuzProvider = Provider((ref) => GetAllJuz(ref.watch(juzRepositoryProvider)));
final getJuzDetailProvider = Provider((ref) => GetJuzDetail(ref.watch(juzRepositoryProvider)));
