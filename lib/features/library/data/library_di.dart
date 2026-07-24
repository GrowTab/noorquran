import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import 'datasources/library_local_datasource.dart';

final libraryLocalDataSourceProvider = Provider<LibraryLocalDataSource>((ref) {
  return LibraryLocalDataSource(activityBox: ref.watch(recentActivityBoxProvider));
});
