import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/islamic_tools_di.dart';
import '../../domain/entities/azkar_item.dart';
import '../../domain/entities/divine_name.dart';
import '../../domain/entities/tasbih_session.dart';

final divineNamesProvider = Provider<List<DivineName>>((ref) => ref.watch(getDivineNamesProvider).call());

final azkarProvider = Provider.family<List<AzkarItem>, AzkarCategory>((ref, category) {
  return ref.watch(getAzkarProvider).call(category);
});

class FavoriteDivineNamesNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() => ref.watch(islamicToolsRepositoryProvider).getFavoriteDivineNameNumbers();

  Future<void> toggle(int number) async {
    final result = await ref.read(toggleFavoriteDivineNameProvider).call(number);
    result.fold((_) {}, (_) {
      state = ref.read(islamicToolsRepositoryProvider).getFavoriteDivineNameNumbers();
    });
  }
}

final favoriteDivineNamesProvider = NotifierProvider<FavoriteDivineNamesNotifier, Set<int>>(
  FavoriteDivineNamesNotifier.new,
);

class TasbihSessionNotifier extends Notifier<TasbihSession> {
  @override
  TasbihSession build() => ref.watch(getTasbihSessionProvider).call();

  Future<void> _persist(TasbihSession session) async {
    state = session;
    await ref.read(saveTasbihSessionProvider).call(session);
  }

  Future<void> increment() => _persist(state.copyWith(count: state.count + 1));

  Future<void> reset() => _persist(state.copyWith(count: 0));

  Future<void> setTarget(int target) => _persist(state.copyWith(target: target));

  Future<void> setDhikrText(String text) => _persist(state.copyWith(dhikrText: text, count: 0));
}

final tasbihSessionProvider = NotifierProvider<TasbihSessionNotifier, TasbihSession>(TasbihSessionNotifier.new);
