import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/hifz_repository.dart';
import '../domain/usecases/create_plan.dart';
import '../domain/usecases/delete_plan.dart';
import '../domain/usecases/get_memorized_ayahs.dart';
import '../domain/usecases/get_plans.dart';
import '../domain/usecases/mark_memorized.dart';
import '../domain/usecases/record_review.dart';
import '../domain/usecases/toggle_difficult.dart';
import '../domain/usecases/unmark_memorized.dart';
import 'datasources/hifz_local_datasource.dart';
import 'repositories/hifz_repository_impl.dart';

final hifzLocalDataSourceProvider = Provider<HifzLocalDataSource>((ref) {
  return HifzLocalDataSourceImpl(ref.watch(hifzBoxProvider));
});

final hifzRepositoryProvider = Provider<HifzRepository>((ref) {
  return HifzRepositoryImpl(ref.watch(hifzLocalDataSourceProvider));
});

final getPlansProvider = Provider((ref) => GetPlans(ref.watch(hifzRepositoryProvider)));
final createPlanProvider = Provider((ref) => CreatePlan(ref.watch(hifzRepositoryProvider)));
final deletePlanProvider = Provider((ref) => DeletePlan(ref.watch(hifzRepositoryProvider)));
final getMemorizedAyahsProvider = Provider((ref) => GetMemorizedAyahs(ref.watch(hifzRepositoryProvider)));
final markMemorizedProvider = Provider((ref) => MarkMemorized(ref.watch(hifzRepositoryProvider)));
final unmarkMemorizedProvider = Provider((ref) => UnmarkMemorized(ref.watch(hifzRepositoryProvider)));
final toggleDifficultProvider = Provider((ref) => ToggleDifficult(ref.watch(hifzRepositoryProvider)));
final recordReviewProvider = Provider((ref) => RecordReview(ref.watch(hifzRepositoryProvider)));
