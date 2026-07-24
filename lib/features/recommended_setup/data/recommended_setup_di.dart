import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/recommended_setup_repository.dart';
import 'datasources/recommended_setup_local_datasource.dart';
import 'repositories/recommended_setup_repository_impl.dart';

final recommendedSetupLocalDataSourceProvider = Provider<RecommendedSetupLocalDataSource>((ref) {
  return RecommendedSetupLocalDataSourceImpl(ref.watch(recommendedSetupBoxProvider));
});

final recommendedSetupRepositoryProvider = Provider<RecommendedSetupRepository>((ref) {
  return RecommendedSetupRepositoryImpl(localDataSource: ref.watch(recommendedSetupLocalDataSourceProvider));
});
