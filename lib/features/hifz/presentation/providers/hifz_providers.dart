import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/recent_activity_entry.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../data/hifz_di.dart';
import '../../domain/entities/memorization_plan.dart';
import '../../domain/entities/memorized_ayah.dart';

class MemorizationPlansNotifier extends Notifier<List<MemorizationPlan>> {
  @override
  List<MemorizationPlan> build() => ref.watch(getPlansProvider).call();

  Future<void> create(MemorizationPlan plan) async {
    final result = await ref.read(createPlanProvider).call(plan);
    await result.fold((_) async {}, (_) async {
      _refresh();
      await ref.read(recentActivityProvider.notifier).log(RecentActivityEntry(
            type: RecentActivityType.hifzStarted,
            title: 'Started a Hifz Plan',
            subtitle: '${plan.surahNameEnglish}, Ayah ${plan.startAyah}-${plan.endAyah}',
            timestamp: DateTime.now(),
          ));
    });
  }

  Future<void> delete(String id) async {
    final result = await ref.read(deletePlanProvider).call(id);
    result.fold((_) {}, (_) => _refresh());
  }

  void _refresh() => state = ref.read(getPlansProvider).call();
}

final memorizationPlansProvider = NotifierProvider<MemorizationPlansNotifier, List<MemorizationPlan>>(
  MemorizationPlansNotifier.new,
);

class MemorizedAyahsNotifier extends Notifier<List<MemorizedAyah>> {
  @override
  List<MemorizedAyah> build() => ref.watch(getMemorizedAyahsProvider).call();

  Future<void> markMemorized(MemorizedAyah ayah) async {
    final result = await ref.read(markMemorizedProvider).call(ayah);
    result.fold((_) {}, (_) => _refresh());
  }

  Future<void> unmark(int globalAyahNumber) async {
    final result = await ref.read(unmarkMemorizedProvider).call(globalAyahNumber);
    result.fold((_) {}, (_) => _refresh());
  }

  Future<void> toggleDifficult(int globalAyahNumber) async {
    final result = await ref.read(toggleDifficultProvider).call(globalAyahNumber);
    result.fold((_) {}, (_) => _refresh());
  }

  Future<void> recordReview(int globalAyahNumber, {required bool remembered}) async {
    final result = await ref.read(recordReviewProvider).call(globalAyahNumber, remembered: remembered);
    result.fold((_) {}, (_) => _refresh());
  }

  void _refresh() => state = ref.read(getMemorizedAyahsProvider).call();
}

final memorizedAyahsProvider = NotifierProvider<MemorizedAyahsNotifier, List<MemorizedAyah>>(
  MemorizedAyahsNotifier.new,
);

final isMemorizedProvider = Provider.family<bool, int>((ref, globalAyahNumber) {
  return ref.watch(memorizedAyahsProvider).any((a) => a.globalAyahNumber == globalAyahNumber);
});

final dueForReviewProvider = Provider<List<MemorizedAyah>>((ref) {
  return ref.watch(memorizedAyahsProvider).where((a) => a.isDueForReview).toList();
});

final difficultAyahsProvider = Provider<List<MemorizedAyah>>((ref) {
  return ref.watch(memorizedAyahsProvider).where((a) => a.isDifficult).toList();
});

final planProgressProvider = Provider.family<double, MemorizationPlan>((ref, plan) {
  final memorized = ref.watch(memorizedAyahsProvider);
  final memorizedInRange = memorized
      .where((a) => a.surahNumber == plan.surahNumber && a.ayahNumberInSurah >= plan.startAyah && a.ayahNumberInSurah <= plan.endAyah)
      .length;
  return plan.totalAyahs == 0 ? 0 : memorizedInRange / plan.totalAyahs;
});
