import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/qibla_repository.dart';
import '../domain/usecases/get_qibla_direction.dart';
import 'datasources/qibla_remote_datasource.dart';
import 'repositories/qibla_repository_impl.dart';

final qiblaRemoteDataSourceProvider = Provider<QiblaRemoteDataSource>((ref) {
  return QiblaRemoteDataSourceImpl(ref.watch(dioProvider));
});

final qiblaRepositoryProvider = Provider<QiblaRepository>((ref) {
  return QiblaRepositoryImpl(
    remoteDataSource: ref.watch(qiblaRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getQiblaDirectionProvider = Provider((ref) => GetQiblaDirection(ref.watch(qiblaRepositoryProvider)));
