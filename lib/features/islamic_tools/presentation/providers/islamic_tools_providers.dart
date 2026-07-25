import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/islamic_tools_di.dart';
import '../../domain/entities/azkar_item.dart';
import '../../domain/entities/custom_wird_item.dart';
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

  Future<void> increment() {
    final newCount = state.count + 1;
    if (state.target > 0 && newCount >= state.target) {
      final entry = TasbihHistoryEntry(
        phraseId: state.phraseId,
        title: state.title,
        count: newCount,
        target: state.target,
        completedAt: DateTime.now(),
      );
      return _persist(state.copyWith(count: 0, history: [entry, ...state.history]));
    }
    return _persist(state.copyWith(count: newCount));
  }

  Future<void> reset() => _persist(state.copyWith(count: 0));

  Future<void> setTarget(int target) => _persist(state.copyWith(target: target));

  Future<void> selectPhrase({
    required String phraseId,
    required String title,
    required String arabicText,
    required String meaning,
    required int target,
  }) =>
      _persist(state.copyWith(
        phraseId: phraseId,
        title: title,
        arabicText: arabicText,
        meaning: meaning,
        target: target,
        count: 0,
      ));

  Future<void> toggleVibrate() => _persist(state.copyWith(vibrateEnabled: !state.vibrateEnabled));
}

final tasbihSessionProvider = NotifierProvider<TasbihSessionNotifier, TasbihSession>(TasbihSessionNotifier.new);

class CustomWirdItemsNotifier extends Notifier<List<CustomWirdItem>> {
  @override
  List<CustomWirdItem> build() => ref.watch(getCustomWirdItemsProvider).call();

  Future<void> _persist(List<CustomWirdItem> items) async {
    state = items;
    await ref.read(saveCustomWirdItemsProvider).call(items);
  }

  Future<void> add(CustomWirdItem item) {
    final withoutDuplicate = state.where((e) => e.id != item.id).toList();
    return _persist([...withoutDuplicate, item]);
  }

  Future<void> remove(String id) => _persist(state.where((e) => e.id != id).toList());
}

final customWirdItemsProvider = NotifierProvider<CustomWirdItemsNotifier, List<CustomWirdItem>>(
  CustomWirdItemsNotifier.new,
);
