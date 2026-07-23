import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/achievements_repository.dart';
import '../domain/usecases/get_unlocked_at.dart';
import '../domain/usecases/mark_verse_shared.dart';
import '../domain/usecases/record_unlock.dart';
import 'datasources/achievements_local_datasource.dart';
import 'repositories/achievements_repository_impl.dart';

final achievementsLocalDataSourceProvider = Provider<AchievementsLocalDataSource>((ref) {
  return AchievementsLocalDataSourceImpl(ref.watch(achievementsBoxProvider));
});

final achievementsRepositoryProvider = Provider<AchievementsRepository>((ref) {
  return AchievementsRepositoryImpl(ref.watch(achievementsLocalDataSourceProvider));
});

final getUnlockedAtProvider = Provider((ref) => GetUnlockedAt(ref.watch(achievementsRepositoryProvider)));
final recordUnlockProvider = Provider((ref) => RecordUnlock(ref.watch(achievementsRepositoryProvider)));
final markVerseSharedProvider = Provider((ref) => MarkVerseShared(ref.watch(achievementsRepositoryProvider)));
